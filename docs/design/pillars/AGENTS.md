# docs/design/pillars

**LOAD-BEARING.** These are the non-negotiables. Every design decision in the entire project is evaluated against them.

## Pillars

1. **`no-fail-states.md`** — No losing, no scoring, no countdown timers, no "try again" screens.
2. **`child-as-director.md`** — The child invents the narrative. The software provides toys, never assignments.
3. **`text-free-gameplay.md`** — Pre-readers play fully. Parent-facing UI is the only localized surface.
4. **`every-object-three-verbs.md`** — Interactables have ≥3 meaningful interactions. Enforced by `pipeline/content-validator`.
5. **`offline-first.md`** — Airplane mode stays playable, forever.
6. **`anti-dark-patterns.md`** — No streaks, no FOMO, no pseudo-currency, no gacha, no pressure, no nags.
7. **`privacy-is-the-product.md`** — No third-party SDKs, no PII, no profiling. Ever.
8. **`accessibility-is-gameplay.md`** — Every mode is first-class. Reduced-motion is not "lite".
9. **`grandparent-test.md`** — A grandparent can pick up a device next to a 5-year-old and play along within 30 seconds.
10. **`three-kid-rule.md`** — Every core-gameplay feature is observed with ≥3 children across ≥2 age bands before merge.

## WHEN TO READ
- Before proposing any new feature.
- Before writing any ADR.
- When reviewing a PR that adds/changes user-visible behavior.
- When saying "no" to a stakeholder and you need the vocabulary.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** paraphrase a pillar to soften it. If a pillar is inconvenient, it's still the pillar.
- **NEVER** propose a "balanced" compromise that fuzzes a pillar. Pillars are binary.
- **NEVER** revise a pillar without: a cross-team review, a documented motivating example, and the studio head's sign-off. Pillar changes are business-critical.
