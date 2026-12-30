# Upgrade and rollback

> **Status:** Draft procedure, 30 Dec 2026. **Not rehearsed.** No upgrade or rollback has been run against a deployed tenant. Do not treat this as verified.
>
> Related tasks: [D21](https://app.notion.com/p/444dd43e0a9d812f818fedab655d6b09), [D24](https://app.notion.com/p/444dd43e0a9d816f9ddbe7deeada6437).

## 1. Principles

- Deploy immutable images pinned by digest, built from a reviewed git SHA.
- Upgrade one canary tenant first, then the rest in batches.
- Take and verify a backup of every tenant database before upgrading it.
- Database migrations may not be reversible. The safe rollback for a schema change is restoring the pre-upgrade backup, which loses writes made after that backup. Plan a maintenance window or accept that loss explicitly.
- Upstream Twenty updates arrive through `sync/twenty-<version>` branches ([UPSTREAM.md](UPSTREAM.md)) and are reviewed before any deployment.

## 2. Upgrade procedure (Draft)

1. Read the release notes and upstream changelog for migrations and breaking changes ([UPSTREAM-CHANGELOG.md](UPSTREAM-CHANGELOG.md)).
2. Deploy the new digest to staging with a copy of representative data. Run smoke checks: `/healthz`, login, create and read a record, background job runs.
3. For each tenant, in order:
   1. Announce maintenance if downtime is expected.
   2. Back up the tenant database with `scripts/ops/backup-tenant-db.sh` and verify the checksum file exists.
   3. Record the current image digest for rollback.
   4. Stop the tenant worker, then the server.
   5. Start the new server image. The upstream entrypoint runs database setup and `upgrade` automatically unless `DISABLE_DB_MIGRATIONS=true`. Watch the logs for "Upgrade completed with errors".
   6. Start the new worker image.
   7. Check `/healthz`, log in, read and write a record, check worker logs and queues.
4. Monitor error rates for an agreed period before moving to the next batch.

## 3. Rollback procedure (Draft)

### 3.1 Application-only rollback (no incompatible migration)

1. Stop worker and server.
2. Start the previous image digest.
3. Check `/healthz` and smoke checks.

Only safe if the older code works with the migrated schema. Confirm in staging first.

### 3.2 Rollback with database restore

1. Stop worker and server.
2. Restore the pre-upgrade backup into a new database with `scripts/ops/restore-tenant-db.sh` and require all row counts to match ([BACKUP-RESTORE.md §5](BACKUP-RESTORE.md)).
3. Rename the upgraded database aside; rename the restored database to the tenant name; restore ownership and grants, and confirm other tenant roles cannot connect.
4. Start the previous image digest with the original `APP_SECRET` and `ENCRYPTION_KEY`.
5. Check `/healthz`, smoke checks, and tell the tenant owner about writes lost since the backup.
6. Record timings and outcome in the incident or change record.

## 4. Control plane

Control-plane upgrades and rollbacks live in the private `Relvo-Platform` repository and are documented there. Database migrations of the control plane need the same backup-before-migrate rule.

## 5. To verify before the Day 25 gate

- Rehearse upgrade and both rollback paths on staging with a real tenant instance (`deploy/tenant/` pending).
- Measure downtime and restore time for the RTO target.
