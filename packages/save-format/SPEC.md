# MioMundo Save Format — Specification (v1)

## Goals

1. Human-inspectable by a non-technical adult (reference reader is
   Python-stdlib-only).
2. Binary header + multi-entry archive body.
3. Versioned. Forward-compatible readers. Backward-compatible one major
   version.
4. Author-independent: usable by third parties without access to
   proprietary MioMundo code.
5. No telemetry. No account IDs. No PII.

## File layout

```
world.mio
├── header (fixed 64 bytes)
│    offset 0..3:   magic         = "MIO\0"  (bytes 0x4D 0x49 0x4F 0x00)
│    offset 4..5:   format_version (u16, LE) — currently 1
│    offset 6..7:   flags          (u16, LE) — reserved, always 0 in v1
│    offset 8..15:  created_utc    (i64, LE, unix seconds)
│    offset 16..23: modified_utc   (i64, LE, unix seconds)
│    offset 24..27: content_pack_version (u32, LE)
│    offset 28..31: crc32          (u32, LE) — CRC32 of the archive body
│    offset 32..63: reserved       (32 bytes, all zero in v1)
└── archive body (rest of file)
     u32 LE: entry_count
     repeated entry_count times:
       u16 LE: name_length
       name_length bytes: UTF-8 entry name
       u32 LE: payload_length
       payload_length bytes: gzipped UTF-8 JSON
```

## Entries (v1)

All entries are gzipped UTF-8 JSON dictionaries.

| Name             | Content                                   |
| ---------------- | ----------------------------------------- |
| `manifest.json`  | Copy of every header field except `crc32` (see note), plus `header_size` and `entries` (list of entry names, sorted alphabetically — matches the on-disk archive order) |
| `world.json`     | Scene graph state (interacted objects, last scene, etc.) |
| `inventory.json` | Items the kid has crafted/collected (may be `{}`)       |

### manifest.json exact fields (v1)

```json
{
  "format_version": 1,
  "flags": 0,
  "content_pack_version": 1,
  "created_utc": 1776708791,
  "modified_utc": 1776708791,
  "header_size": 64,
  "entries": ["inventory.json", "manifest.json", "world.json"]
}
```

### Archive entry order

Archive entries are stored in **alphabetical order by name**. Writers MUST
sort before serializing. Readers MAY accept unsorted archives but
SHOULD emit a warning if encountered (to flag non-spec writers).

This ordering is deterministic across platforms and architectures,
making CRC32 reproducible for the same logical save state.

**Note on `crc32`**: this field is NOT mirrored in the manifest. It is a
checksum of the entire archive body (which INCLUDES the manifest), so
embedding it inside the manifest would be self-referential. Readers MUST
obtain `crc32` from the 64-byte header only.

### Timestamps

- `created_utc` is written once (first save) and preserved across all
  subsequent writes. A rewriter that destroys it violates this spec.
- `modified_utc` is updated on every write.
- Writers implementing the format should accept an optional
  `created_utc` parameter to allow round-tripping.

Future v2+ may add: `stories/<slug>.json`, `attachments/<name>.png`
(binary attachments stored raw, not gzipped-JSON).

## CRC32

- Polynomial: 0xEDB88320 (IEEE 802.3, same as zlib/gzip).
- Applied to the full archive body AFTER the 64-byte header.
- Readers MUST reject files whose stored CRC does not match the recomputed
  value over the archive body.

## Versioning rules

- Readers MUST reject files with `format_version > reader.max_version`.
- Writers MUST NOT bump the major version for cosmetic/new content.
  New characters and rooms are additive via `content_pack_version`.
- Breaking a save's content pack expectations is a USER-facing error with
  a plain-language adult-facing message and a link to install a matching
  pack.

## What is NOT in the save file

- Child's real name (only chosen in-game avatar names).
- Device identifiers.
- Network, contact, or location data.
- Any identifier that could link two devices belonging to the same child.

See `docs/privacy/` for the compliance position this enables.

## Reference implementations

- `reference/reader.gd` — Godot-side canonical writer + reader (MIT).
- `reference/reader.py` — Python stdlib-only reader for parent
  transparency (MIT). `python3 reader.py path/to/world.mio --dump-json`.

Mirrored at `apps/game/src/systems/save/MioSaveFormat.gd` for the game's
use. The mirror MUST stay byte-identical with `reference/reader.gd`; CI
check coming when `pipeline/` lands.
