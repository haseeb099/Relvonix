# Relvo customizations

> **Status:** Draft, 30 Dec 2026. Lists the Relvo changes proposed in the governance and documentation pull request. Update this file whenever Relvo changes an upstream file.

Relvo keeps changes to upstream files small so upstream syncs stay manageable. New Relvo files do not conflict with upstream unless upstream later adds a file with the same path.

## Modified upstream files

| Path | Upstream state at `twenty/v2.76.0` | Relvo change | Reason | Conflict risk on upstream sync |
| --- | --- | --- | --- | --- |
| `AGENTS.md` | Symlink to `CLAUDE.md` | Replaced by the Relvo `AGENTS.md`, which points to the unchanged `CLAUDE.md` | Canonical Relvo agent instructions | Low to medium. If upstream changes the symlink or its target, review and keep the Relvo file while carrying over relevant upstream guidance from `CLAUDE.md`. |
| Relvo branding (D03–D05): customer-facing files listed in [REBRANDING-PLAN.md](REBRANDING-PLAN.md) | Customer-facing Twenty branding in the frontend, PWA manifest, email templates and default email sender | Rebranded as Relvo using `RELVO_BRAND`; added visible "Built on Twenty" attribution and a source-code link. Internal package names, APIs and database identifiers are unchanged | Distinct Relvo visual identity with preserved AGPL and trademark notices | Medium. Prefer resolving upstream changes toward the central brand configuration |
| Cal.com booking removal: `packages/twenty-front/package.json`, `packages/twenty-front/vite.config.ts`, `packages/twenty-front/src/pages/onboarding/BookCall.tsx`, `UpgradeFreeTrial.tsx`, `GettingStartedCustomStepActions.ts`, the getting-started filter and service in `twenty-server`, and `yarn.lock`; deleted booking-only components and helpers | Twenty sales booking through `@calcom/embed-react` | Removed the booking step, its frontend components and the `twenty-front` dependency; old `/book-call` links redirect to plan selection | Avoid using the Cal.com Commercial License (EE) embed in the Relvo application | Medium. On upstream sync, do not reintroduce the embed or its dependency |
| English catalogs for twenty-front and twenty-emails, frontend src/utils/i18n/dynamicActivate.ts | English translations used Twenty branding | Compiled Relvo English translations and added English fallbacks for new frontend messages in other locales | Prevent missing translation identifiers and old branding from appearing | Low to medium. Regenerate English catalogs with Lingui after resolving conflicts |
| Follow-up branding pass: additional twenty-front and twenty-server files, see [REBRANDING-PLAN.md](REBRANDING-PLAN.md) section 6 | Remaining Twenty user-facing copy, community and partner links, and trust center links | Renamed user-facing copy to Relvo; replaced or removed upstream community, partner, ChatGPT app and trust center links; added server-side English fallback for new messages | Consistent Relvo branding without changing internal identifiers or legal notices | Medium. Check branding when synchronizing these files |

## New Relvo files

| Path | Purpose |
| --- | --- |
| `PLAN.md`, `CHANGELOG.md`, `NOTICE.md`, `THIRD-PARTY-NOTICES.md` | Root governance and attribution files |
| `SECURITY.md`, `CONTRIBUTING.md` | Root Relvo sections; upstream versions remain unchanged in `.github/` |
| `docs/README.md` and the other `docs/` files, `docs/adr/` | Relvo documentation, including Day 2 environment setup, baseline test and dependency licence documents |
| `.github/pull_request_template.md` | Relvo PR checklist (upstream has no PR template) |
| `.github/workflows/upstream-sync.yml` | Check-only upstream sync workflow |
| `.cursor/rules/*.mdc` | Scoped Cursor rules that refer to `AGENTS.md` |
| `packages/twenty-shared/src/constants/BrandConfig.ts` and its test, `packages/twenty-front/public/images/brand/relvo-*.svg`, `docs/REBRANDING-PLAN.md` | Central Relvo brand configuration, original visual assets and branding inventory |

## Unchanged upstream files

The root `README.md`, `LICENSE`, `CLAUDE.md`, `.github/SECURITY.md`, `.github/CONTRIBUTING.md`, `.github/TRADEMARK.md` and all 60 inherited upstream workflow files are unchanged.
