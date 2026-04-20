# MioMundo v0.0.4-demo — screenshots

Auto-captured by `apps/game/test/RenderProbe.gd` and `InteractionProbe.gd`.

## Tour

| File | Scene | Description |
| --- | --- | --- |
| `01-map.png` | WorldMap | Zoomable map. House and plaza are kid-tappable. |
| `02-casa-kitchen.png` | Casa | Kitchen with 7 interactables including the inner door. |
| `03-casa-bedroom.png` | CasaBedroom | Bedroom with bed, chest, rug, door-back. |
| `04-pueblo.png` | Pueblo | Town square with 5 props + wandering Villager NPC. |
| `05-map-return.png` | WorldMap | Return after full round-trip. |

## QA evidence

| File | Proves |
| --- | --- |
| `qa-casa-before.png` | Casa baseline |
| `qa-casa-after-light.png` | Stove lit: persistent orange flame badge |
| `qa-casa-after-stir.png` | Spin animation (badge persists) |
| `qa-casa-after-warm.png` | Warm pulse (badge persists) |
| `qa-casa-torch-lit.png` | Torch lit: second flame badge |
| `qa-casa-torch-dimmed.png` | Torch dimmed: torch flame removed, stove flame persists |
| `qa-door-progress-1.png` | Door tap 1: 1 gold pip + 2 hollow (progress indicator) |
| `qa-door-progress-2.png` | Door tap 2: 2 gold pips + 1 hollow |
| `qa-door-progress-3-swinging.png` | Door tap 3: all 3 pips filled + door rotates & fades |
| `qa-bedroom-arrival.png` | Arrived in bedroom after door swing |
| `qa-bedroom-bed-tucked.png` | Bed tapped: pink heart overlay |
| `qa-pueblo-arrival.png` | Pueblo loaded |
| `qa-pueblo-well-drew.png` | Well drew: bucket overlay |
| `qa-pueblo-villager-tapped.png` | Villager tapped: wave animation |

## Regenerate

```bash
task game:smoke
task game:qa
task game:render-probe
```

Probes run via `apps/game/test/run-probe.sh`, which waits for the probe to
emit `READY_FOR_EXIT` and then SIGTERMs — matching the user's window-close
path. No ObjectDB leak warnings in either probe output.
