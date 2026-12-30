# Relvo CRM — Licence & Legal Compliance Audit (Day 1)

> **Status:** Draft. Day 1 audit, updated 30 Dec 2026 after the repository was recreated as a native GitHub fork (see [ADR 0001](adr/0001-fork-and-pin-twenty-v2.76.0.md)). Legal review of the Enterprise-licensed files is still open.
> **Audited target:** `twentyhq/twenty` tag `twenty/v2.76.0`, commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` (audited 2026-12-30).

Sections 1 to 7 preserve the Day 1 audit as written before the fork was created. For the current state, see section 8.

## 1. Executive Summary & Material Blockers

Auditing `twenty/v2.76.0` surfaced **three material legal/architectural findings** that directly affect Day 2 bootstrap and commercial launch:

1. **1,011 files carry `/* @license Enterprise */`** governed by *The Twenty.com Commercial License*, which explicitly states: *"Subject to the foregoing, it is forbidden to copy, merge, publish, distribute, sublicense, and/or sell the Software"* without a valid Twenty Enterprise Edition subscription (development/testing copying and modification are permitted, but publication/distribution/production use are not).
2. **Upstream Git history publication risk (BLOCKER for public push):** Pushing full unmodified upstream Git history to the **public** repository `haseeb099/Relvonix` would publish and redistribute all 1,011 Commercial-License files (and their historical versions). Qualified legal review and/or explicit written clarification from Twenty.com, PBC (or keeping the core repo private / using a stripped distribution strategy — noting AGPLv3 §13 interaction) is required before public publication.
3. **388 non-Enterprise production files statically import `/* @license Enterprise */` files** (`368` in `twenty-server`, `16` in `twenty-front`, `4` in `twenty-shared`). Enterprise code is **not** isolated in an optional `ee/` directory; it is compiled directly into the standard TypeScript/NestJS/Vite build. Additionally, **5 files inside MIT-declared `packages/twenty-shared`** carry `/* @license Enterprise */` (`RowLevelPermissionPredicate*.ts`).

---

## 2. Root Licence Structure (Verified from `LICENSE` at `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`)

The root `LICENSE` file establishes a four-part licensing model:

1. **GNU AGPLv3 (Core default):** Applies to `twenty-server`, `twenty-front`, `twenty-emails`, `twenty-front-component-renderer`, `twenty-docs`, `twenty-e2e-testing`, `twenty-companion`, `twenty-agent-skills`, `twenty-claude-skills`, and packages without an overriding MIT licence (`twenty-utils`, `twenty-website`, `twenty-zapier`, `twenty-oxlint-rules` have unspecified `package.json` license fields and inherit root AGPLv3).
2. **Additional Permission under AGPLv3 Section 7 — Twenty Application Exception:**
   - Permits developing, conveying, or operating an independent **Application** (under proprietary or any other terms) that interacts with Twenty **solely through Application Interfaces**: published HTTP APIs (REST/GraphQL), webhooks, application manifests/configuration, logic functions executed by the platform runtime, front components rendered by the component renderer, and published Twenty SDKs — provided it does not otherwise incorporate or modify Twenty core source code.
   - Bundling an Application with repository libraries via official Twenty application build tooling does not extend AGPLv3 to the Application (the libraries themselves remain under their licences).
   - **Limit:** Does NOT apply to modifications to Twenty itself (AGPLv3 including §13 applies in full) and grants NO trademark rights.
3. **MIT-Licensed Packages:** Explicitly declared in root `LICENSE`, package `LICENSE` files, and `package.json`:
   - `packages/twenty-sdk` (v2.76.0, MIT)
   - `packages/twenty-client-sdk` (v2.76.0, MIT)
   - `packages/twenty-cli` (v2.76.0, MIT)
   - `packages/create-twenty-app` (v2.54.0, MIT)
   - `packages/twenty-ui` (v2.76.0, MIT)
   - `packages/twenty-shared` (MIT — **caveat: contains 5 `@license Enterprise` files!**)
   - `packages/twenty-apps/*` (22 public apps, 4 examples, 5 fixtures, 1 internal app — all MIT)
4. **The Twenty.com Commercial License (`/* @license Enterprise */`):**
   - Production use requires a valid Twenty Enterprise Edition subscription for the correct number of hosts and seats.
   - Copying and modifying for **development and testing** is permitted without a subscription (Twenty retains all right, title, and interest in modifications).
   - **Copying, merging, publishing, distributing, sublicensing, and/or selling** is forbidden without a valid subscription.

---

## 3. Commercial Component Inventory (`/* @license Enterprise */`)

Total files with `/* @license Enterprise */` at `twenty/v2.76.0`: **1,011** (the complete raw list is held with the Day 1 working files and is not committed here).

| Package | Enterprise Files | Key Subsystems |
| --- | ---: | --- |
| `packages/twenty-server` | 946 | `core-modules/billing` (279), `permissions/internal` (264), `metadata-modules/validation-rule` (45), `workspace-manager/workspace-migration` (33), `core-modules/usage` (29), `metadata-modules/row-level-permission-predicate` (29), `core-modules/billing-webhook` (26), `core-modules/enterprise` (21), `metadata-modules/related-record-path` (21), `core-modules/sso` (19), `core-modules/event-logs` (16), `core-modules/usage-limit` (14), `core-modules/application` (10), `core-modules/auth` (10), `permissions/record-share` (10), `flat-related-record-path` (9), `flat-row-level-permission-predicate` (8), `flat-validation-rule` (8), `test/integration` (38), plus smaller modules (`emailing-domain`, `jwt`, `admin-panel`, `cloudflare`, `dns-manager`, `twenty-orm`, etc.) |
| `packages/twenty-front` | 60 | `settings/roles` RLS rule UI (24), `settings/security` SSO UI (23), `settings/domains` (3), `object-record/record-field` (3), `auth/sign-in-up` (2), `pages` (2), other (3) |
| `packages/twenty-shared` | 5 | `RowLevelPermissionPredicate*.ts` (5 files inside an MIT-declared package) |

### Runtime & Build Coupling

- **388 non-Enterprise production files** statically import `/* @license Enterprise */` files (`368` in `twenty-server`, `16` in `twenty-front`, `4` in `twenty-shared`).
- Runtime gating is enforced by `EnterprisePlanService` (`packages/twenty-server/src/engine/core-modules/enterprise/services/enterprise-plan.service.ts`) and `EnterpriseFeaturesEnabledGuard` using signed JWT verification (`ENTERPRISE_KEY` / `ENTERPRISE_VALIDITY_TOKEN`).
- **Observed seat/feature limits in code:**
  - `MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25` (`max-seats-without-organization-key.constant.ts`): Custom AI providers are complimentary up to 25 seats; above 25 seats requires an Enterprise/Organization key.
  - `IS_MULTIWORKSPACE_ENABLED` defaults to `false` in `config-variables.ts`. No hardcoded "5-workspace cap" constant was found in `twenty/v2.76.0` server source (unlike earlier Twenty versions referenced in prior Notion notes); self-hosted defaults to single-workspace mode unless `IS_MULTIWORKSPACE_ENABLED=true`, and `dpa.service.ts` uses `!IS_MULTIWORKSPACE_ENABLED` to classify self-hosted vs cloud. Commercial terms and multi-workspace SaaS hosting still require legal review.

---

## 4. Trademark Audit (`.github/TRADEMARK.md`)

- "Twenty", the Twenty logo, and `twenty.com` are trademarks of Twenty.com, PBC.
- **Permitted without permission:** Self-hosting (modified or not), truthful statements ("built on Twenty", "a fork of Twenty"), and maintaining a fork under its own distinct name and branding.
- **Prohibited without written permission:** Using "Twenty" or a confusingly similar name in product/domain/company names, using the Twenty logo, or implying official affiliation/endorsement.
- **Relvo action:** Brand cleanly as **Relvo** (`relvonix.com`), remove Twenty visual marks/logos from UI while retaining truthful copyright, licence, and "built on Twenty" attribution. Obtain trademark clearance for "Relvo" in UK/EU before commercial launch.

---

## 5. Compliant Production Build Strategy (Proposed — Requires Legal Sign-Off)

1. **Never** set a forged `ENTERPRISE_KEY`, patch `EnterprisePlanService`, weaken `EnterpriseFeaturesEnabledGuard`, or copy Enterprise implementations into proprietary repos.
2. **Resolve the 1,011-file compilation/redistribution question before initial public push:**
   - **Option A (Preferred if legally cleared):** Obtain written clarification/permission or legal counsel opinion on whether standard GitHub forking/mirroring of AGPL+Enterprise monorepo commits with `ENTERPRISE_KEY` unset (so Enterprise code is inert and never executed in production) is permissible under the Commercial License + GitHub Terms of Service.
   - **Option B (Clean-room stripping):** Strip all 1,011 `/* @license Enterprise */` files and replace the 388 import sites with minimal no-op AGPL stubs on a clean AGPL-only branch/repo. Trade-off: significant ongoing upstream merge conflict burden on every `twenty/v*` sync; requires careful engineering and testing.
   - **Option C (Commercial licence):** License Twenty Enterprise if any Enterprise features or Enterprise-marked files are needed in production.
3. **Proprietary SaaS separation:** Build `Relvo-Platform` (billing, registration, provisioning, super-admin) and `Relvo-Apps` (RingDong Connect, AI Assistant, Lead Finder, Sales Outreach, WhatsApp Business, Invoicing) as genuinely independent services/applications communicating strictly via Twenty's published Application Interfaces under the Twenty Application Exception.

---

## 6. Corresponding-Source Strategy (AGPLv3 §13)

For any network-accessible deployment of modified Relvo CRM core (AGPLv3):

1. Prominently display a **"Source Code / Licence"** link in the Relvo UI footer, About modal, and login screen pointing to the exact corresponding-source repository URL and release tag/commit SHA running in production.
2. Provide free, unauthenticated network access to the exact corresponding source (including build scripts and installation information per AGPLv3 §1 & §13) for every deployed production commit.
3. Preserve all upstream copyright headers, root `LICENSE`, package `LICENSE` files, `NOTICE.md`, and `THIRD-PARTY-NOTICES.md`.

---

## 7. Upstream Git History Publication Assessment

| Question | Assessment |
| --- | --- |
| Does `twentyhq/twenty` full Git history contain `/* @license Enterprise */` files? | **Yes** — 1,011 files at `twenty/v2.76.0` plus historical commits. |
| Does the Commercial License forbid publishing/distributing those files without a subscription? | **Yes** — literal text forbids *"copy, merge, publish, distribute, sublicense, and/or sell"*. |
| Is it safe to push full upstream history to public `haseeb099/Relvonix` without legal review? | **NO — BLOCKED pending human/legal decision.** Note: GitHub's native Fork mechanism carries GitHub ToS fork rights for public repos, whereas pushing an independent clone to a non-fork public repo (`haseeb099/Relvonix`) does not inherit GitHub's fork-network metadata. Evaluate converting/re-creating as an official GitHub fork OR obtaining legal counsel sign-off OR applying Option B before pushing publicly. |

---

## 8. Update after the fork decision (30 Dec 2026)

- The user approved **Option A**: recreate `haseeb099/Relvonix` as a native GitHub fork of `twentyhq/twenty`. The empty repository was deleted by the user, and the fork was created on 30 Dec 2026.
- `main`, `develop` and the tag `twenty/v2.76.0` all point to `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`. `main` and `develop` are protected.
- The fork contains the upstream history, including the `/* @license Enterprise */` files, as upstream publishes them.
- The Day 1 audit recommended legal sign-off before public publication. No written legal sign-off is recorded in the evidence reviewed for this document. This remains an open item for the owner; see [KNOWN-ISSUES.md](KNOWN-ISSUES.md).
- `ENTERPRISE_KEY` is not set by Relvo. No Enterprise checks have been modified.

---

## 9. Third-party dependency licence scan (Day 2, 30 Dec 2026)

The Day 2 scan covered **3,756** unique installed third-party packages on linux-x64, including development dependencies. It found **no third-party dependency declaring GPL or AGPL**; the core remains subject to the upstream AGPLv3. See [THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md) and the full inventory in [THIRD-PARTY-LICENCE-SCAN.md](THIRD-PARTY-LICENCE-SCAN.md). The scan reflects declared licences and is not legal advice.

| Finding | Packages | Action for Relvo |
| --- | --- | --- |
| GPL and AGPL dependencies | None found | AGPL obligations still come from the Twenty core itself |
| LGPL (2) | @img/sharp-libvips-linux-x64@1.3.4 (LGPL-3.0-or-later), rollup-plugin-dts@6.4.1 (LGPL-3.0-only) | Keep the LGPL notices. Keep libvips unmodified and replaceable. rollup-plugin-dts is a build-time tool |
| MPL family (6) | axe-core, dompurify, harmony-reflect, lightningcss, lightningcss-linux-x64-gnu, web-push | File-level copyleft. Keep notices; publish changes to these files if any are modified and distributed |
| Cal.com Commercial License (EE) | @calcom/embed-core, @calcom/embed-react, @calcom/embed-snippet | Removed from Relvo onboarding and getting started. The frontend booking components and the twenty-front dependency were deleted, and the server hides the booking step. twenty-website is unchanged and still uses @calcom/embed-react, so these packages remain in yarn.lock; review twenty-website separately before distributing it |
| Zapier Platform Agreement | zapier-platform-cli, zapier-platform-core, zapier-platform-schema (twenty-zapier) | Review the Zapier terms before shipping or redistributing twenty-zapier |
| Sentry FSL-1.1-Apache-2.0 | sentry CLI 0.50.0 | Build tooling only. Do not redistribute it without a further review |
| No licence declared | @recallai/desktop-sdk 2.0.29 | Used only by the companion desktop app. Exclude it from Relvo |

The table above records the Day 2 scan and has been updated with the later Cal.com change.

### Cal.com follow-up (rebranding change, 30 Dec 2026)

Relvo no longer shows Twenty's Cal.com "book a call" step. The getting-started server filter always excludes it, the trial upgrade page no longer links to it, and `/book-call` redirects to plan selection. The booking components were removed along with `@calcom/embed-react` from `packages/twenty-front/package.json`; `yarn.lock` reflects that removal. See [REBRANDING-PLAN.md](REBRANDING-PLAN.md).

Because `twenty-website` was not changed, the Cal.com packages are still installed in the monorepo. The Day 2 [THIRD-PARTY-LICENCE-SCAN.md](THIRD-PARTY-LICENCE-SCAN.md) remains a historical snapshot and was not rerun. Exclusion of `@recallai/desktop-sdk` remains a planned action. These changes do not alter the open legal review of the Enterprise-licensed files.
