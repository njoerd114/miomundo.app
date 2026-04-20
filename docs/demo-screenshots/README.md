# MioMundo v0.0.1-demo — screenshots

Automatically captured by `apps/game/test/RenderProbe.gd` on initial demo build.

| File | Scene | Description |
| --- | --- | --- |
| `01-map.png` | WorldMap | Zoomable neighborhood map. Casa (house) and Pueblo (plaza) are kid-tappable hotspots. |
| `02-casa.png` | Casa | Interior with 8 interactables: bed, chest, table, stool, stove, torch, barrel, door. Kid character spawns centered. |
| `03-pueblo.png` | Pueblo | Town square with 5 interactables: well, bush, flowers, sign, stump. Different ambient music bed. |
| `04-map-return.png` | WorldMap | Return to map after visiting Pueblo — proves scene round-trip. |

Art assets are Kenney CC0 placeholders (Tiny Town + Tiny Dungeon). They will be
replaced with commissioned Spine-rigged characters and hand-drawn neighborhoods
for ship. See `content/vendor/kenney/ATTRIBUTION.md`.

Regenerate: `task game:run` with `--render-probe` arg after `++`, or:

```bash
godot4 --path apps/game --audio-driver Dummy ++ --render-probe
```
