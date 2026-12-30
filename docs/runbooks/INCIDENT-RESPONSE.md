# Runbook: incident response

> **Status:** Draft, 30 Dec 2026. Not exercised. Contacts and response times are not yet agreed.

## 1. Severity levels (proposed)

| Severity | Example | Proposed response |
| --- | --- | --- |
| SEV1 | All tenants down, confirmed data loss, confirmed data breach or cross-tenant exposure | Immediately, owner informed |
| SEV2 | One tenant down, backups failing, degraded performance | Same working day |
| SEV3 | Minor bug, no data risk | Next planned work |

## 2. Contacts

| Role | Contact |
| --- | --- |
| Incident lead | Owner (to be confirmed) |
| Technical | To be assigned |
| Privacy / legal | To be assigned |

## 3. Steps

1. **Detect and record.** Note time (UTC), source (alert, customer report), affected tenants. Open an incident record.
2. **Triage.** Assign severity. Check `/healthz`, container state, database, Redis, disk and recent deployments ([MONITORING.md](../MONITORING.md)).
3. **Contain.** Examples: roll back the last deployment ([UPGRADE-AND-ROLLBACK.md](../UPGRADE-AND-ROLLBACK.md)), suspend a tenant at the proxy, rotate exposed credentials.
4. **Recover.** If data is damaged, restore into a new database and verify before cut-over ([BACKUP-RESTORE.md](../BACKUP-RESTORE.md)).
5. **Communicate.** Update the status page if one exists; inform affected customers with factual statements only.
6. **Personal data breach.** If personal data may be affected, assess without delay. Under UK GDPR a notifiable breach must be reported to the ICO within 72 hours of becoming aware; confirm obligations with legal counsel.
7. **Close and review.** Write a short post-incident review: timeline, cause, impact, actions.

## 4. Evidence to keep

- Timeline, commands run and outputs.
- Logs and metrics screenshots.
- Backup files used and restore verification output.
- Decisions and approvals.
