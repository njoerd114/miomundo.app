# Contributing to MioMundo

Thank you for your interest. MioMundo is currently a closed development
repository; access is extended only to staff, contracted collaborators,
and audited external reviewers (accessibility, privacy, localization).

## Ground rules (non-negotiable)

These rules exist because children will use this software.

1. **No dark patterns.** No timed rewards, no streaks, no nagging, no
   FOMO, no pseudo-currency, no loot crates, no limited-time cosmetics.
   If a design proposal gestures in that direction, it is rejected at
   the door. See `docs/design/pillars/anti-dark-patterns.md`.
2. **No analytics, ads, or social SDKs in the client.** Ever. Telemetry
   is opt-in, adult-gated, aggregated, and processed with local
   differential privacy. See `infra/privacy/`.
3. **Accessibility is not optional.** Every new character, object,
   interaction, or screen must pass the `pipeline/accessibility-lint`
   suite before merge.
4. **No text in gameplay UI.** Parent-facing screens are exceptions and
   must be translated to all supported locales. See
   `packages/localization/` and `pipeline/localization-check`.
5. **Kid-safety is a hard gate.** Age-inappropriate content, network
   chat, UGC sharing outside the family, or data collection from
   minors will block merge.

## Workflow

1. Open an issue first. Describe the problem or proposal. Tag with
   `area/*`, `platform/*`, `pillar/*` labels.
2. For design changes, draft an ADR in `docs/adr/` before writing code.
3. Branch naming: `feat/`, `fix/`, `chore/`, `content/`, `doc/`,
   followed by issue number, e.g. `feat/123-maker-workshop-stools`.
4. Commit style: Conventional Commits, optional scope matching the
   top-level dir: `feat(game): add rain particle to Bosque`.
5. Every PR runs: lint, unit tests, `pipeline:content-validate`,
   `pipeline:accessibility-lint`, and at least one platform export
   smoke-build.
6. PRs require one code-review approval plus, for any change touching
   `content/`, `apps/parent-gate/`, `infra/privacy/`, `packages/accessibility/`,
   or `packages/localization/`, an approval from the corresponding owner
   (CODEOWNERS).

## Playtesting

Code that reaches master has been observed in front of a child in the
target age band. Big features require a documented playtest session in
`qa/playtest-protocols/` with at least three children across at least
two age bands.

## Review culture

MioMundo is built slowly on purpose. Prefer taste over speed. If a
feature is shippable but not delightful, it is not shippable.
