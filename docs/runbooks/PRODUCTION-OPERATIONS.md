# Runbook: production operations

> **Status:** Draft, 30 Dec 2026. No production environment exists. Procedures are unverified unless marked otherwise.

## 1. Daily

- [ ] Check uptime monitors and alerts.
- [ ] Check each tenant `/healthz` and worker container state.
- [ ] Check last night's backups exist, are recent, and jobs exited 0.
- [ ] Check disk, memory and database connections.
- [ ] Check failed queue jobs.

## 2. Weekly

- [ ] Review error logs and new warnings.
- [ ] Check TLS certificate expiry.
- [ ] Review pending security updates.
- [ ] Check backup retention removed expired sets as expected.

## 3. Monthly

- [ ] Restore test: restore the latest backup of one tenant into a new database and compare row counts ([BACKUP-RESTORE.md](../BACKUP-RESTORE.md)). Database restore verified locally with synthetic data only.
- [ ] Review access: who can reach servers, Cloudflare, R2 and the control-plane admin.
- [ ] Review dependency vulnerabilities.

## 4. Tenant lifecycle

| Operation | Reference | State |
| --- | --- | --- |
| Provision | `deploy/tenant/` (pending), [TENANCY.md §4.1](../TENANCY.md) | Pending |
| Suspend / reactivate | [TENANCY.md §4.2](../TENANCY.md) | Draft |
| Export / erasure | [TENANCY.md §4.4](../TENANCY.md) | Draft |
| Backup / restore | [BACKUP-RESTORE.md](../BACKUP-RESTORE.md) | DB verified locally |
| Upgrade / rollback | [UPGRADE-AND-ROLLBACK.md](../UPGRADE-AND-ROLLBACK.md) | Draft |

## 5. Secrets

- Per-tenant `APP_SECRET`, `ENCRYPTION_KEY`, database password and R2 credentials are stored in a secret store or root-only files.
- Backup decryption keys are stored separately from the backups, with an offline copy held by the owner.
- Record every secret rotation.

## 6. Change management

- Changes go through PRs and independent review.
- Production changes need owner approval and a backup first.
- Record SHA, digest, time and result.
