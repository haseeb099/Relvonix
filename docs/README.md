# Relvo CRM documentation

> **Status:** Draft index, 30 Dec 2026.

Relvo CRM is a commercial CRM built on Twenty, the open-source CRM. This repository, [haseeb099/Relvonix](https://github.com/haseeb099/Relvonix), is a public native GitHub fork of [twentyhq/twenty](https://github.com/twentyhq/twenty), pinned at `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`). Relvo is built on Twenty and is not affiliated with or endorsed by Twenty.com, PBC.

The upstream root [README.md](../README.md) is kept unchanged and still describes upstream Twenty, including its setup instructions. This index covers the Relvo documentation.

## Start here

| Document | Purpose | State |
| --- | --- | --- |
| [AGENTS.md](../AGENTS.md) | Canonical instructions for coding agents | Draft |
| [CLAUDE.md](../CLAUDE.md) | Upstream Twenty conventions and commands (unchanged) | Upstream |
| [PLAN.md](../PLAN.md) | Current phase, open items and next steps | Draft |
| [CHANGELOG.md](../CHANGELOG.md) | Relvo changes, Unreleased section | Draft |
| [CONTRIBUTING.md](../CONTRIBUTING.md) | Relvo branch, review and PR workflow | Draft |
| [SECURITY.md](../SECURITY.md) | Relvo vulnerability reporting, plus the upstream policy | Draft |
| [NOTICE.md](../NOTICE.md) | Twenty attribution, licence summary, trademark statement | Draft |
| [THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md) | Dependency licence inventory | Draft, includes Day 2 scan |
| [LICENSE](../LICENSE) | Upstream licence text (unchanged) | Upstream |
| [packages/twenty-server/.env.example](../packages/twenty-server/.env.example), [packages/twenty-front/.env.example](../packages/twenty-front/.env.example) | Upstream environment configuration examples; there is no root `.env.example` | Upstream |
| [REBRANDING-PLAN.md](REBRANDING-PLAN.md) | Relvo visual identity, branding inventory and verification | Draft, pending review |

## Upstream and licensing

| Document | Purpose | State |
| --- | --- | --- |
| [UPSTREAM.md](UPSTREAM.md) | Pinned release and SHA, remotes, sync policy and runbook | Draft |
| [UPSTREAM-CHANGELOG.md](UPSTREAM-CHANGELOG.md) | Upstream releases integrated into Relvo | Draft |
| [CUSTOMIZATIONS.md](CUSTOMIZATIONS.md) | Relvo changes to upstream files | Draft |
| [LICENSE-AUDIT.md](LICENSE-AUDIT.md) | Licence structure, Enterprise-marked files, obligations | Draft, legal review open |
| [FREE-FEATURES.md](FREE-FEATURES.md) | Features available without an Enterprise key | Draft, static review only |
| [ENTERPRISE-FEATURES.md](ENTERPRISE-FEATURES.md) | Enterprise feature gap register | Draft |
| [APPLICATION-INVENTORY.md](APPLICATION-INVENTORY.md) | Upstream SDKs and public apps | Draft |
| [THIRD-PARTY-LICENCE-SCAN.md](THIRD-PARTY-LICENCE-SCAN.md) | Full Day 2 inventory of installed dependency licences | Draft |

## Local development and testing

| Document | Purpose | State |
| --- | --- | --- |
| [ENVIRONMENT-SETUP.md](ENVIRONMENT-SETUP.md) | Verified local development setup on Linux | Draft |
| [BASELINE-TEST-REPORT.md](BASELINE-TEST-REPORT.md) | Baseline lint, typecheck, unit test and health check results | Draft |
| [QA-REPORT.md](QA-REPORT.md) | QA report template and current QA status from recorded evidence | Draft |

## Independent SaaS control plane (Phase 2 design — Draft)

| Document | Purpose | State |
| --- | --- | --- |
| [SAAS-ARCHITECTURE.md](SAAS-ARCHITECTURE.md) | Independent control plane architecture, ERD, API boundaries, provisioning flow, tech stack and migration plan | Draft |
| [TENANCY.md](TENANCY.md) | Twenty `v2.76.0` multi-workspace source audit, dedicated per-tenant instance design, UK GDPR & EU residency | Draft (sandbox-verified) |
| [TENANT-PROVISIONING.md](TENANT-PROVISIONING.md) | Per-tenant Docker template (`deploy/tenant/`), verified `/metadata` bootstrap flow, isolation tests, RAM/CPU benchmark & cost estimates | Verified (sandbox) |
| [BILLING.md](BILLING.md) | Independent Stripe billing, verified webhooks, idempotency, state machine and entitlements design | Draft |
| [AUTHORIZATION.md](AUTHORIZATION.md) | Control plane RBAC, zero unrestricted admin access, audited break-glass support grants and security tests | Draft |

## Data protection, legal and accessibility (Draft — requires legal review)

All documents in this section are drafts, not legal advice. Customer-facing legal documents must be reviewed by a qualified UK/EU lawyer before use.

| Document | Purpose | State |
| --- | --- | --- |
| [DATA-PROTECTION.md](DATA-PROTECTION.md) | Roles, lawful bases, retention, data subject rights, breaches, transfers, DPIAs and records of processing | Draft |
| [legal/PRIVACY-NOTICE.md](legal/PRIVACY-NOTICE.md) | Privacy notice for account, billing and website data | Draft |
| [legal/TERMS-OF-SERVICE.md](legal/TERMS-OF-SERVICE.md) | Terms of service outline with key clauses | Draft outline |
| [legal/DATA-PROCESSING-AGREEMENT.md](legal/DATA-PROCESSING-AGREEMENT.md) | Customer data processing agreement under UK GDPR and EU GDPR Article 28 | Draft |
| [legal/SUBPROCESSORS.md](legal/SUBPROCESSORS.md) | Planned subprocessors, locations and transfer mechanisms | Draft; no provider approved |
| [legal/COOKIE-POLICY.md](legal/COOKIE-POLICY.md) | Cookie policy and pre-publication inventory check | Draft; scan not done |
| [legal/ACCEPTABLE-USE.md](legal/ACCEPTABLE-USE.md) | Acceptable use policy | Draft |
| [legal/OUTREACH-AND-WHATSAPP.md](legal/OUTREACH-AND-WHATSAPP.md) | PECR and EU ePrivacy notes for outreach and WhatsApp apps | Draft |
| [legal/VAT-NOTES.md](legal/VAT-NOTES.md) | UK and EU B2B SaaS VAT notes | Draft; accountant review required |
| [ACCESSIBILITY.md](ACCESSIBILITY.md) | WCAG 2.2 AA target, unknowns and test plan | Draft; no tests recorded |

## Planning and decisions

| Document | Purpose | State |
| --- | --- | --- |
| [DEVELOPMENT-ROADMAP.md](DEVELOPMENT-ROADMAP.md) | Links to the Notion roadmap and tracker | Draft |
| [DEVELOPMENT-PROGRESS.md](DEVELOPMENT-PROGRESS.md) | Progress and evidence log | Draft |
| [DECISIONS.md](DECISIONS.md) | Decision index | Draft |
| [adr/0001-fork-and-pin-twenty-v2.76.0.md](adr/0001-fork-and-pin-twenty-v2.76.0.md) | ADR: native GitHub fork pinned at `twenty/v2.76.0` | Accepted by the user |
| [adr/0002-independent-saas-control-plane-separation.md](adr/0002-independent-saas-control-plane-separation.md) | ADR: independent proprietary SaaS control plane separation | Proposed (Draft) |
| [adr/0003-dedicated-per-tenant-crm-instances.md](adr/0003-dedicated-per-tenant-crm-instances.md) | ADR: dedicated per-tenant CRM instances over shared multi-workspace | Proposed (Draft) |
| [adr/0004-stripe-billing-control-plane-provider.md](adr/0004-stripe-billing-control-plane-provider.md) | ADR: Stripe as billing provider in the independent control plane | Proposed (Draft) |
| [KNOWN-ISSUES.md](KNOWN-ISSUES.md) | Open issues and later decisions | Draft |

## Deployment and operations (Phase 4 groundwork)

| Document | Purpose | State |
| --- | --- | --- |
| [BACKUP-RESTORE.md](BACKUP-RESTORE.md) | Encrypted tenant database backup and restore scripts, local rehearsal evidence, object-storage procedure | DB restore verified locally with synthetic data; R2 not verified |
| [DEPLOYMENT.md](DEPLOYMENT.md) | Components, environments, tenant deployment outline, Cloudflare TLS/DNS plan | Draft, nothing deployed |
| [INFRASTRUCTURE.md](INFRASTRUCTURE.md) | Proposed layout, pilot sizing, hardening checklist | Draft, benchmark pending |
| [MONITORING.md](MONITORING.md) | Health endpoints, checks, alert proposals, Better Stack proposal | Draft |
| [UPGRADE-AND-ROLLBACK.md](UPGRADE-AND-ROLLBACK.md) | Upgrade, application rollback and restore rollback | Draft, not rehearsed |
| [RELEASE-CHECKLIST.md](RELEASE-CHECKLIST.md) | Release checklist template for the pilot gate | Draft template |
| [COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md) | First-customer gate items with status and evidence | Draft, overall NO-GO |
| [runbooks/INCIDENT-RESPONSE.md](runbooks/INCIDENT-RESPONSE.md) | Incident severity, steps, breach handling | Draft, not exercised |
| [runbooks/PRODUCTION-OPERATIONS.md](runbooks/PRODUCTION-OPERATIONS.md) | Daily, weekly and monthly operations | Draft |
| [../scripts/ops/](../scripts/ops/) | `backup-tenant-db.sh`, `restore-tenant-db.sh` | Verified locally with synthetic data |
| [CI-CD.md](CI-CD.md) | Relvo CI workflow design, inherited upstream workflows, proposed status checks | Draft, Actions disabled, workflow never run on GitHub |
| [RELEASE-NOTES.md](RELEASE-NOTES.md) | Customer-facing release notes, Unreleased only | Draft, no release made |
| [CUSTOMER-ONBOARDING.md](CUSTOMER-ONBOARDING.md) | Pilot customer onboarding runbook: signup, provisioning, data import, support | Draft, not exercised |
| [../scripts/ci/check-doc-links.py](../scripts/ci/check-doc-links.py) | Relative link check for Relvo documentation, used by Relvo CI | Checked locally |

## Not yet in this repository

These documents are planned by the repository documentation standard and are not written yet: `ARCHITECTURE.md`, `CODEBASE-MAP.md`, `DATABASE.md`, `API.md`, `CONFIGURATION.md` and `TESTING.md`.
