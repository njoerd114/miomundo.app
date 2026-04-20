# MioMundo Save Format — Specification (v0 draft)

## Goals

1. Human-inspectable by a non-technical adult (companion JSON readable).
2. Binary core for efficiency on tablets / Switch.
3. Versioned. Forward-compatible readers. Backward-compatible one major
   version.
4. Author-independent: usable by third parties without access to proprietary
   MioMundo code.
5. No telemetry. No account IDs. No PII.

## File layout

```
miomundo_world.mio
├── header (fixed 64 bytes)
│    magic: 4B = "MIO\0"
│    format_version: u16
│    flags: u16
│    created_utc: i64
│    modified_utc: i64
│    content_pack_version: u32
│    crc32: u32
│    reserved: 36B
├── manifest.json       (gzipped)  — human-readable summary
├── world.msgpack       (gzipped)  — scene graph state
├── inventory.msgpack   (gzipped)  — items the kid has crafted/collected
├── stories/*.msgpack   (0..N)     — recorded Story Studio sessions
└── attachments/*.png   (0..N)     — user-painted textures, print-outs
```

## Versioning rules

- Readers MUST reject files with `format_version > reader.max`.
- Writers MUST NOT bump the major version for cosmetic/new content.
  New characters and rooms are additive via `content_pack_version`.
- Breaking a save's content pack expectations is a USER-facing error
  with a plain-language adult-facing message and a link to the install
  matching pack.

## What is NOT in the save file

- Child's real name (only chosen in-game avatar names).
- Device identifiers.
- Network, contact, or location data.
- Any identifier that could link two devices belonging to the same child.

See `docs/privacy/` for the compliance position this enables.
