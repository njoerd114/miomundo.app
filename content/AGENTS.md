# content/

All source-of-truth art, audio, worlds, characters, events, stories.

**Everything here is either LFS-tracked binary or declarative JSON/YAML.** Gameplay code never reads these files directly; the `pipeline/` imports them into `apps/game/assets/imported/`.

## STRUCTURE
```
characters/<slug>/
├── rig.spine           # Spine authoring source (LFS)
├── atlas.psd           # layered source (LFS)
├── outfits.json        # declarative outfit catalog
├── moods.json          # which mood animations exist in the rig
└── bible.md            # personality, voice, hobbies (linked from docs/design/characters)

worlds/<slug>/
├── map.kra             # hand-drawn neighborhood source (LFS)
├── layers.json         # zoom states + hotspot geometry
└── ambient/            # background music stems + ambient SFX

objects/<slug>/
├── sprite.spine | sprite.rive
├── interactions.json   # MUST declare ≥3 verbs; validator enforces
├── sfx/                # per-verb SFX
└── icon.svg            # icon for UI mentions

events/<slug>/
├── event.json          # schedule (cron-like, timezone-safe), scope, assets
└── preview.webp        # adult-facing preview image

recipes/<slug>.json     # Cooking activity data (ingredients, verbs, outcomes)
stories/<slug>/         # Story Studio templates (scene layout + suggested stickers)
```

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| Add outfit | `characters/<slug>/outfits.json` + export layer in `atlas.psd` |
| Add interactable object | `objects/<slug>/` — MUST include `interactions.json` with ≥3 verbs |
| Add event | `events/<slug>/event.json` — designer defines schedule, no code change |
| Change ambient track | `worlds/<slug>/ambient/` — replace stem, keep filename |
| Asset rejected by validator | Run `task content:validate` locally, read the JSON error report |

## CONVENTIONS
- **All binaries LFS.** Enforced by `.gitattributes` + CI pre-receive hook.
- **Snake_case filenames.** No spaces, no uppercase, ASCII only.
- **Slugs are permanent.** Renaming a slug is a migration — requires ADR + save compatibility shim.
- **Authoring sources live next to exports** (Spine `.spine` + exported `.atlas/.json` in same folder). The pipeline reads authoring sources and re-exports deterministically.
- **No raw text in assets** that appears in gameplay. Character "speech" is gibberish audio or pictogram bubbles. Parent-facing asset text goes through `packages/localization`.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** reference `content/` paths from GDScript. Gameplay reads `res://assets/imported/<slug>/...` only. The import pipeline is the boundary.
- **NEVER** commit a PNG / WEBP / WAV / OGG without LFS. CI rejects. Use `git lfs track` if a new extension is added.
- **NEVER** upload third-party assets without entry in `licensing.yml` (name, license, purchase receipt link, expiry if any).
- **NEVER** include real children's voices, photos, or likenesses. All faces are illustrated. Voice work is recorded by adult VAs directed to age-appropriate gibberish/onomatopoeia only.
- **NEVER** add "gift box" style cosmetic grab-bags. No rarity, no gacha framing. Items are discovered by interaction, not by randomization.
- **NEVER** commit into `characters/` without filling `bible.md` — characters without personality break the three-kid playtest.

## UNIQUE STYLES
- **Moodboards live in `docs/design/characters/<slug>/moodboard/` — not here.** This directory is for shippable assets, not inspiration.
- **Seasonal events are additive, never destructive.** A winter event adds snow particles to `worlds/granja`; it never removes or gates existing content.
- **Accessibility variants are mandatory, not optional.** Every new character outfit must render correctly under reduced-motion and colorblind palettes. `pipeline/accessibility-lint` verifies.

## COMMANDS
```bash
task content:import             # re-import everything → assets/imported
task content:validate           # a11y + license + interaction-verb checks
task pipeline:atlas-packer:run  # re-pack sprite atlases (Rust, deterministic)
```

## NOTES
- At maturity, this tree is hundreds of GB. Use `git lfs pull --include` patterns during partial clones. See `docs/runbooks/partial-clone.md`.
- Spine runtime is GPL-with-commercial-license; license receipt is archived under `infra/privacy/licenses/spine.pdf`.
- Rive is used for UI + reactive small props. Spine is used for characters + large animated objects. Pick Rive for anything ≤ 200 KB and touch-reactive; Spine for skeletal humans/creatures.
