#!/usr/bin/env bash
# restore-tenant-db.sh — verify, decrypt and restore one Relvo tenant backup
# into a NEW database, then compare row counts with the backup manifest.
#
# Status: verified locally against a disposable PostgreSQL 16 container with
# synthetic data (see docs/BACKUP-RESTORE.md). Not yet run against a real
# tenant instance.
#
# The target database must not already exist: this script never overwrites or
# drops a database. Cut over to the restored database separately, after the
# comparison passes.
#
# Connection settings come from the standard libpq variables (PGHOST, PGPORT,
# PGUSER, PGPASSWORD, PGSERVICE, ~/.pgpass).
set -euo pipefail
umask 077

usage() {
  cat <<'EOF'
Usage: restore-tenant-db.sh --backup <file.dump.gpg> --target-db <new-database>
                            (--passphrase-file <file> | --use-secret-key)
                            [--maintenance-db <db>] [--compare-db <db>]

  --backup           Encrypted backup file. A matching <file>.sha256 and
                     <stem>.manifest must sit next to it.
  --target-db        Name of the new database to restore into. Must not exist.
  --passphrase-file  Passphrase file, for symmetric backups.
  --use-secret-key   Decrypt with the secret key in the gpg keyring
                     (GNUPGHOME), for public-key backups.
  --maintenance-db   Database used to issue CREATE DATABASE (default: postgres).
  --compare-db       Also compare the restored row counts with this live
                     database (only meaningful if it has not changed since
                     the backup).
  -h, --help         Show this help.
EOF
}

die() { echo "restore-tenant-db: $*" >&2; exit 1; }
log() { echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] $*"; }

BACKUP="" TARGET="" PASS_FILE="" USE_KEY=0 MAINT="postgres" COMPARE_DB=""
while [ $# -gt 0 ]; do
  case "$1" in
    --backup) BACKUP="${2:-}"; shift 2 ;;
    --target-db) TARGET="${2:-}"; shift 2 ;;
    --passphrase-file) PASS_FILE="${2:-}"; shift 2 ;;
    --use-secret-key) USE_KEY=1; shift ;;
    --maintenance-db) MAINT="${2:-}"; shift 2 ;;
    --compare-db) COMPARE_DB="${2:-}"; shift 2 ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
done

[ -n "$BACKUP" ] || { usage >&2; die "--backup is required"; }
[ -n "$TARGET" ] || { usage >&2; die "--target-db is required"; }
[[ "$TARGET" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]] || die "--target-db must be a simple identifier"
if [ "$USE_KEY" -eq 0 ] && [ -z "$PASS_FILE" ]; then die "one of --passphrase-file or --use-secret-key is required"; fi
if [ -n "$PASS_FILE" ]; then [ -r "$PASS_FILE" ] || die "passphrase file not readable: $PASS_FILE"; fi
[ -f "$BACKUP" ] || die "backup not found: $BACKUP"

for tool in pg_restore psql createdb gpg sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || die "required tool not found: $tool"
done

DIR="$(cd "$(dirname "$BACKUP")" && pwd)"
FILE="$(basename "$BACKUP")"
SUM="${DIR}/${FILE}.sha256"
STEM="${FILE%.dump.gpg}"
MANIFEST="${DIR}/${STEM}.manifest"
[ -f "$SUM" ] || die "checksum file missing: $SUM"
[ -f "$MANIFEST" ] || die "manifest missing: $MANIFEST"

START_EPOCH="$(date +%s.%N)"

[[ "$FILE" == *.dump.gpg ]] || die "--backup must be a .dump.gpg file"
log "verifying checksum of ${FILE}"
# The checksum must describe exactly the selected backup, and nothing else.
recorded="$(cat "$SUM")"
expected="${recorded%% *}"
[[ "$expected" =~ ^[0-9a-f]{64}$ && "$recorded" == "${expected}  ${FILE}" ]] || die "invalid checksum file: expected one SHA-256 entry for ${FILE}"
( cd "$DIR" && printf '%s  %s\n' "$expected" "$FILE" | sha256sum --check --strict ) || die "CHECKSUM MISMATCH: refusing to restore"

WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

log "decrypting"
if [ -n "$PASS_FILE" ]; then
  gpg --batch --yes --quiet --pinentry-mode loopback --passphrase-file "$PASS_FILE" \
    --decrypt --output "${WORK}/dump" "${DIR}/${FILE}" || die "decryption failed"
else
  gpg --batch --yes --quiet --decrypt --output "${WORK}/dump" "${DIR}/${FILE}" || die "decryption failed"
fi
pg_restore --list "${WORK}/dump" >/dev/null || die "decrypted file is not a valid pg_dump custom-format archive"

exists="$(psql -X -At -d "$MAINT" -c "SELECT 1 FROM pg_database WHERE datname = '${TARGET}'")"
[ -z "$exists" ] || die "target database '${TARGET}' already exists; restore only into a new database"

log "creating database '${TARGET}'"
createdb --maintenance-db="$MAINT" "$TARGET"
# PostgreSQL grants CONNECT and TEMPORARY to PUBLIC on new databases by default.
psql -X -q -v ON_ERROR_STOP=1 -d "$MAINT" -c "REVOKE ALL ON DATABASE \"$TARGET\" FROM PUBLIC;" \
  || die "could not revoke PUBLIC access from new database '$TARGET'"

log "restoring"
pg_restore --exit-on-error --no-owner --no-privileges --dbname="$TARGET" "${WORK}/dump"

count_tables() {
  local db="$1" tbl schema name n
  psql -X -At -v ON_ERROR_STOP=1 -d "$db" -c "SELECT n.nspname || '.' || c.relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE c.relkind IN ('r','p') AND n.nspname NOT IN ('pg_catalog','information_schema') AND n.nspname NOT LIKE 'pg_toast%' ORDER BY 1" > "${WORK}/tables"
  while IFS= read -r tbl; do
    [ -n "$tbl" ] || continue
    schema="${tbl%%.*}"; name="${tbl#*.}"
    n="$(psql -X -At -d "$db" -c "SELECT count(*) FROM \"${schema}\".\"${name}\"")"
    printf '%s\t%s\n' "$tbl" "$n"
  done < "${WORK}/tables"
}

awk 'f{print} /^\[row_counts\]$/{f=1}' "$MANIFEST" | sort > "${WORK}/expected"
count_tables "$TARGET" | sort > "${WORK}/restored"

log "row-count comparison (manifest vs restored '${TARGET}')"
printf '%-40s %12s %12s %s\n' "table" "manifest" "restored" "result"
mismatch=0
while IFS=$'\t' read -r tbl exp; do
  got="$(awk -F'\t' -v t="$tbl" '$1==t{print $2}' "${WORK}/restored")"
  if [ "$got" = "$exp" ]; then res="OK"; else res="MISMATCH"; mismatch=1; fi
  printf '%-40s %12s %12s %s\n' "$tbl" "$exp" "${got:-<missing>}" "$res"
done < "${WORK}/expected"
while IFS=$'\t' read -r tbl got; do
  if ! awk -F'\t' -v t="$tbl" '$1==t{f=1} END{exit !f}' "${WORK}/expected"; then
    printf '%-40s %12s %12s %s\n' "$tbl" "<missing>" "$got" "EXTRA"; mismatch=1
  fi
done < "${WORK}/restored"

if [ -n "$COMPARE_DB" ]; then
  count_tables "$COMPARE_DB" | sort > "${WORK}/live"
  if diff -u "${WORK}/live" "${WORK}/restored" > "${WORK}/live.diff"; then
    log "live comparison: restored '${TARGET}' matches current '${COMPARE_DB}'"
  else
    log "live comparison: restored '${TARGET}' differs from current '${COMPARE_DB}'"
    cat "${WORK}/live.diff"
    mismatch=1
  fi
fi

END_EPOCH="$(date +%s.%N)"
if [ "$mismatch" -ne 0 ]; then
  die "ROW COUNT MISMATCH after restore into '${TARGET}' ($(awk -v a="$START_EPOCH" -v b="$END_EPOCH" 'BEGIN{printf "%.2f", b-a}')s)"
fi
log "restore verified: all row counts match ($(awk -v a="$START_EPOCH" -v b="$END_EPOCH" 'BEGIN{printf "%.2f", b-a}')s)"
