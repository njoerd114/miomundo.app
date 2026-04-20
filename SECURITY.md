# Security Policy

MioMundo is used by children. Security reports are taken seriously.

## Reporting a vulnerability

Email `security@miomundo.studio` with the word `SECURITY` in the
subject line. Please do **not** open public issues for security
vulnerabilities.

Include:

- A clear description of the issue and impact
- Steps to reproduce, if available
- Platform(s) affected (iOS, Android, Web, desktop, Switch)
- Your preferred credit handle (optional)

We aim to acknowledge reports within 2 business days and provide a
fix or mitigation plan within 30 days for critical issues.

## Scope

In scope:

- The game client (`apps/game` and platform wrappers)
- Optional sync / licensing / story-export services (`services/`)
- The marketing site, schools portal, and parent-gate flows

Out of scope:

- Third-party stores (Apple App Store, Google Play, Steam)
- Platform SDK vulnerabilities — report to the platform vendor

## Kid-safety adjacent disclosures

If you believe you have found a way to extract child data, bypass
the parent gate, or enable a dark-pattern path, this is treated as
a P0 security issue regardless of technical severity.
