# Compliance checklist — first-customer (Day 25) gate

> **Status:** Draft assessment, 30 Dec 2026. Drawn from the pilot days 21–25 release gates in the Notion specification [Security, QA & release acceptance](https://app.notion.com/p/444dd43e0a9d81df9903d2f4fa942737) and the Phase 4 tasks D21, D24 and D25. **Current overall position: NO-GO.** Most gate items are not met. This checklist does not claim deployment readiness.
>
> Related tasks: [D24](https://app.notion.com/p/444dd43e0a9d816f9ddbe7deeada6437), [D25](https://app.notion.com/p/444dd43e0a9d81798d4ef1164ab17e39).
>
> Legal and accessibility documents are drafts requiring review. They do not establish compliance or certification.

Marks: **Met** = evidence exists for the deployed or release state; **Partially met** = some evidence, gaps listed; **Not met** = no evidence yet.

| # | Gate item | Status | Evidence / gap |
| --- | --- | --- | --- |
| 1 | HTTPS | Not met | No deployment. Plan only: [DEPLOYMENT.md §4](DEPLOYMENT.md) |
| 2 | DNS | Not met | No DNS changes made. Plan only: [DEPLOYMENT.md §4](DEPLOYMENT.md) |
| 3 | Network hardening | Not met | Checklist drafted, not applied: [INFRASTRUCTURE.md §3](INFRASTRUCTURE.md) |
| 4 | MFA | Not met | Control-plane admin MFA designed in [AUTHORIZATION.md](AUTHORIZATION.md); not implemented or tested for production |
| 5 | Secret handling | Partially met | Rules in [AGENTS.md](../AGENTS.md); no secrets committed in this PR; test backup keys kept outside the repo. No production secret store exists |
| 6 | Least privilege | Partially met | Per-tenant DB roles and bucket-scoped R2 tokens designed in [TENANCY.md](TENANCY.md); not deployed or tested |
| 7 | Dependency / security scan | Partially met | Dependency licence scan done ([THIRD-PARTY-LICENCE-SCAN.md](THIRD-PARTY-LICENCE-SCAN.md)). No vulnerability scan recorded |
| 8 | No unauthorised Enterprise code | Partially met | Enterprise inventory in [LICENSE-AUDIT.md](LICENSE-AUDIT.md) and [ENTERPRISE-FEATURES.md](ENTERPRISE-FEATURES.md). Legal sign-off on publishing the fork with Enterprise files is not recorded. Contract outline for open-source terms: [TERMS-OF-SERVICE.md §8](legal/TERMS-OF-SERVICE.md). |
| 9 | Authentication, sessions, password reset, roles, API tokens, permission tests | Not met | Planned for D22 |
| 10 | Negative cross-tenant tests (reads, writes, downloads, search, webhooks, jobs), no P0/P1 open | Not met | Test matrix defined in [TENANCY.md §6](TENANCY.md); not run |
| 11 | Browser QA (onboarding, CRM records, pipeline, workflows, import/export, email, dashboard, apps, checkout, cancellation) | Not met | Planned for D23 |
| 12 | Stripe test mode: success, failure, retry, idempotency, entitlements, suspension, price change, receipts, support | Not met | Design in [BILLING.md](BILLING.md); implementation in progress in the private platform repo; no end-to-end evidence. Draft tax questions, awaiting an accountant: [legal/VAT-NOTES.md](legal/VAT-NOTES.md). |
| 13 | Backups encrypted | Partially met | Encrypted `pg_dump` scripts verified locally with synthetic data ([BACKUP-RESTORE.md §3](BACKUP-RESTORE.md)). Not scheduled, not off-host, not on a real tenant database; file backups not verified. Backup retention and erasure interaction: [DATA-PROTECTION.md §3](DATA-PROTECTION.md). |
| 14 | Tested restore | Partially met | Local destroy-and-restore rehearsal passed with matching row counts and content fingerprints ([BACKUP-RESTORE.md §3](BACKUP-RESTORE.md)). Not rehearsed on a real Twenty tenant database or R2 |
| 15 | Migrations and rollback | Not met | Procedure drafted ([UPGRADE-AND-ROLLBACK.md](UPGRADE-AND-ROLLBACK.md)); not rehearsed |
| 16 | Monitoring: uptime, queue, storage, DB, errors | Not met | Proposal only ([MONITORING.md](MONITORING.md)); nothing deployed. Proposed monitoring provider disclosure: [legal/SUBPROCESSORS.md](legal/SUBPROCESSORS.md). |
| 17 | Incident contacts | Partially met | Runbook drafted ([runbooks/INCIDENT-RESPONSE.md](runbooks/INCIDENT-RESPONSE.md)); contacts not assigned. Proposed notification process: [DATA-PROTECTION.md §5](DATA-PROTECTION.md). |
| 18 | RPO/RTO agreed before pilot | Not met | Proposed RPO 24 h, RTO 4 h in [TENANCY.md §4.3](TENANCY.md); not agreed by the owner |
| 19 | GDPR: data inventory, lawful basis, privacy/terms/DPA, subprocessors and transfers, export/deletion, retention, DPIA if needed | Partially met | Drafts only: [DATA-PROTECTION.md](DATA-PROTECTION.md), [privacy notice](legal/PRIVACY-NOTICE.md), [terms outline](legal/TERMS-OF-SERVICE.md), [DPA](legal/DATA-PROCESSING-AGREEMENT.md), [subprocessors](legal/SUBPROCESSORS.md), [cookie policy](legal/COOKIE-POLICY.md). Legal entity unknown; no legal review, signed provider DPAs, DPIA screening or end-to-end export/deletion test recorded. See [TENANCY.md §4.4 and §5](TENANCY.md) |
| 20 | Legal review incl. UK GDPR/PECR and EU outreach rules, licence review | Not met | No legal review recorded. Drafts ready for review: [DATA-PROTECTION.md](DATA-PROTECTION.md), [outreach and WhatsApp notes](legal/OUTREACH-AND-WHATSAPP.md), [acceptable use](legal/ACCEPTABLE-USE.md), [TERMS-OF-SERVICE.md](legal/TERMS-OF-SERVICE.md). Licence review open ([LICENSE-AUDIT.md](LICENSE-AUDIT.md)) |
| 21 | Final GO/NO-GO recorded with owner approval | Not met | D25 not started |
| 22 | Documentation gate: deployment, operations and recovery docs at release SHA | Partially met | This PR adds draft deployment, infrastructure, monitoring, backup/restore, upgrade/rollback, release, incident and operations docs. [CI-CD.md](CI-CD.md), [QA-REPORT.md](QA-REPORT.md), [RELEASE-NOTES.md](RELEASE-NOTES.md) and [CUSTOMER-ONBOARDING.md](CUSTOMER-ONBOARDING.md) are written as drafts. Draft data-protection and accessibility documents are indexed in [README.md](README.md). |
| 23 | VAT treatment confirmed before live billing (additional item) | Not met | Preliminary notes only: [legal/VAT-NOTES.md](legal/VAT-NOTES.md). Accountant review required |
| 24 | Accessibility assessment against WCAG 2.2 AA (additional item) | Not met | Target and test plan: [ACCESSIBILITY.md](ACCESSIBILITY.md). No accessibility tests recorded |

## Summary

- Met: 0
- Partially met: 9 (items 5, 6, 7, 8, 13, 14, 17, 19, 22)
- Not met: 15 (13 of the original items 1–22, plus additional items 23 and 24)

Next evidence needed: real tenant database backup/restore with `deploy/tenant/` (pending), staging deployment, monitoring, security scans, isolation tests, and legal review.
