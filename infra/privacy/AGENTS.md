# infra/privacy

Compliance artifacts. Evidence that MioMundo actually does what it says about privacy.

**CODEOWNERS-gated: `@miomundo/privacy` + `@miomundo/legal` must approve every change.**

## STRUCTURE
```
coppa/                 # Children's Online Privacy Protection Act (US) evidence
gdpr-k/                # GDPR Article 8 (child consent) evidence (EU)
dsa-art-28/            # Digital Services Act Article 28 (EU) evidence
apple-kids-category/   # App Store Kids Category declaration + review feedback
play-designed-for-families/
licenses/              # Third-party software & asset licenses + receipts
dpa-templates/         # Data Processing Agreement drafts for schools/institutions
privacy-manifest/      # Apple Privacy Manifest (PrivacyInfo.xcprivacy) source of truth
data-flow-diagrams/    # What data moves where. Kept current.
subprocessor-list.md   # Everyone who could conceivably see user data. Aim: very short list.
```

## WHEN TO UPDATE
- Any new third-party library with a non-trivial license (anything other than MIT/Apache/BSD-like).
- Any new backend service introduced under `services/`.
- Any change to what the game stores, sends, or logs.
- Before every major store submission (iOS, Android, Switch) — `privacy-manifest/` drives Apple submission.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** update these files without privacy+legal review on the PR.
- **NEVER** check in signed agreements or sensitive contracts here. Those live in a separate secure store referenced by placeholder.
- **NEVER** let this directory drift from reality. An out-of-date privacy-manifest is a kid-safety incident waiting to happen.

## UNIQUE STYLES
- **Public-facing version** of the privacy position is `docs/privacy/` (plain-language parent-facing). This directory is the audit-grade counterpart.
- **No secrets in git.** DPA signatures, legal contracts, and platform confidential feedback are stored in a separate access-controlled vault; this directory contains only placeholder indexes.
