# apps/game

Godot 4 project. Primary game client. All platform wrappers under `apps/game-*` derive from this.

## STRUCTURE
```
src/
├── autoload/           # Godot singletons (Save, Audio, InputRouter, Accessibility, I18n, World)
├── boot/               # Boot.tscn first scene, splash → parent-gate-on-first-run → map
├── systems/
│   ├── input/          # Multi-touch router, controller mapping, switch-control
│   ├── audio/          # Adaptive-music mixer, spatial SFX, TTS hook
│   ├── save/            # Serializer using packages/save-format
│   ├── i18n/           # Wrapper over packages/localization
│   ├── a11y/           # Reduced-motion / switch-control / colorblind runtime
│   ├── story-studio/   # Recording + playback + export pipeline
│   └── parent-gate/    # Adult age-gate UI, gating network + store flows
├── world/              # The zoomable single-map world (map, streaming, time, weather)
├── characters/         # Character controllers + mood FSMs (content lives in /content)
├── objects/            # Interactable objects (must declare ≥3 interactions)
├── rooms/              # One subdir per neighborhood (casa, pueblo, escuela, granja, playa, bosque, taller, estudio, portales)
├── ui/
│   ├── hud/            # In-game HUD (icon-only)
│   ├── map/            # Zoomable world map
│   └── parent/         # In-game adult-gated screens (Settings, Licenses, Privacy)
└── dev/                # Debug panel, scene pickers, test scaffolding
addons/                 # Vendored Godot addons (GdUnit4, Input Helper, etc.)
test/                   # GdUnit4 tests: unit, integration, playmode
brand/                  # Game icon SVG, boot logo, per-platform icon variants
```

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| New interactable object | `src/objects/<category>/` + `content/objects/<slug>/` — must implement `Interactable` interface with ≥3 verbs |
| New character behavior | `src/characters/` + mood FSM in `src/characters/moods/` |
| New room | `src/rooms/<slug>/<Slug>.tscn` + `content/worlds/<slug>/` + design doc |
| Multi-touch fix | `src/systems/input/InputRouter.gd` |
| Save bug | `src/systems/save/` (wraps `packages/save-format`) |
| Parent-facing screen | `src/ui/parent/` — MUST be translated (all 15 locales) |
| Performance issue | Start with `dev/debug-panel` + `src/world/streaming/` — world streams in async, never blocks scene load |

## CONVENTIONS
- **GDScript first.** C# only for iOS/Android native bridges.
- **Tabs, 4-space display.** Matches Godot editor default.
- **Naming**: `PascalCase.gd` for classes, `snake_case` for functions, `CONSTANT_CASE` for consts. `_private_method` prefix for non-public.
- **Scenes use PascalCase** (e.g. `Casa.tscn`), scripts use the same stem.
- **Resource paths always via `Res` registry** (`packages/core-gd`). Never hardcode `res://`; the content validator will flag it.
- **Signals over polling.** Every interactable emits `interacted(verb, actor)` — UI/FX listen.
- **Autoload order matters**: `I18n → A11y → Audio → Save → InputRouter → World`. See `project.godot`.
- **Every scene must be runnable in isolation** (F6). Store test fixtures in `test/playmode/fixtures/`.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** load `content/**/raw/*` paths directly. Gameplay only references pipeline-imported assets under `res://assets/imported/`.
- **NEVER** block the main thread on save or network. Use `Save.save_async()`.
- **NEVER** show a dialog a child can't dismiss without reading text. Use icon-only modals.
- **NEVER** emit a `confirm` / `warning` / `error` dialog to the child. Errors become playful animations; critical adult-level errors go behind the parent gate.
- **NEVER** add a scene transition loading screen longer than 0.8s. World streams; rooms swap instantly.
- **NEVER** rely on `OS.get_unique_id()` or similar device identifiers anywhere under `src/`.

## UNIQUE STYLES
- **Rooms are data, not hierarchies.** Each room is a scene that composes objects from `src/objects/`. Avoid deep scene inheritance; prefer composition.
- **The Interactable contract** (see `src/objects/Interactable.gd`): every tappable declares `verbs: Array[StringName]` with ≥3 entries. `pipeline/content-validator` rejects builds otherwise.
- **Mood FSMs publish hints, never demands.** A hungry character *shows* hunger; the kid decides if/when/how to respond.
- **Camera is the child's camera.** Zoom and pan are always kid-controlled. No cutscene cameras. No forced focus.

## COMMANDS
```bash
task game:editor                 # open the editor
task game:run                    # desktop debug build
task game:test                   # GdUnit4 full suite
task game:export:ios             # iOS IPA (macOS + signing required)
task game:export:android         # Android AAB
task game:export:web             # WASM build
```

## NOTES
- First-run flow: `Boot → splash → LocaleDetect → A11yDetect → ParentGateOnFirstRun(age gate if region requires) → Map`.
- Sub-0.8s scene load target: exports pre-warm character atlases in `Boot`.
- Switch/tvOS builds disable Story Studio server export and pure-touch-only affordances (controller-only variants).
