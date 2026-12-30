# Customer onboarding runbook (pilot)

> **Status:** Draft, 30 Dec 2026. No pilot customer has been onboarded. No staging or production environment exists, and the signup, billing and provisioning flows are still being built in the private `haseeb099/Relvo-Platform` repository. Steps below describe the designed process and must be verified before use.
>
> Related task: [D25 · Pilot release decision & customer onboarding](https://app.notion.com/p/444dd43e0a9d81798d4ef1164ab17e39).

## 1. Before onboarding any customer

- [ ] The owner has recorded a GO decision. The current position is **NO-GO**: see [COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md) and [RELEASE-CHECKLIST.md](RELEASE-CHECKLIST.md).
- [ ] Legal review recorded, including the public fork with Enterprise-licensed files ([LICENSE-AUDIT.md](LICENSE-AUDIT.md)).
- [ ] Privacy notice, terms and data processing agreement reviewed by a lawyer and published. The drafts in [legal/PRIVACY-NOTICE.md](legal/PRIVACY-NOTICE.md), [legal/TERMS-OF-SERVICE.md](legal/TERMS-OF-SERVICE.md) and [legal/DATA-PROCESSING-AGREEMENT.md](legal/DATA-PROCESSING-AGREEMENT.md) still need legal review.
- [ ] Support contact route and incident contacts assigned ([runbooks/INCIDENT-RESPONSE.md](runbooks/INCIDENT-RESPONSE.md)).
- [ ] GitHub Actions decision recorded. GitHub Actions stays disabled until the user approves enabling it ([CI-CD.md](CI-CD.md)).
- [ ] Backups scheduled and a restore rehearsed on a real tenant database ([BACKUP-RESTORE.md](BACKUP-RESTORE.md)).

## 2. Design references

| Topic | Document |
| --- | --- |
| Control plane, signup and provisioning flow | [SAAS-ARCHITECTURE.md §7](SAAS-ARCHITECTURE.md) |
| Dedicated instance per customer, provisioning, suspension, export and deletion | [TENANCY.md §3 and §4](TENANCY.md) |
| Plans, subscriptions, trials and entitlements | [BILLING.md](BILLING.md) |
| Customer roles and support access grants | [AUTHORIZATION.md](AUTHORIZATION.md) |
| Deployment layout | [DEPLOYMENT.md](DEPLOYMENT.md) |
| Backups and restore | [BACKUP-RESTORE.md](BACKUP-RESTORE.md) |

## 3. Signup

1. The customer signs up in the Relvo customer portal with organisation name, slug, data region and plan, as designed in [SAAS-ARCHITECTURE.md §7](SAAS-ARCHITECTURE.md). The UK region `uk-lon` is the pilot region.
2. The customer verifies their email address. The organisation owner becomes `org_owner` ([AUTHORIZATION.md §2.1](AUTHORIZATION.md)).
3. The customer accepts the terms, privacy notice and data processing agreement. Record the accepted versions.
4. Subscription starts through Stripe Checkout, in test mode until live billing is approved ([BILLING.md](BILLING.md)).
5. Check the slug is a valid DNS label and not reserved (`app`, `admin`, `api`, `apps`, `docs`, `status`, `www`) ([TENANCY.md §4.1](TENANCY.md)).

## 4. Provisioning

Each customer gets a dedicated Twenty instance with its own database, database role, secrets and file bucket ([TENANCY.md §3](TENANCY.md)).

1. Confirm the provisioning job is created once per organisation (idempotency key).
2. Confirm the tenant database `relvo_t_<id>` and restricted role `role_t_<id>` exist, and secrets are stored outside the repository.
3. Confirm migrations ran and `GET /healthz` returns HTTP 200.
4. Confirm the first workspace was bootstrapped and the instance stayed private during bootstrap.
5. Confirm `<slug>.relvonix.com` serves HTTPS and the welcome email arrived.
6. Record organisation ID, slug, instance version and image digest, and time to ready.
7. If provisioning fails, confirm the compensating rollback ran and no partial resources remain ([TENANCY.md §4.1](TENANCY.md)).

The first user of a new Twenty instance becomes a server admin of that instance. Confirm the design for handling this ([TENANCY.md](TENANCY.md)) before the pilot.

## 5. Data import

1. Agree with the customer what data will be imported and confirm they have a lawful basis to share it.
2. Take a backup of the tenant database before a large import, once backups are scheduled.
3. Use the CRM's built-in CSV import for companies, people and opportunities. Start with a small sample and check field mapping.
4. Check record counts with the customer and fix rejected rows.
5. Invite colleagues through the customer's workspace. Control plane organisation roles are separate from CRM workspace roles ([AUTHORIZATION.md](AUTHORIZATION.md)).

Import has not been tested for Relvo yet; browser QA of import and export is planned ([COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md) item 11).

## 6. Support

- Support staff have no default access to customer CRM data.
- Hands-on access needs a support access grant that the customer approves, linked to a ticket, lasting at most 4 hours, and recorded in the audit log. The customer can revoke it at any time ([AUTHORIZATION.md §3.2](AUTHORIZATION.md)).
- Incidents follow [runbooks/INCIDENT-RESPONSE.md](runbooks/INCIDENT-RESPONSE.md). Personal data breaches follow the UK GDPR notification steps there.
- Customers can request export or deletion of their data, including while suspended ([TENANCY.md §4.4](TENANCY.md)).

## 7. Offboarding

1. Confirm cancellation or erasure request from the organisation owner.
2. Offer export during the retention window (default 30 days in the design).
3. After the window, delete containers, database, file bucket and backups, following the backup-retention rules in [TENANCY.md §4.4](TENANCY.md), and record completion ([SAAS-ARCHITECTURE.md §8.1](SAAS-ARCHITECTURE.md)).

## 8. Onboarding record template

| Field | Value |
| --- | --- |
| Organisation ID and slug | |
| Plan and subscription state | |
| Data region | |
| Accepted legal document versions | |
| Instance version and image digest | |
| Provisioning result and time | |
| Import result | |
| Support contact | |
| Onboarded by and date | |
