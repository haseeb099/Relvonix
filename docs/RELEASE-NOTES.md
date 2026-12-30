# Release notes

> **Status:** Draft, 30 Dec 2026. No Relvo release has been made. Move items from Unreleased into a versioned section only when a release is approved and tagged.
>
> Related task: [D25 · Pilot release decision & customer onboarding](https://app.notion.com/p/444dd43e0a9d81798d4ef1164ab17e39). The technical change log is [CHANGELOG.md](../CHANGELOG.md).

## Unreleased

Based on Twenty `twenty/v2.76.0`. Not released.

### Added

- Relvo governance and documentation baseline, including licence audit and upstream pin records.
- Local development setup and baseline test report.
- Design for an independent Relvo SaaS control plane with a dedicated CRM instance per customer.
- Encrypted tenant database backup and restore scripts, rehearsed locally with synthetic data.
- Draft deployment, monitoring, upgrade and rollback, incident and operations runbooks.
- Draft UK/EU compliance documentation, which requires legal review before use.
- Relvo CI workflow and CI/CD, QA, release notes and customer onboarding documents. The workflow is not yet active; GitHub Actions stays disabled until the user approves enabling it.

### Known limitations

- No staging or production environment is deployed.
- The first-customer compliance gate is NO-GO ([COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md)).
- Legal review of the public fork is not recorded as complete.
