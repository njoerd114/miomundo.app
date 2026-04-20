# apps/parent-gate

Adult-only web flows. **Never presented to the child in-game.** Triggered from OS share sheets or deep links the child cannot reach.

Flows:

- Redeem family license codes
- Add devices to a family license
- Email gift licenses
- View/revoke sync-api devices
- Cancel an accidental purchase

Stack: Astro + Solid islands (shared with `apps/web-marketing`).

## CONVENTIONS
- **Every flow starts with an age gate**: a simple math problem (e.g., "what is 7 × 4?"). Adjusts difficulty regionally to match local "reasonable adult" standards.
- **No "Sign in with Google/Apple" on the first touchpoint.** Identity is only requested for license management, never for the age-gate itself.
- **Localized into 15 languages.** Uses `packages/localization`.
- **No gameplay content referenced.** Parents should not be able to browse characters or objects from this surface.

## ANTI-PATTERNS (THIS PROJECT)
- **NEVER** present this UI inside the game client. It is an out-of-band web flow. Deep-links from the game open the OS browser.
- **NEVER** embed marketing or upsell language. This is operational, not acquisition.
- **NEVER** auto-consent to email marketing. Every newsletter opt-in is explicit.
- **NEVER** render this site on child-primary devices' default browser without going through an app-side intent to launch. Mitigates accidental child access.

## UNIQUE STYLES
- The entire site is server-rendered, no JS required for core flows. Islands are only used for the redeem-code form and the license-devices list.
- Uses the same brand tokens as `web-marketing/` but a quieter palette — communicates "this is the adult area".
