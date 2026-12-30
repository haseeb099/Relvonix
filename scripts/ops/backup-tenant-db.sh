#!/usr/bin/env bash
# backup-tenant-db.sh — encrypted logical backup of one Relvo tenant database.
#
# Status: verified locally against a disposable PostgreSQL 16 container with
# synthetic data (see docs/BACKUP-RESTORE.md). Not yet run against a real
# tenant instance or Cloudflare R2.
#
# Produces, in --out-dir:
#   <tenant>-<UTC timestamp>.dump.gpg          pg_dump custom format, gpg-encrypted
#   <tenant>-<UTC timestamp>.dump.gpg.sha256   SHA-256 of the encrypted file
#   <tenant>-<UTC timestamp>.manifest         plaintext metadata (no row data):
#                                             source db, pg version, row counts
#
# Connection settings come from the standard libpq variables (PGHOST, PGPORT,
# PGUSER, PGPASSWORD, PGSERVICE, ~/.pgpass). Passwords are never accepted as
# command-line arguments.
set -euo pipefail
umask 077

usage() {
  cat <<'EOF'
Usage: backup-tenant-db.sh --tenant <id> --db <database> --out-dir <dir>
                           (--recipient <gpg-key-id> | --passphrase-file <file>)
                           [--retention-days <n>] [--keep-min <n>] [--dry-run-retention]

  --tenant              Tenant identifier, used in file names ([A-Za-z0-9_-]).
  --db                  Source database name.
  --out-dir             Directory for backup artefacts (created if missing).
  --recipient           Public gpg key (fingerprint/email) to encrypt to.
  --passphrase-file     File holding a symmetric passphrase (AES256).
  --retention-days      After a successful backup, delete this tenant's backup
                        sets older than <n> days. Default: no deletion.
  --keep-min            Never delete below this many newest sets (default 3).
  --dry-run-retention   List what retention would delete, delete nothing.
  -h, --help            Show this help.
EOF
}

die() { echo "backup-tenant-db: $*" >&2; exit 1; }
log() { echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] $*"; }

TENANT="" DB="" OUT_DIR="" RECIPIENT="" PASS_FILE="" RETENTION_DAYS="" KEEP_MIN=3 DRY=0
while [ $# -gt 0 ]; do
  case "$1" in
    --tenant) TENANT="${2:-}"; shift 2 ;;
    --db) DB="${2:-}"; shift 2 ;;
    --out-dir) OUT_DIR="${2:-}"; shift 2 ;;
    --recipient) RECIPIENT="${2:-}"; shift 2 ;;
    --passphrase-file) PASS_FILE="${2:-}"; shift 2 ;;
    --retention-days) RETENTION_DAYS="${2:-}"; shift 2 ;;
    --keep-min) KEEP_MIN="${2:-}"; shift 2 ;;
    --dry-run-retention) DRY=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage >&2; die "unknown argument: $1" ;;
  esac
done

[ -n "$TENANT" ] || { usage >&2; die "--tenant is required"; }
[ -n "$DB" ] || { usage >&2; die "--db is required"; }
[ -n "$OUT_DIR" ] || { usage >&2; die "--out-dir is required"; }
[[ "$TENANT" =~ ^[A-Za-z0-9_-]+$ ]] || die "--tenant may only contain letters, digits, _ and -"
if [ -n "$RECIPIENT" ] && [ -n "$PASS_FILE" ]; then die "use either --recipient or --passphrase-file, not both"; fi
if [ -z "$RECIPIENT" ] && [ -z "$PASS_FILE" ]; then die "one of --recipient or --passphrase-file is required"; fi
if [ -n "$PASS_FILE" ]; then [ -r "$PASS_FILE" ] || die "passphrase file not readable: $PASS_FILE"; fi
if [ -n "$RETENTION_DAYS" ]; then [[ "$RETENTION_DAYS" =~ ^[0-9]+$ ]] || die "--retention-days must be a non-negative integer"; fi
[[ "$KEEP_MIN" =~ ^[0-9]+$ ]] || die "--keep-min must be a non-negative integer"

for tool in pg_dump psql gpg sha256sum; do
  command -v "$tool" >/dev/null 2>&1 || die "required tool not found: $tool"
done

mkdir -p "$OUT_DIR"
STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
BASE="${TENANT}-${STAMP}"
ENC="${OUT_DIR}/${BASE}.dump.gpg"
SUM="${ENC}.sha256"
MANIFEST="${OUT_DIR}/${BASE}.manifest"
[ ! -e "$ENC" ] || die "backup already exists for this second: $ENC"

WORK="$(mktemp -d)"
cleanup() { rm -rf "$WORK"; }
trap cleanup EXIT

START_EPOCH="$(date +%s.%N)"
log "dumping database '${DB}' for tenant '${TENANT}'"
pg_dump --format=custom --compress=6 --no-owner --no-privileges --file="${WORK}/dump" "$DB"

# Row counts per user table, recorded so a restore can be compared.
COUNTS_SQL="SELECT n.nspname || '.' || c.relname FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace WHERE c.relkind IN ('r','p') AND n.nspname NOT IN ('pg_catalog','information_schema') AND n.nspname NOT LIKE 'pg_toast%' ORDER BY 1"
: > "${WORK}/counts"
psql -X -At -v ON_ERROR_STOP=1 -d "$DB" -c "$COUNTS_SQL" > "${WORK}/tables"
while IFS= read -r tbl; do
  [ -n "$tbl" ] || continue
  schema="${tbl%%.*}"; name="${tbl#*.}"
  n="$(psql -X -At -d "$DB" -c "SELECT count(*) FROM \"${schema}\".\"${name}\"")"
  printf '%s\t%s\n' "$tbl" "$n" >> "${WORK}/counts"
done < "${WORK}/tables"

log "encrypting"
if [ -n "$RECIPIENT" ]; then
  gpg --batch --yes --trust-model always --encrypt --recipient "$RECIPIENT" \
    --output "${WORK}/enc" "${WORK}/dump"
else
  gpg --batch --yes --symmetric --cipher-algo AES256 --s2k-digest-algo SHA512 \
    --pinentry-mode loopback --passphrase-file "$PASS_FILE" \
    --output "${WORK}/enc" "${WORK}/dump"
fi

mv "${WORK}/enc" "$ENC"
( cd "$OUT_DIR" && sha256sum "${BASE}.dump.gpg" > "${BASE}.dump.gpg.sha256" )
{
  echo "format=relvo-tenant-backup-v1"
  echo "tenant=${TENANT}"
  echo "source_db=${DB}"
  echo "created_utc=${STAMP}"
  echo "pg_dump_version=$(pg_dump --version | awk '{print $3}')"
  echo "server_version=$(psql -X -At -d "$DB" -c 'SHOW server_version')"
  echo "encryption=$([ -n "$RECIPIENT" ] && echo "gpg-public-key" || echo "gpg-symmetric-aes256")"
  echo "artefact=${BASE}.dump.gpg"
  echo "[row_counts]"
  cat "${WORK}/counts"
} > "$MANIFEST"
chmod 600 "$ENC" "$SUM" "$MANIFEST"

END_EPOCH="$(date +%s.%N)"
log "backup written: ${ENC} ($(stat -c %s "$ENC") bytes) in $(awk -v a="$START_EPOCH" -v b="$END_EPOCH" 'BEGIN{printf "%.2f", b-a}')s"
log "checksum: $(cat "$SUM")"

if [ -n "$RETENTION_DAYS" ]; then
  log "applying retention: delete sets older than ${RETENTION_DAYS} days, keep at least ${KEEP_MIN} newest"
  # Match only this tenant's generated names. A prefix match alone would also
  # select another tenant (for example tenant "demo" and tenant "demo-other").
  find "$OUT_DIR" -maxdepth 1 -type f -name "${TENANT}-*.dump.gpg" -printf '%f\n' | sort -r > "${WORK}/candidates"
  SETS=()
  while IFS= read -r candidate; do
    suffix="${candidate#"${TENANT}"-}"
    if [[ "$suffix" =~ ^[0-9]{8}T[0-9]{6}Z\.dump\.gpg$ ]]; then
      SETS+=("$candidate")
    fi
  done < "${WORK}/candidates"
  total="${#SETS[@]}"
  idx=0
  for f in "${SETS[@]}"; do
    idx=$((idx + 1))
    if [ "$idx" -le "$KEEP_MIN" ]; then continue; fi
    # Never delete the backup that this run has just written.
    if [ "$f" = "${BASE}.dump.gpg" ]; then continue; fi
    if [ -n "$(find "${OUT_DIR}/${f}" -mtime +"${RETENTION_DAYS}" -print)" ]; then
      stem="${f%.dump.gpg}"
      if [ "$DRY" -eq 1 ]; then
        log "retention (dry run): would delete ${stem}"
      else
        rm -f "${OUT_DIR}/${stem}.dump.gpg" "${OUT_DIR}/${stem}.dump.gpg.sha256" "${OUT_DIR}/${stem}.manifest"
        log "retention: deleted ${stem}"
      fi
    fi
  done
  log "retention: ${total} set(s) present before retention"
fi
