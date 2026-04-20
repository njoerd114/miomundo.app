# MioMundo v0.0.2-demo — screenshots

Auto-captured by `apps/game/test/RenderProbe.gd` (tour) and `InteractionProbe.gd` (QA).

## Tour (scene walkthrough)

| File | Scene | Description |
| --- | --- | --- |
| `01-map.png` | WorldMap | Zoomable neighborhood map. House and plaza are kid-tappable. |
| `02-casa-kitchen.png` | Casa | Kitchen interior with 7 interactables including an inner door to the bedroom. |
| `03-casa-bedroom.png` | CasaBedroom | Bedroom with bed, chest, rug, and a door back to the kitchen. |
| `04-pueblo.png` | Pueblo | Town square with 5 props + a wandering Villager NPC. |
| `05-map-return.png` | WorldMap | Return to map — proves full scene round-trip. |

## QA (interaction evidence)

| File | What it proves |
| --- | --- |
| `qa-casa-before.png` | Casa kitchen baseline state, no badges |
| `qa-casa-after-light.png` | After tap "light" on stove: persistent flame badge appears |
| `qa-casa-after-stir.png` | After tap "stir": spin animation frame (flame badge persists) |
| `qa-casa-after-warm.png` | After tap "warm": warm-color pulse frame (flame badge persists) |
| `qa-casa-torch-lit.png` | Torch lit: second flame badge appears above torch |
| `qa-casa-torch-dimmed.png` | Torch dimmed: torch flame badge REMOVED (stove flame persists — per-object state) |
| `qa-bedroom-arrival.png` | After tapping inner door → bedroom loads |
| `qa-bedroom-bed-tucked.png` | Bed tapped "tuck" → pink heart overlay appears |
| `qa-pueblo-arrival.png` | Pueblo loaded after door-out + map hotspot |
| `qa-pueblo-well-drew.png` | Well tapped "draw" → bucket overlay |
| `qa-pueblo-villager-tapped.png` | Villager tapped → wave/greet animation |

## Regenerate

```bash
rm -f ~/Library/Application\ Support/Godot/app_userdata/MioMundo/world.save.json
godot4 --path apps/game --audio-driver Dummy ++ --qa
godot4 --path apps/game --audio-driver Dummy ++ --render-probe
```

## Pixel-level verification

Pixel sampling confirms persistent state toggling works:

- Torch badge zone color before tap: pure torch color (234,165,108).
- After "light": 345 bright-orange (254,130,7 = flame badge RGB) pixels in a 20×20 window above the torch.
- After "dim": 0 flame-orange pixels in that same window — badge fully removed.
