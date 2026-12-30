# Backup and restore

> **Status:** Database backup and restore **Verified locally** on 30 Dec 2026 against a disposable PostgreSQL 16 container with synthetic data (evidence below). Object-storage backup, real tenant instances, scheduling, off-host copies and R2 are **Draft / not yet verified**. Nothing in this document means Relvo is ready for production or for a first customer.
>
> Related tasks: [D24 · Restore, compliance and vulnerability checks](https://app.notion.com/p/444dd43e0a9d816f9ddbe7deeada6437). Design: [TENANCY.md §4.3](TENANCY.md).

## 1. Scope

Each Relvo tenant runs its own dedicated Twenty v2.76.0 instance with its own PostgreSQL database relvo_t_<id> and its own R2 bucket ([TENANCY.md](TENANCY.md)). A tenant backup therefore has two parts:

| Part | Contents | Procedure | State |
| --- | --- | --- | --- |
| Database | Tenant PostgreSQL database | scripts/ops/backup-tenant-db.sh, scripts/ops/restore-tenant-db.sh | Verified locally with synthetic data |
| Files | Tenant R2 bucket (attachments, images, imported files) | §6, rclone or aws s3 sync | Draft, not verified against live R2 |
| Secrets | Per-tenant APP_SECRET, ENCRYPTION_KEY, DB and R2 credentials | Secrets manager or offline escrow (see [runbooks/PRODUCTION-OPERATIONS.md](runbooks/PRODUCTION-OPERATIONS.md)) | Draft |

Encrypted CRM secrets stored in the database (for example connected-account tokens) are encrypted with the instance ENCRYPTION_KEY. **A database restore is only usable if the matching ENCRYPTION_KEY (and APP_SECRET) are recoverable.** Losing the key makes those columns unreadable even after a perfect restore.

Proposed pilot targets from TENANCY.md, **not yet agreed**: RPO 24 h, RTO 4 h, 30-day rolling retention.

## 2. Scripts

Both scripts read connection settings from the standard libpq variables (PGHOST, PGPORT, PGUSER, PGPASSWORD, PGSERVICE, ~/.pgpass). Passwords are never accepted on the command line. Files are written with mode 600.

Requirements: pg_dump, pg_restore, psql, createdb of the **same major version as the server (16)**, gpg (2.x), sha256sum. On the development machine several PostgreSQL client versions are installed and the default pg_wrapper picked 19.0, so run with PATH=/usr/lib/postgresql/16/bin:$PATH.

### 2.1 scripts/ops/backup-tenant-db.sh

1. pg_dump --format=custom --compress=6 --no-owner --no-privileges.
2. Records the row count of every user table (schemas other than pg_catalog, information_schema and toast schemas).
3. Encrypts with GnuPG, either to a public key (--recipient) or symmetrically with AES256 (--passphrase-file).
4. Writes a timestamped set: <tenant>-<UTC YYYYMMDDTHHMMSSZ>.dump.gpg, <...>.dump.gpg.sha256 (SHA-256 of the encrypted file) and <...>.manifest (source database, versions, encryption mode, row counts; no row data).
5. Optional retention: --retention-days N deletes this tenant's sets whose file modification time is more than N days old, never going below --keep-min newest sets (default 3). Only files named exactly <tenant>-<UTC timestamp>.dump.gpg for that tenant are considered, and the backup just written is never deleted. --dry-run-retention only lists what would be deleted.

The plaintext dump exists only in a mktemp -d directory (mode 700) that is removed on exit.

Two backups of the same tenant within the same second collide; the script refuses to overwrite and exits with an error.

### 2.2 scripts/ops/restore-tenant-db.sh

1. Verifies the SHA-256 checksum (sha256sum --check --strict) and refuses to continue on mismatch or if the checksum or manifest file is missing. The checksum file must contain exactly one entry naming the selected backup. This checksum detects accidental corruption; it is not a signature, so keep backups and their metadata writable only by trusted operators.
2. Decrypts with --passphrase-file or --use-secret-key, and checks that the result is a valid custom-format archive.
3. Refuses to continue if --target-db already exists. It **never drops or overwrites a database**.
4. Creates the target database, revokes the default PUBLIC privileges on it, and runs pg_restore --exit-on-error --no-owner --no-privileges. If the restore fails after creating the database, the new database is left in place for inspection; check it before removing it manually.
5. Compares every table's row count with the manifest, optionally also with a live database (--compare-db), prints a table, and exits non-zero on any mismatch.

Cut-over (renaming databases, recreating the tenant role and grants) is a manual step after verification; see §5.

## 3. Verified local rehearsal (30 Dec 2026)

### 3.1 Setup

- Disposable container relvo-ops-pg16 from image postgres:16, PostgreSQL 16.16, bound to 127.0.0.1:55432 (not 5432 or 6379). Container limits: 512 MB memory, 1 CPU.
- Database relvo_t_demo owned by role role_t_demo, CONNECT revoked from PUBLIC, following the naming in TENANCY.md.
- Synthetic data only, no customer data: schema crm with company, person, opportunity, note, attachment, activity_log, foreign keys, a unique constraint and serial sequences. Seed file: [evidence/ops-backup-restore/seed.sql](evidence/ops-backup-restore/seed.sql).
- Test keys generated locally and **not committed**: a 3072-bit RSA GnuPG key without passphrase in a separate GNUPGHOME, and a random symmetric passphrase file. Both live outside the repository.

### 3.2 Results

| Step | Result | Time |
| --- | --- | --- |
| Backup, public-key encryption | demo-20261230T095807Z.dump.gpg, 85,288 bytes, SHA-256 785c4653e3e73a43ee83d8db993ae2a49fca534565c082a5a22cd62e552563f7 | 0.47 s wall (script reported 0.40 s) |
| Encrypted file read with pg_restore --list | Rejected: "input file does not appear to be a valid archive" (expected) | — |
| Destroy | DROP DATABASE relvo_t_demo; no relvo% database left | — |
| Restore into new DB relvo_t_demo_restored | Checksum OK, decrypted, restored, all 6 row counts match | 0.31 s wall |
| Content check | md5(string_agg(row::text ORDER BY id)) per table identical before destroy and after restore for all 6 tables | — |
| Schema check | 11 constraints (6 primary keys, 4 foreign keys, 1 unique) and all 6 sequences restored with correct last_value | — |

Row counts, source manifest and restored database:

| Table | Manifest | Restored | Result |
| --- | --- | --- | --- |
| crm.activity_log | 20000 | 20000 | OK |
| crm.attachment | 600 | 600 | OK |
| crm.company | 250 | 250 | OK |
| crm.note | 5000 | 5000 | OK |
| crm.opportunity | 800 | 800 | OK |
| crm.person | 2000 | 2000 | OK |

Negative and additional tests:

| Test | Expected | Observed |
| --- | --- | --- |
| One byte of the encrypted file changed | Refuse before creating anything | sha256sum ... FAILED, "CHECKSUM MISMATCH: refusing to restore", exit 1, target DB not created |
| Target database already exists | Refuse, change nothing | "already exists; restore only into a new database", exit 1 |
| Checksum file missing | Refuse | "checksum file missing", exit 1 |
| Decrypt with an empty keyring (no secret key) | Fail | "decryption failed: No secret key", exit 1, target DB not created |
| Symmetric AES256 backup and restore | Round trip, counts match | Backup 2.12 s, restore 0.84 s, all counts OK, live comparison matched |
| Symmetric restore with wrong passphrase | Fail | "decryption failed: Bad session key", exit 1 |
| Retention dry run, 30 days, keep-min 3, with sets dated 1 Nov, 15 Nov, 20 Dec | List the two November sets, delete nothing | "would delete" both November sets; all files still present |
| Retention applied | Delete the two November sets | Both deleted with their .sha256 and .manifest; December sets kept |
| keep-min guard, --retention-days 0 --keep-min 3 | Never delete the newest 3 | Only the 20 Dec set listed; the newest 3 protected |

Raw logs: [01-backup.log](evidence/ops-backup-restore/01-backup.log), [02-destroy-restore.log](evidence/ops-backup-restore/02-destroy-restore.log), [03-negative-and-symmetric.log](evidence/ops-backup-restore/03-negative-and-symmetric.log), [04-retention.log](evidence/ops-backup-restore/04-retention.log), fingerprints in [source-fingerprints.txt](evidence/ops-backup-restore/source-fingerprints.txt) and [restored-fingerprints.txt](evidence/ops-backup-restore/restored-fingerprints.txt).

shellcheck 0.10.0 on both scripts: no findings.

Note on the first wrong-key run in 03-negative-and-symmetric.log: its recorded exit code 0 came from piping the output through grep, not from the script. The rerun appended to the same log shows exit 1.

### 3.3 What this rehearsal does not prove

- It used a small synthetic schema (about 11 MB), not a real Twenty v2.76.0 tenant database with core and workspace schemas, extensions and a realistic size. Timings will not carry over.
- It ran on one machine with local files. No upload to R2, no off-host copy, no scheduling.
- Roles, grants and ownership are not restored (--no-owner --no-privileges). The tenant role and grants must be recreated.
- Redis is not backed up. It holds queues and cache; queued jobs in flight at backup time are lost and must be acceptable or re-driven.
- Point-in-time recovery (WAL archiving) is not set up, so the achievable RPO is the backup interval.
- Backup encryption keys were test keys on the same machine. Production key custody is not designed in detail yet.

## 4. Backup procedure (Draft for operations)

1. Confirm the tenant id and database name from the control plane inventory (pending).
2. Run, with the PostgreSQL 16 client tools first on PATH:

   ```bash
   PGHOST=<db-host> PGPORT=5432 PGUSER=<backup-role> \
   scripts/ops/backup-tenant-db.sh --tenant <id> --db relvo_t_<id> \
     --out-dir /var/backups/relvo/<id> --recipient <backup-public-key> \
     --retention-days 30 --keep-min 3
   ```

   Use a dedicated backup role with read access only. pg_dump uses a single transaction snapshot and creates a consistent dump while the app writes. The manifest's row counts are collected separately, after the dump, so concurrent writes can make a later restore report a mismatch. For a backup whose manifest counts match exactly (for example before an upgrade), stop the tenant server and worker before taking the backup.
3. Check the exit code and that the .dump.gpg, .sha256 and .manifest exist.
4. Copy the set to the backup bucket, separate from the tenant's runtime bucket (§6). Not yet verified.
5. Record the run (tenant, file, size, checksum, duration) in the operations log.

Schedule: daily, proposed. Not yet automated.

## 5. Restore procedure (Draft for operations)

1. Open an incident or change record. Identify the tenant, the backup set and the reason.
2. Fetch the set (.dump.gpg, .sha256, .manifest) and confirm the decryption key is available.
3. Restore into a **new** database:

   ```bash
   scripts/ops/restore-tenant-db.sh --backup <set>.dump.gpg \
     --target-db relvo_t_<id>_restore_<YYYYMMDD> --use-secret-key
   ```

4. Require exit 0 and all rows "OK". Also compare content where possible (row fingerprints as in §3.2) and check the application: start a tenant server against the restored database with the original APP_SECRET and ENCRYPTION_KEY, then check /healthz and sample records.
5. Stop the tenant server and worker, rename the damaged database aside (do not drop it), rename the restored database to relvo_t_<id>, transfer ownership of the database and its objects to role_t_<id> as required, recreate grants for role_t_<id>, confirm other tenant roles cannot connect, and start the tenant again. Record timings for RTO.
6. If files were lost too, restore the tenant bucket from the matching file backup (§6).
7. If an erasure request was honoured after the backup was taken, reapply it ([TENANCY.md §4.4](TENANCY.md)).

## 6. Object storage (tenant files) — Draft, not verified against live R2

Design: one R2 bucket per tenant for runtime files, and a separate backup bucket that the tenant runtime credentials cannot reach ([TENANCY.md §3.1](TENANCY.md)).

Proposed daily copy with rclone (configure remotes through environment variables or a root-only config; never commit credentials):

```bash
# Copy new or changed objects to the backup prefix. Do not use --delete on the backup side,
# so that deletions or ransomware in the source do not propagate.
rclone copy r2-tenant-<id>:<tenant-bucket> r2-backup:relvo-backups/<region>/<id>/files/current \
  --backup-dir r2-backup:relvo-backups/<region>/<id>/files/changed/$(date -u +%Y%m%dT%H%M%SZ) \
  --checksum --transfers 4

# Upload the encrypted database set
rclone copy /var/backups/relvo/<id> r2-backup:relvo-backups/<region>/<id>/db --include "<id>-*"
```

Equivalent with the AWS CLI against the R2 S3 endpoint:

```bash
aws s3 sync s3://<tenant-bucket> s3://relvo-backups/<region>/<id>/files/current \
  --endpoint-url https://<account-id>.eu.r2.cloudflarestorage.com
```

Restore files by copying the backup prefix back into a **new** bucket, checking object counts and sizes, then switching the tenant's STORAGE_S3_NAME and credentials.

Server-side encryption at rest is provided by R2; client-side encryption of file backups is still to be decided. Whether bucket versioning or object lock is available for the backup bucket has not been checked.

Open: R2 credentials, jurisdiction (EU jurisdiction proposed for UK tenants, subject to legal review), egress costs, and a restore test against live R2.

## 7. Open items before the Day 25 gate

- Repeat the rehearsal against a real Twenty v2.76.0 tenant database created by deploy/tenant/ (**pending**, built on a separate branch).
- Verify object-storage backup and restore against live R2.
- Schedule backups, copy them off-host, and alert on failure.
- Agree RPO/RTO and retention, including GDPR erasure interaction.
- Define production key custody and rotation for backup encryption keys.
- Periodic automated restore test into an ephemeral database.
