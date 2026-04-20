# docs/adr

Architecture Decision Records. One file per decision, immutable once accepted.

## Naming
`NNNN-kebab-title.md` — zero-padded 4 digits, sequential, never reused. Example: `0001-engine-choice.md`.

## Required template (see `_template.md`)
- **Status**: proposed / accepted / deprecated / superseded-by-NNNN
- **Context**: the forces at play, briefly
- **Decision**: what was decided, active voice
- **Consequences**: positive, negative, and neutral implications
- **Alternatives considered**: what was rejected and why

## WHEN TO WRITE AN ADR
- Any change to `docs/design/pillars/`.
- Any change to `packages/save-format/SPEC.md`.
- Engine / language / framework adoption or retirement.
- Privacy surface area changes (new data collected, new service).
- Monetization or distribution changes.
- Breaking API on `services/*`.

## CONVENTIONS
- **Short is a feature.** 1–2 pages typical. If longer, probably two decisions.
- **Never edit an accepted ADR.** To change the outcome, write a new ADR that supersedes it and update `Status` on the old one.
- **Link from the code** that implements the decision (`// See: docs/adr/0007-...`).

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** back-fill ADRs for routine changes. Noise dilutes the signal.
- **NEVER** write speculative ADRs. ADRs are decisions, not proposals. Use an RFC issue for exploration.
