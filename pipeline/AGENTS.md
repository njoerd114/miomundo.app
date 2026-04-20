# pipeline/

Deterministic asset pipeline. Reads `content/` → writes `apps/game/assets/imported/`.

Polyglot by necessity: Python (orchestration, validators), Rust (atlas-packer — hot path, determinism), Node (some Rive/Spine SDKs).

## STRUCTURE
```
importers/
├── spine_importer.py       # .spine → Godot-ready sprite sheets + anim JSON
├── rive_importer.ts        # .riv → baked state machines
├── psd_importer.py         # Layered PSD → atlas slices
├── audio_importer.py       # WAV/AIFF → OGG with loudness normalization
└── world_importer.py       # worlds/<slug> → streamable scene chunks

atlas-packer/               # Rust crate. Deterministic sprite atlas packing.
├── Cargo.toml
└── src/

localization-check/         # Python. Verifies: all parent-facing strings in packages/localization,
                            # no raw strings in gameplay scenes/scripts.

accessibility-lint/         # Python. Lints scenes for: colorblind-safe palette usage,
                            # reduced-motion alternatives, switch-control focusable nodes,
                            # text-free gameplay UI, TTS coverage for parent-gate strings.

content-validator/          # Python. Enforces: every object has ≥3 interactions,
                            # every asset has a license entry, no PII in metadata.
```

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| Pipeline reported "interaction count < 3" | `content-validator/rules/interactions.py` — run locally, fix `objects/<slug>/interactions.json` |
| Atlas shows seam / bleeding | `atlas-packer/src/` — deterministic; likely new content needs a re-pack |
| A11y lint failed on new scene | `accessibility-lint/rules/` — find rule by ID in error, fix scene |
| Localization PR blocked | `localization-check/` — either extract string to `packages/localization` or mark node as `no-translate="gameplay"` |

## CONVENTIONS
- **Determinism is the product.** Every importer's output is a pure function of its inputs. No timestamps, no random seeds, no environment-dependent paths.
- **No network calls.** Importers run offline. Fetching a "latest" font or plugin is forbidden — vendor it.
- **Progress over halting.** Validators collect all errors and exit non-zero; they never bail on the first failure. Designers fix batches, not one-at-a-time.
- **Python 3.12, `uv` for envs**, `ruff` + `mypy --strict`. Rust stable, `cargo clippy -D warnings`. Node 20 + Biome.
- **One binary per tool.** `uv run atlas-packer`, `uv run validate-content`, etc. Avoid "mega-CLI" sprawl.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** mutate files inside `content/`. The pipeline is read-only for authoring sources.
- **NEVER** skip a validator with a flag. If something "needs to pass anyway", add a targeted exemption via annotation in the source asset, reviewed by CODEOWNERS.
- **NEVER** introduce parallelism that produces non-deterministic output. If order matters, sort.
- **NEVER** depend on system-installed Spine/Rive binaries. Use vendored runtimes under `pipeline/vendor/`.
- **NEVER** ship a pipeline that takes >60s on the median contributor's machine without explicit caching strategy. Asset iteration speed is a first-class feature.

## UNIQUE STYLES
- **Validators emit machine-readable + human-readable output.** Machine output is JSON (CI consumes); human output is ANSI with the asset path and an actionable fix.
- **The Rust atlas-packer is the only Rust in the repo.** It exists because deterministic output with <1s runtime matters. Resist adding more.

## COMMANDS
```bash
task content:import               # all importers
task content:validate             # all validators
task pipeline:atlas-packer:run    # re-pack sprite atlases
task pipeline:accessibility-lint:run
task pipeline:localization-check:run
```

## NOTES
- **Generated outputs are NOT checked in** (see `.gitignore: content/**/_derived/`). They're rebuilt in CI for exports and cached per-contributor locally.
- **License entries live in `content/<category>/<slug>/licensing.yml`** and are cross-checked by `content-validator`. Missing license = blocked merge.
