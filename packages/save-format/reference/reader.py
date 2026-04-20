"""Reference reader for MioMundo save files (.mio).

Standalone — no MioMundo dependency. Parents, archivists, educators can use
this to inspect the contents of any MioMundo save without running the game.

Spec: ../SPEC.md
License: MIT

Usage:
    python3 reader.py path/to/world.mio
    python3 reader.py path/to/world.mio --dump-json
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
    world: dict


class MioReadError(Exception):
    pass


def _crc32(data: bytes) -> int:
    return zlib.crc32(data) & 0xFFFFFFFF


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

    payload = blob[HEADER_SIZE:]
    if _crc32(payload) != crc:
        raise MioReadError("CRC mismatch — file corrupted")

    try:
        decompressed = gzip.decompress(payload)
    except OSError as exc:
        raise MioReadError(f"payload not valid gzip: {exc}") from exc

    try:
        world = json.loads(decompressed)
    except json.JSONDecodeError as exc:
        raise MioReadError(f"payload not valid JSON: {exc}") from exc

    return MioSave(
        header=MioHeader(fmt_ver, flags, created, modified, cpv, crc),
        world=world,
    )


def _cli() -> int:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("path", type=Path)
    p.add_argument("--dump-json", action="store_true", help="Print decoded payload as JSON")
    args = p.parse_args()

    try:
        save = read(args.path)
    except MioReadError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    if args.dump_json:
        print(json.dumps(save.world, indent=2, ensure_ascii=False))
        return 0

    print(f"MioMundo save — {args.path}")
    print(f"  format_version:       {save.header.format_version}")
    print(f"  content_pack_version: {save.header.content_pack_version}")
    print(f"  created_utc:          {save.header.created_utc}")
    print(f"  modified_utc:         {save.header.modified_utc}")
    print(f"  flags:                0x{save.header.flags:04x}")
    print(f"  crc32:                0x{save.header.crc32:08x}")
    print(f"  payload fields:       {list(save.world.keys())}")
    return 0


if __name__ == "__main__":
    raise SystemExit(_cli())
