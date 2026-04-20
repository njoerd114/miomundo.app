"""Reference reader for MioMundo save files (.mio).

Standalone — no MioMundo dependency, Python stdlib only. Parents,
archivists, and educators can use this to inspect a MioMundo save
without running the game.

Spec: ../SPEC.md
License: MIT

Usage:
    python3 reader.py path/to/world.mio
    python3 reader.py path/to/world.mio --dump-json
    python3 reader.py path/to/world.mio --entry world.json
"""

from __future__ import annotations

import argparse
import gzip
import json
import struct
import sys
import zlib
from dataclasses import dataclass
from pathlib import Path

MAGIC = b"MIO\x00"
HEADER_SIZE = 64
READER_MAX_VERSION = 1


@dataclass
class MioHeader:
    format_version: int
    flags: int
    created_utc: int
    modified_utc: int
    content_pack_version: int
    crc32: int


@dataclass
class MioSave:
    header: MioHeader
    entries: dict[str, dict]


class MioReadError(Exception):
    pass


def _crc32(data: bytes) -> int:
    return zlib.crc32(data) & 0xFFFFFFFF


def _parse_archive(buf: bytes) -> dict[str, dict]:
    entries: dict[str, dict] = {}
    if len(buf) < 4:
        raise MioReadError("archive body too short")
    (count,) = struct.unpack_from("<I", buf, 0)
    offset = 4
    for _ in range(count):
        if offset + 2 > len(buf):
            raise MioReadError("truncated archive (name length)")
        (name_len,) = struct.unpack_from("<H", buf, offset)
        offset += 2
        if offset + name_len > len(buf):
            raise MioReadError("truncated archive (name)")
        name = buf[offset : offset + name_len].decode("utf-8")
        offset += name_len
        if offset + 4 > len(buf):
            raise MioReadError("truncated archive (payload length)")
        (payload_len,) = struct.unpack_from("<I", buf, offset)
        offset += 4
        if offset + payload_len > len(buf):
            raise MioReadError("truncated archive (payload)")
        gz = buf[offset : offset + payload_len]
        offset += payload_len
        try:
            raw = gzip.decompress(gz)
        except OSError as exc:
            raise MioReadError(f"entry '{name}': gzip error {exc}") from exc
        try:
            entries[name] = json.loads(raw)
        except json.JSONDecodeError as exc:
            raise MioReadError(f"entry '{name}': JSON error {exc}") from exc
    return entries


def read(path: Path) -> MioSave:
    blob = path.read_bytes()
    if len(blob) < HEADER_SIZE:
        raise MioReadError("file smaller than header")
    if blob[:4] != MAGIC:
        raise MioReadError(f"not a .mio file (magic={blob[:4]!r})")

    fmt_ver, flags = struct.unpack("<HH", blob[4:8])
    if fmt_ver > READER_MAX_VERSION:
        raise MioReadError(f"unsupported format_version={fmt_ver}")

    created, modified = struct.unpack("<qq", blob[8:24])
    cpv, crc = struct.unpack("<II", blob[24:32])

    archive = blob[HEADER_SIZE:]
    if _crc32(archive) != crc:
        raise MioReadError("CRC mismatch — file corrupted")

    entries = _parse_archive(archive)

    return MioSave(
        header=MioHeader(fmt_ver, flags, created, modified, cpv, crc),
        entries=entries,
    )


def _cli() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("path", type=Path)
    p.add_argument("--dump-json", action="store_true", help="Print all entries as JSON")
    p.add_argument("--entry", type=str, help="Print a single entry by name as JSON")
    args = p.parse_args()

    try:
        save = read(args.path)
    except MioReadError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    if args.entry:
        if args.entry not in save.entries:
            print(f"error: entry '{args.entry}' not found. Available: {sorted(save.entries)}", file=sys.stderr)
            return 2
        print(json.dumps(save.entries[args.entry], indent=2, ensure_ascii=False))
        return 0

    if args.dump_json:
        print(json.dumps(save.entries, indent=2, ensure_ascii=False))
        return 0

    print(f"MioMundo save — {args.path}")
    print(f"  format_version:       {save.header.format_version}")
    print(f"  content_pack_version: {save.header.content_pack_version}")
    print(f"  created_utc:          {save.header.created_utc}")
    print(f"  modified_utc:         {save.header.modified_utc}")
    print(f"  flags:                0x{save.header.flags:04x}")
    print(f"  crc32:                0x{save.header.crc32:08x}")
    print(f"  entries:              {sorted(save.entries.keys())}")
    return 0


if __name__ == "__main__":
    raise SystemExit(_cli())
