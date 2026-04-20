# packages/accessibility

Runtime accessibility services for the Godot client. Used by every scene.

**Accessibility modes are first-class gameplay, not preferences.** Every feature ships in every mode or it doesn't ship.

## STRUCTURE
```
Accessibility.gd         # Autoload. Publishes signals: reduced_motion_changed, high_contrast_changed, ...
modes/
├── reduced_motion.gd    # Particle density ≤20%, tween duration ×2, camera shake disabled
├── high_contrast.gd     # Alt palette LUT applied to sprites/UI
├── colorblind.gd        # Deuteranopia / protanopia / tritanopia palettes
├── switch_control.gd    # Single-switch / dual-switch scanning
├── one_hand.gd          # Reflows UI to reachable zone for a single thumb
└── low_stim.gd          # Muted audio, muted palette, no sudden motion
tts/                     # Text-to-speech wrapper (parent-facing UI only)
tests/
```

## WHERE TO LOOK
| Task | Location |
| --- | --- |
| Particle density too high in reduced-motion | `modes/reduced_motion.gd` — scale factor |
| Switch-control skipping an interactable | Add `focusable = true` + `a11y_group` on the node, verify `accessibility-lint` passes |
| Colorblind palette regression | `modes/colorblind.gd` + re-run `task content:validate` |
| Parent-facing text not spoken | `tts/TTSService.gd` — ensure node has `a11y_read` label key |

## CONVENTIONS
- **Every interactable must declare `a11y_group`** (`character`, `object`, `ui-control`, `navigation`). Used by switch-control scanning.
- **Modes compose.** Reduced-motion + colorblind + switch-control must all be enabled simultaneously without regression. Matrix-tested.
- **No mode is a "lite version."** Reduced-motion players see different animations, not fewer features. Switch-control players interact with everything — it just takes longer.
- **TTS is parent-facing only.** Gameplay text-free rule holds; TTS exists for Settings, age-gate, privacy screens.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** gate a feature on "keyboard/mouse/touch only". Switch-control must reach every focusable.
- **NEVER** convey information by color alone. Icons + shape + motion must carry the signal. Validator enforces.
- **NEVER** play a sound-only cue. Every audio cue needs a visual counterpart for hard-of-hearing players.
- **NEVER** use "Accessibility" as the label for the settings screen shown to kids. The UI is icon-based. "Accessibility" only appears in the adult-gated Settings, localized.

## UNIQUE STYLES
- **`a11y_group` is taxonomy, not tagging.** Exactly one group per node. Switch-control uses groups to build the scan tree; mis-grouping breaks navigation.
- **Third-party audited annually.** Contracts in `qa/a11y-audits/` — find the current auditor before a feature lands that changes input model or visual language.
