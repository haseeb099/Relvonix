# Relvo CRM — Verified Free Self-Hosted Feature Inventory

> **Status:** Draft (verified statically against `twenty/v2.76.0`, commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`; runtime verification of individual features still pending; the Day 2 environment checked only server and frontend health)

## Core CRM & Platform Capabilities (AGPLv3 / MIT — No Enterprise Key Required)

| Area | Capability | Verification Basis |
| --- | --- | --- |
| Core CRM Objects | People, Companies, Opportunities, Notes, Tasks, Activities, Timeline | `packages/twenty-server/src/modules/` (AGPLv3) |
| Data Model | Custom objects, custom fields, relations, views (table/kanban), layouts, dashboards | `packages/twenty-server/src/engine/metadata-modules/` (AGPLv3) |
| Auth & Security | Email/password auth, Google/Microsoft OAuth, MFA, workspace invitations, API keys | `packages/twenty-server/src/engine/core-modules/auth/` (AGPLv3; SSO SAML/OIDC is Enterprise) |
| Access Control | Basic workspace roles, object-level and field-level permissions | `packages/twenty-server/src/engine/metadata-modules/role/` (AGPLv3; RLS/access groups/related-record paths are Enterprise) |
| Automation | Workflows, triggers, actions, webhooks | `packages/twenty-server/src/modules/workflow/` (AGPLv3) |
| Email & Calendar | Google & Microsoft email/calendar sync (requires OAuth app credentials) | `packages/twenty-server/src/modules/messaging/`, `calendar/` (AGPLv3) |
| AI & Agents | Built-in AI agents; custom AI providers complimentary up to **25 seats** (`MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25`) | Verified in `max-seats-without-organization-key.constant.ts` |
| APIs & Extensibility | GraphQL API, REST API, Webhooks, Application runtime, `twenty-sdk`, `twenty-client-sdk`, `twenty-cli`, `create-twenty-app` | MIT SDKs + AGPLv3 Application Interfaces (Twenty Application Exception) |
| Marketplace Apps | 22 public apps under `packages/twenty-apps/public/` (all MIT) | Verified in `packages/twenty-apps/public/*/package.json` |

## Observed Limits & Configuration Constraints

1. **Multi-workspace mode:** `IS_MULTIWORKSPACE_ENABLED` defaults to `false` (single-workspace self-hosted mode). Note: No hardcoded 5-workspace cap constant was found in `twenty/v2.76.0` server source; however, `dpa.service.ts` and sign-up logic key off `IS_MULTIWORKSPACE_ENABLED`. Multi-tenant commercial hosting must be legally reviewed and architected without bypassing commercial controls.
2. **Custom AI providers seat cap:** Complimentary up to **25 seats** per instance (`MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25`). Above 25 seats triggers Enterprise key requirement.
3. **Runtime verification pending:** The Day 2 environment (Node 26.x, Docker, PostgreSQL 16, Redis 8) is set up, but it ran only startup health checks, lint, type checks and unit tests. Full runtime verification of all free features without `ENTERPRISE_KEY` remains pending. See [BASELINE-TEST-REPORT.md](BASELINE-TEST-REPORT.md).
