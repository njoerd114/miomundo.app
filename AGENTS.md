# MioMundo — Project Knowledge Base

## OVERVIEW
Cross-platform sandbox game for kids 4–10. Godot 4 client (GDScript primary). Polyglot monorepo: Godot / TypeScript / Python / Rust. One-time purchase, no IAP, no ads, no analytics by default.

## STRUCTURE
```
apps/                    # Game + platform wrappers + web properties
├── game/                # Godot 4 project (primary). All platform builds derive from here.
├── game-ios/            # Xcode wrapper, signing, Info.plist extras
├── game-android/        # Gradle wrapper, manifest extras, Play Billing shell
├── game-desktop/        # mac/Win/Linux packaging (DMG, MSIX, AppImage)
├── game-switch/         # NDA-protected SDK wrapper (SDK files are gitignored)
├── game-tv/             # Apple TV / Android TV controller-first build
├── game-web/            # WASM build host (Web/Chromebook limited feature set)
├── web-marketing/       # miomundo.app landing (Astro + Solid)
├── schools-portal/      # Institutional licensing UI (Next.js)
└── parent-gate/         # Adult-only redeem/family-license flows (never shown in-game)

packages/                # Shared, reusable modules
├── core-gd/             # Game-framework singletons: save, audio, input, scene stack
├── ui-kit-gd/           # Icon-only text-free UI primitives (Rive-backed)
├── save-format/         # Versioned save spec + reference reader (MIT, publishable)
├── analytics-optin/     # Aggregated, local-DP, opt-in only (default OFF)
├── accessibility/       # A11y runtime: reduced-motion, switch-control, colorblind
├── localization/        # Parent-facing i18n (gameplay stays text-free)
├── shared-ts/           # TS helpers shared by web apps
└── shared-py/           # Python helpers shared by services + pipeline

content/                 # GIT-LFS. Source of truth for art, audio, worlds, events.
├── characters/          # Spine rigs + outfit catalogs (40 at launch)
├── worlds/              # Hand-drawn neighborhood maps + zoom states
├── objects/             # Interactable prop library (1500+)
├── audio/ music/        # SFX + adaptive music stems
├── spine/ rive/         # Authoring sources (LFS) + exports
├── textures/ fonts/     # Atlas sources, font files
├── recipes/             # Cooking activity data
├── stories/             # Story Studio templates
└── events/              # Seasonal/weekly rotations (circus, holidays, weather)

pipeline/                # Deterministic asset pipeline (raw → Godot-ready)
├── importers/           # Per-format importers (spine, rive, psd, wav)
├── atlas-packer/        # Rust — packs sprite atlases, deterministic
├── localization-check/  # Validates ALL strings localized, no raw text in gameplay
├── accessibility-lint/  # Lints scenes for a11y affordances
└── content-validator/   # Licensing + age-appropriateness checks

services/                # Thin, optional backends. Game works fully without them.
├── sync-api/            # Encrypted save blobs across devices. No PII.
├── story-export/        # Opt-in server render of Story Studio exports.
└── licensing/           # Per-seat institutional activation.

tools/                   # Dev + release automation
├── scripts/             # bootstrap.sh, doctor.sh, lint-all.sh
├── dev-cli/             # miomundo CLI (TypeScript)
├── release/             # Store-metadata validators, changelog builder
└── age-test-harness/    # Automates scenario reproducibility during playtests

infra/
├── ci/                  # Reusable CI fragments
├── store-assets/        # Per-platform screenshots, icons, metadata
├── privacy/             # DPA artifacts, COPPA/DSA-Art-28/GDPR-K evidence
├── k8s/ terraform/      # Only for services/. Client has no backend needs.

docs/
├── design/pillars/      # LOAD-BEARING. The non-negotiables. Read first.
├── design/worlds/       # Per-neighborhood design docs
├── design/characters/   # Character bibles (personality, moods, hobbies)
├── design/accessibility # A11y spec per mode
├── adr/                 # Architecture Decision Records
├── pitch/ brand/        # Investor deck, brand guide, press kit
├── playtest/ runbooks/  # Protocols + on-call
└── privacy/             # Public privacy position

qa/
├── playtest-protocols/  # Written procedures for observing kids play
├── a11y-audits/         # Third-party audit reports + internal scans
├── compliance/          # COPPA/GDPR-K/Apple Kids/Play Families evidence
└── automation/          # End-to-end tests against exported builds
```

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| Add a new room/world | `apps/game/src/rooms/<name>/` + `docs/design/worlds/<name>.md` + `content/worlds/<name>/` |
| Add a new character | `content/characters/<slug>/` (rig) + `apps/game/src/characters/` + `docs/design/characters/<slug>.md` |
| Add a new interactive object | `content/objects/<slug>/` + `apps/game/src/objects/<category>/` |
| Change a gameplay rule | Almost never. Update `docs/design/pillars/` first and open an ADR. |
| Parent-facing UI | `apps/parent-gate/` (web) or `apps/game/src/ui/parent/` (in-game gate) |
| Localized string | `packages/localization/` — gameplay must remain text-free |
| Save format change | `packages/save-format/SPEC.md` + ADR + data-migration tests |
| New platform build | `apps/game-<platform>/` + `apps/game/Taskfile.yml` export target |
| Privacy-touching change | `infra/privacy/` + CODEOWNERS review from @miomundo/privacy |

## CONVENTIONS
- **Primary engine: Godot 4.3+.** GDScript first. C# allowed only for platform bridges.
- **Tabs in GDScript**, spaces elsewhere (see `.editorconfig`).
- **Orchestration**: Taskfile (`task --list`). Never Make, never a root `package.json`.
- **Package management per-leaf**: pnpm (TS), uv (Python), cargo (Rust), Godot addons (vendored).
- **Content is authored in `content/`**, imported deterministically by `pipeline/`. Game scenes reference *imported* assets only, not raw authoring files.
- **All large binaries via Git LFS.** `.gitattributes` enforces it; CI rejects non-LFS binary pushes.
- **ADR first, code second** for anything affecting gameplay pillars, save format, privacy, or monetization.
- **Commit style**: Conventional Commits with top-level dir as scope (`feat(game):`, `chore(pipeline):`).

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** add analytics, ads, crash-reporter, or social SDKs to `apps/game` or its wrappers. Third-party SDKs default to denied. Any exception requires written approval from @miomundo/privacy and an ADR.
- **NEVER** introduce timers, streaks, daily-login rewards, FOMO content, or pseudo-currency. These are instant-reject at PR review regardless of how "gentle" they seem.
- **NEVER** present a store UI to the child. All paid flows are adult-gated (`apps/parent-gate`, `apps/schools-portal`) or OS-native IAP dialogs on parent-gated screens.
- **NEVER** require network for core gameplay. Airplane-mode must stay fully playable.
- **NEVER** show raw text in gameplay UI. Icon-first, with optional TTS via `packages/accessibility`.
- **NEVER** hardcode asset paths in gameplay code. Go through `packages/core-gd`'s resource registry so the pipeline can validate references.
- **NEVER** commit into `apps/game-switch/sdk/` — NDA-protected SDK lives outside Git (see runbook).
- **NEVER** put child-identifying data (names, photos, device IDs) in telemetry, logs, or save files sent to services.
- **NEVER** batch-complete work without running `task content:validate` when `content/` changed.

## UNIQUE STYLES
- **Gameplay UI is text-free.** Parent-facing UI is multi-language (15 locales at launch).
- **Every interactive object has ≥ 3 meaningful interactions.** Enforced by `pipeline/content-validator`.
- **No fail states. No scores. No losing.** Do not reintroduce them under euphemism (e.g., "cozy milestone").
- **Offline-first architecture.** Services are optional. No service call is ever on the critical path of a scene load.
- **Accessibility modes are first-class gameplay, not toggles.** Reduced-motion and switch-control get playtested as their own SKUs.
- **Story Studio export is private by default.** MP4/PDF stays on device; sharing requires OS-native share sheet behind a parent gate.

## COMMANDS
```bash
task bootstrap          # install toolchains
task doctor             # verify env
task game:editor        # open Godot editor on apps/game
task game:run           # run desktop debug build
task content:import     # re-run asset pipeline
task content:validate   # a11y + locale + licensing checks
task lint               # all languages
task game:test          # GdUnit4 suite
task build:web          # WASM demo build
task build:all          # every platform (needs release workstation)
task release:dryrun     # simulate release without upload
```

## NOTES
- **Godot, not Unity** — chosen to avoid Runtime Fee risk on a one-time-purchase product. See `docs/adr/0001-engine-choice.md` (to be authored).
- **Switch port is Year 2.** Its SDK is gitignored; follow `docs/runbooks/switch-workstation.md`.
- **Apple Arcade is a possibility, not a plan.** Apple Arcade would require co-existing subscription packaging; any movement there is an ADR decision, not an engineering shortcut.
- **The `content/` tree is hundreds of GB at project maturity.** Shallow clones + partial LFS fetch are standard. See `docs/runbooks/partial-clone.md`.
- **Telemetry is opt-in + adult-gated + aggregated.** `packages/analytics-optin` defaults to disabled and is never present in builds shipped via the Kids Category.
- **Localization validator runs on every PR.** A PR that adds a raw string to gameplay is blocked before review.
- **Three-kid rule**: any feature touching core gameplay must be observed working with at least three kids across two age bands before merging. See `qa/playtest-protocols/`.
