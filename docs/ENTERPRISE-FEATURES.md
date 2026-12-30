# Relvo CRM — Enterprise Feature Gap Register & Commercial Component Inventory

> **Status:** Draft (verified statically against `twenty/v2.76.0`, commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`)

## Commercial Component Inventory (1,011 `/* @license Enterprise */` Files)

| Capability | Upstream Subsystems (`@license Enterprise`) | File Count | Runtime Gate | Relvo Replacement / Boundary Strategy |
| --- | --- | ---: | --- | --- |
| SaaS Billing & Usage Metering | `core-modules/billing` (279), `billing-webhook` (26), `usage` (29), `usage-limit` (14) | 348 | Enterprise / Cloud billing flags | Build independently in private `Relvo-Platform` (Stripe control plane); never use upstream billing code in Relvo |
| Row-Level Security (RLS) & Access Groups | `permissions/internal` (264), `row-level-permission-predicate` (29), `flat-row-level-permission-predicate` (8), `permissions/record-share` (10), `twenty-front/settings/roles` (24), `twenty-shared/types/RowLevelPermissionPredicate*` (5) | 340+ | `enterprisePlanService.isValid()` | Independent server-side authorization design in Phase 7 (Days 76–85); core changes remain AGPLv3; fail-closed |
| Validation Rules | `metadata-modules/validation-rule` (45), `flat-validation-rule` (8) | 53 | Enterprise check | Independent SDK + server-side validation; core changes remain AGPLv3 |
| SAML / OIDC SSO | `core-modules/sso` (19), `auth/controllers/sso-auth*` (10), `twenty-front/settings/security` (23) | 52 | `EnterpriseFeaturesEnabledGuard` | Independent IdP integration via permitted auth interfaces (Phase 7); core changes remain AGPLv3 |
| Related-Record Permissions | `metadata-modules/related-record-path` (21), `flat-related-record-path` (9) | 30 | Enterprise check | Independent server-side enforcement across API/jobs (Phase 7); core changes AGPLv3 |
| Enterprise Licensing / Key Validation | `core-modules/enterprise` (21) | 21 | `ENTERPRISE_KEY` JWT check | Never forge, patch, or bypass; leave `ENTERPRISE_KEY` unset |
| Audit / Event Logs & Extended Retention | `core-modules/event-logs` (16) | 16 | `enterprisePlanService.isValid()` | Independent external log store (proprietary) + AGPLv3 core event hooks (Phase 7) |
| Custom AI Providers (>25 seats) | `admin-panel-ai-provider.service.ts`, `custom-ai-provider-access.service.ts` | 3+ | `MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25` | Separate proprietary `Relvo AI Assistant` gateway app via Application Interfaces |
| Private App Distribution / Domains / DNS | `core-modules/application` (10), `emailing-domain` (4), `cloudflare` (2), `dns-manager` (1), `settings/domains` (3) | 20 | Enterprise checks | Independent `Relvo-Apps` marketplace registry using permitted SDK/install interfaces |
| Workspace Migrations & Integration Tests | `workspace-migration` (33), `test/integration` (38) | 71 | Build-time / test-time | Audit during compliant build strategy resolution |

> **Full file list:** The complete list of all 1,011 paths was produced by the Day 1 audit and is held with the Day 1 working files. It is not committed to this repository.
