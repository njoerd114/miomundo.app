# packages/save-format

The MioMundo save-file specification + reference reader. **MIT-licensed**, published separately for archivability and parent transparency.

Unlike the rest of the repo, this module has **stability** as its core value. Breaking changes require a major version bump and a migration contract.

## STRUCTURE
```
SPEC.md                  # Authoritative binary + companion-JSON spec
reference/
├── reader.py            # Minimal Python reader, no MioMundo dependency
├── reader.ts            # Minimal TS reader
└── reader.gd            # Godot-side implementation (used by apps/game)
migrations/
└── v{N}_to_v{N+1}.py    # Forward migrations. Every breaking change has one.
tests/
├── fixtures/            # Golden save files at each format version
└── test_roundtrip.py
```

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| Add a field to saves | Write an ADR first. Add to `SPEC.md`. Bump format_version. Author migration. |
| Read a user's save for debugging | `reference/reader.py path/to/world.mio --dump-json` |
| Parent transparency request | Point to `SPEC.md` + `reference/reader.py` — they can inspect any save |

## CONVENTIONS
- **Versioned in `SPEC.md`.** Code follows spec, not the other way around.
- **No PII. No identifiers. Ever.** Enforced by `tests/test_no_pii.py` — runs on fixtures and is extended when the spec changes.
- **Forward readers MUST reject unknown-higher versions with a clear adult-facing message.** Never attempt "best-effort" interpretation.
- **Migrations are additive when possible.** Deletions require 2-version deprecation window.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** add a field that links two devices to one child (no UUID-per-install in the save).
- **NEVER** embed analytics counters, event logs, or telemetry blobs in saves.
- **NEVER** change the binary layout without a major version bump + migration + fixture + ADR.
- **NEVER** break backward-reading by 2+ versions. A save from the app's launch year must still load five years later.

## UNIQUE STYLES
- **Reference readers have no MioMundo dependency.** You can read a save with Python stdlib (+ msgpack) and nothing else. This is on purpose so that saves remain parseable decades after the game ships, by third parties with no access to our code.
