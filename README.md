# MioMundo

**One world. One price. Forever yours.**

MioMundo is a cross-platform, open-ended sandbox game for children ages 4–10.
Buy once on any platform, own it across all platforms, forever. No ads.
No in-app purchases. No subscriptions. No data harvested.

This repository is the central monorepo for the MioMundo product: game client,
content pipeline, marketing site, optional sync services, schools licensing
portal, tooling, and documentation.

## Platforms

| Platform            | Status       | Store               |
| ------------------- | ------------ | ------------------- |
| iPadOS / iOS        | Primary      | App Store (Kids)    |
| Android / Tablet    | Primary      | Play (Families)     |
| macOS               | Day-one      | App Store / Direct  |
| Windows             | Day-one      | Microsoft Store / Steam (Family) |
| Linux (Steam Deck)  | Day-one      | Steam               |
| Web (WASM)          | Demo + LMS   | miomundo.app / Schools |
| Apple TV / Android TV | Couch mode | App Store / Play    |
| Nintendo Switch     | Year 2       | eShop + physical    |

Single license where platforms allow cross-buy (Apple Universal Purchase,
Microsoft Play Anywhere, Steam). Family Sharing honored.

## Monorepo overview

```
apps/         # Game client + platform wrappers + web properties
packages/     # Shared code: core-gd, ui-kit, save format, a11y, i18n, ts/py utils
content/     # All art, audio, worlds, characters, objects, events, stories
pipeline/     # Deterministic importers & validators (art → Godot assets)
services/     # Thin optional backends: save-sync, story-export, licensing
tools/        # CLIs, dev utilities, release automation, age-test harness
infra/        # CI, store assets, privacy artifacts, terraform, k8s (for services)
docs/         # Design docs, ADRs, pitch, brand, privacy, runbooks
qa/           # Playtest protocols, a11y audits, compliance evidence
```

See [`AGENTS.md`](./AGENTS.md) for the knowledge base AI agents and new
contributors should start from.

## Quick start

Prerequisites: Godot 4 (engine), Node 20+, Python 3.12+, Rust stable, Task
(go-task), Git LFS.

```bash
git lfs install
git clone <repo> && cd MioMundo
task bootstrap        # installs all toolchains
task doctor           # verifies your environment
task game:editor      # opens Godot on the game project
```

To run a desktop debug build:

```bash
task game:run
```

## Design principles (short form)

1. No fail states. No scores. No timers. No nagging notifications.
2. The child is the director. The software is a toy, not a test.
3. Text-free UI. Pre-readers must be able to play independently.
4. Every interactable object has ≥ 3 meaningful interactions.
5. Accessibility-first. Reduced motion, switch control, colorblind variants
   are not toggles — they are first-class gameplay modes.
6. Offline-first. Network is opt-in and never required for core play.
7. Zero third-party analytics, advertising, or social SDKs in the client.
8. Every design decision passes the "grandparent test": a grandparent can pick
   up a device next to a 5-year-old and play along within 30 seconds.

Full pillars: `docs/design/pillars/`.

## Contributing

Contributions are welcome. Read `CONTRIBUTING.md` first — the design
pillars (no ads, no IAP, no dark patterns, no data harvesting) are
non-negotiable and will block PRs that violate them, no matter how
otherwise well-written. Issues and pull requests are both fine.

## License

MIT — see [`LICENSE`](./LICENSE). You may fork, modify, and redistribute
freely, including in commercial products. Vendored third-party assets
(Kenney placeholder art/audio in `content/vendor/kenney/`) are CC0.

---

MioMundo is a project of MioMundo Studios. © 2026.
