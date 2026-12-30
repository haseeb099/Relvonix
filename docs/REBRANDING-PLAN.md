# Relvo CRM — Phase 1 Rebranding Plan & Brand Surface Inventory

**Product:** Relvo (full name: Relvo CRM)  
**Domain:** `relvonix.com`  
**Pinned Upstream Base:** `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`)  
**Repository:** `https://github.com/haseeb099/Relvonix`  
**Notion Tasks:** D03 (Branding), D04 (Branded emails & domain settings), D05 (Demo build & smoke tests)

---

## 1. Visual Identity Specification

Relvo uses an original visual identity designed to be clearly distinct from Twenty CRM while preserving upstream layout ergonomics and full trademark/licence compliance:

| Token | Value | Usage |
| --- | --- | --- |
| Product Name | `Relvo` | UI titles, login headings, email subjects/copy, PWA short name |
| Full Product Name | `Relvo CRM` | PWA name, email footer entity, meta descriptions |
| Domain | `relvonix.com` | Website, app (`app.relvonix.com`), docs (`docs.relvonix.com`), sender email |
| Primary Brand Color | `#1E3A8A` (Deep Indigo) | Theme color, logomark gradient, PWA manifest |
| Interactive Accent | `#4F46E5` (Indigo) | Accent highlights |
| Secondary Accent | `#0D9488` / `#14B8A6` (Teal) | Logomark directional accent & status highlight |
| Dark Surface | `#0F172A` (Deep Slate) | Logomark base, wordmark text |
| Logomark Asset | `packages/twenty-front/public/images/brand/relvo-logo.svg` | Geometric `R` monogram with teal forward accent |
| Wordmark Asset | `packages/twenty-front/public/images/brand/relvo-wordmark.svg` | Logomark + `Relvo` wordmark |
| Favicon Asset | `packages/twenty-front/public/images/brand/relvo-favicon.svg` | Browser tab favicon |

---

## 2. Centralization & Upstream Compatibility Strategy

To minimize merge conflicts during future upstream Twenty synchronizations:

1. **Single Source of Truth:** All brand tokens live in `packages/twenty-shared/src/constants/BrandConfig.ts` (`RELVO_BRAND`), exported via `twenty-shared/constants`.
2. **Zero Internal Renames:** Package names (`twenty-front`, `twenty-server`, `twenty-emails`, `twenty-shared`, `twenty-ui`), TypeScript namespaces, GraphQL/REST API contracts, environment variable keys, and database identifiers are intentionally preserved.
3. **Minimal Diff Surface:** Only customer-facing brand surfaces (HTML head, PWA manifest, logos, titles, auth screens, onboarding assets, email templates, default sender config, and docs/legal links) are updated to reference `RELVO_BRAND`.
4. **Licence & Trademark Compliance:**
   - Per Twenty's Trademark Policy, Relvo does not use Twenty's logo or imply endorsement/affiliation, and uses distinct branding across all customer-facing surfaces.
   - Per AGPLv3 §13, Relvo displays a visible **"Built on Twenty · Source Code & Licence"** attribution and corresponding-source link (`https://github.com/haseeb099/Relvonix`) on the authentication screen footer, in email footers, and in Settings → Privacy safeguards.
   - All upstream `LICENSE`, `NOTICE`, and copyright headers are preserved intact.

---

## 3. Customer-Facing Brand Surface Inventory (`twenty/v2.76.0`)

| Surface | File(s) | Classification | Phase 1 Action |
| --- | --- | --- | --- |
| HTML title, meta, OG/Twitter tags, favicon | `packages/twenty-front/index.html` | **Rebrand** | Updated title/meta to Relvo, theme-color to `#1E3A8A`, favicon to `/images/brand/relvo-favicon.svg`, removed upstream GitHub social card URLs. |
| PWA Web App Manifest | `packages/twenty-front/public/manifest.json` | **Rebrand** | Updated `short_name`, `name`, `theme_color`, and icon references to Relvo. |
| Brand SVG Assets | `packages/twenty-front/public/images/brand/relvo-{logo,wordmark,favicon}.svg` | **Rebrand** | Created original Relvo SVG logomark, wordmark, and favicon. |
| Dynamic Page Title fallback | `packages/twenty-front/src/utils/title-utils.ts` | **Rebrand** | Replaced fallback `'Twenty'` with `RELVO_BRAND.name`. |
| 404 Page Title | `packages/twenty-front/src/pages/not-found/NotFound.tsx` | **Rebrand** | Replaced `Page Not Found \| Twenty` with `Page Not Found \| Relvo`. |
| Auth Welcome Heading | `packages/twenty-front/src/pages/auth/SignInUp.tsx` | **Rebrand** | Replaced `Welcome to Twenty` with `Welcome to Relvo`. |
| Auth Primary Logo | `packages/twenty-front/src/modules/auth/components/Logo.tsx` | **Rebrand** | Default primary logo points to `RELVO_BRAND.logoPath`. |
| Auth Terms & Privacy URLs | `packages/twenty-front/src/modules/auth/utils/getTwentyWebsiteUrl.ts` | **Rebrand** | Base URL uses `RELVO_BRAND.websiteUrl` (`https://relvonix.com`). |
| Auth Footer & AGPL Source Offer | `packages/twenty-front/src/modules/auth/sign-in-up/components/FooterNote.tsx` | **Rebrand + Attribution-required** | Updated copy to Relvo and added `Built on Twenty · Source Code & Licence` link to `RELVO_BRAND.sourceCodeUrl`. |
| Default Workspace & Nav Logo | `packages/twenty-front/src/modules/ui/navigation/navigation-drawer/constants/DefaultWorkspaceLogo.ts` | **Rebrand** | Replaced `twentyhq.github.io/.../twenty-logo.png` with `RELVO_BRAND.logoPath`. |
| Onboarding & Getting Started Logos/Copy | `OnboardingPulsingLogo.tsx`, `OnboardingHeader.tsx`, `OnboardingImportPreviewSyncBadge.tsx`, `GettingStartedBookCallSummary.tsx`, `GettingStartedImportPreview.tsx` | **Rebrand** | Replaced `/images/integrations/twenty-logo.svg` and `Twenty team`/`Twenty fields` strings with Relvo equivalents. |
| Documentation Base URL | `packages/twenty-shared/src/constants/DocumentationBaseUrl.ts` | **Rebrand** | Routed `DOCUMENTATION_BASE_URL` through `RELVO_BRAND.docsUrl` (`https://docs.relvonix.com`). |
| Privacy Safeguards Source Link | `packages/twenty-front/src/modules/settings/privacy/constants/TwentyRepositoryUrl.ts` | **Attribution-required** | Updated `TWENTY_REPOSITORY_URL` to `RELVO_BRAND.sourceCodeUrl` (symbol name kept for upstream compatibility). |
| Email Head, Logo, Footer & Intro | `packages/twenty-emails/src/components/{BaseHead,Logo,Footer,WhatIsTwenty}.tsx` | **Rebrand + Attribution-required** | Branded to Relvo with `relvonix.com` links, corresponding-source link, and `Built on Twenty (AGPLv3)` attribution. |
| Transactional Email Templates | `packages/twenty-emails/src/emails/*.email.tsx` | **Rebrand** | Replaced customer-facing `Twenty` copy and `app.twenty.com` preview URLs with Relvo / `relvonix.com`. |
| Server Default Email Sender | `packages/twenty-server/src/engine/core-modules/twenty-config/config-variables.ts` | **Rebrand** | Updated defaults: `EMAIL_FROM_ADDRESS = RELVO_BRAND.emailFromAddress` (`noreply@relvonix.com`), `EMAIL_FROM_NAME = RELVO_BRAND.emailFromName` (`Relvo`). |
| Internal Package Names, APIs, DB, Env Keys | `packages/twenty-*`, GraphQL/REST, Postgres schemas, `TWENTY_*` env vars | **Keep** | Preserved unchanged for upstream compatibility. |
| Upstream Licences & Copyright Headers | `LICENSE`, package `LICENSE` files, `@license` headers | **Attribution-required (Keep)** | Preserved intact without modification. |
| Locale `.po` / Generated Catalogs | `packages/twenty-front/src/locales/`, `packages/twenty-emails/src/locales/` | **Keep (Phase 2 i18n)** | English source strings rebranded; non-English Lingui extraction/translation deferred to localization pass to avoid noisy 40-file diffs in Phase 1. |
