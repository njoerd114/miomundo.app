# qa/

Quality assurance for a product used by children. Heavier on process, lighter on automation than adult software.

## STRUCTURE
```
playtest-protocols/   # How we observe kids play. Consent forms, scripts, debrief formats.
a11y-audits/          # Third-party and internal accessibility audit reports.
compliance/           # COPPA / GDPR-K / Apple Kids / Play Families evidence.
automation/           # End-to-end tests against exported platform builds.
```

## CONVENTIONS
- **Three-kid rule**: every core-gameplay feature is observed with ≥3 kids across ≥2 age bands before merge. Recordings + notes → `playtest-protocols/sessions/`.
- **Face-blur required** on any playtest recording. Audio edited to remove identifying references.
- **Consent is granular.** Separate consent for observation, recording, excerpting for marketing. Revocable.
- **Automation tests run on exported builds**, not editor mode. They catch export regressions (signing, bundling, entitlements).

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** merge a core-gameplay feature without the three-kid evidence in this directory.
- **NEVER** share playtest recordings outside of the approved internal channel. No team Slack, no team drive shares with outside parties, no cloud AI transcription services.
- **NEVER** use a kid's real name in automation test fixtures. Use studio-approved placeholder names from `playtest-protocols/placeholder-names.md`.

## UNIQUE STYLES
- Playtest protocols are written to be usable by a non-engineer facilitator. Step-by-step, ≤1 page per session, explicitly scripted.
- Audit reports include the date, auditor, scope, findings, and follow-up PRs. Stale audits (>12 months) auto-flagged in a scheduled check.
