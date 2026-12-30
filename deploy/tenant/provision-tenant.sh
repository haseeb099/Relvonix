#!/usr/bin/env bash
# Relvo CRM — Idempotent Per-Tenant Instance Provisioning Script
# Usage:
#   ./provision-tenant.sh <tenant-slug> [--port <port>] [--redis-db <0-15>] [--server-url <url>]
#
# Environment overrides:
#   RELVO_TENANTS_DIR        Runtime directory for generated tenant .env files (default: /tmp/relvo-tenants)
#   RELVO_PG_CONTAINER       Shared cell PostgreSQL container name (default: relvo-cell-pg)
#   RELVO_REDIS_CONTAINER    Shared cell Redis container name (default: relvo-cell-redis)
#   RELVO_PG_ADMIN_USER      PostgreSQL admin user (default: relvo_admin)
#   RELVO_PG_ADMIN_PASSWORD  PostgreSQL admin password (auto-generated in shared dir if unset)
#   DOCKER_CMD               Docker binary (default: docker, or "sudo docker" if needed)
#   TWENTY_IMAGE_TAG         Pinned Twenty image tag (default: v2.76.0)

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TENANTS_DIR="${RELVO_TENANTS_DIR:-/tmp/relvo-tenants}"
PG_CONTAINER="${RELVO_PG_CONTAINER:-relvo-cell-pg}"
REDIS_CONTAINER="${RELVO_REDIS_CONTAINER:-relvo-cell-redis}"
PG_ADMIN_USER="${RELVO_PG_ADMIN_USER:-relvo_admin}"
CELL_NETWORK="${RELVO_CELL_NETWORK:-relvo-cell-data}"
IMAGE_TAG="${TWENTY_IMAGE_TAG:-v2.76.0}"

# Shared strict tenant-slug validation (3-32 char lowercase DNS label, not reserved).
# shellcheck source=deploy/tenant/lib-tenant-slug.sh
source "$SCRIPT_DIR/lib-tenant-slug.sh"

# Generated secret files must never be group/world readable, even briefly.
umask 077

# Detect docker command
if [[ -n "${DOCKER_CMD:-}" ]]; then
  read -r -a DOCKER <<< "$DOCKER_CMD"
elif docker info >/dev/null 2>&1; then
  DOCKER=(docker)
elif sudo -n docker info >/dev/null 2>&1; then
  DOCKER=(sudo docker)
else
  echo "ERROR: Cannot connect to Docker daemon (tried 'docker' and 'sudo docker')." >&2
  exit 1
fi

usage() {
  echo "Usage: $0 <tenant-slug> [--port <port>] [--redis-db <0-15>] [--server-url <url>]" >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
TENANT_SLUG="$1"
shift

TENANT_PORT=""
REDIS_DB=""
REDIS_DB_REQUESTED=""
SERVER_URL=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --port) TENANT_PORT="$2"; shift 2 ;;
    --redis-db) REDIS_DB="$2"; REDIS_DB_REQUESTED="$2"; shift 2 ;;
    --server-url) SERVER_URL="$2"; shift 2 ;;
    -h|--help) usage ;;
    *) echo "ERROR: Unknown argument: $1" >&2; usage ;;
  esac
done

# 1. Validate tenant slug (DNS label, 3-32 chars, not reserved)
relvo_validate_slug "$TENANT_SLUG" || exit 1

PG_IDENT="${TENANT_SLUG//-/_}"
DB_NAME="relvo_t_${PG_IDENT}"
DB_ROLE="role_t_${PG_IDENT}"

mkdir -p "$TENANTS_DIR"
chmod 700 "$TENANTS_DIR"

# 2. Ensure shared regional cell PostgreSQL & Redis infrastructure is up
SHARED_ENV="$TENANTS_DIR/.shared-infra.env"
if [[ ! -f "$SHARED_ENV" ]]; then
  PG_ADMIN_PASS="${RELVO_PG_ADMIN_PASSWORD:-$(openssl rand -hex 24)}"
  cat > "$SHARED_ENV" <<EOF
RELVO_PG_CONTAINER=$PG_CONTAINER
RELVO_REDIS_CONTAINER=$REDIS_CONTAINER
RELVO_PG_ADMIN_USER=$PG_ADMIN_USER
RELVO_PG_ADMIN_PASSWORD=$PG_ADMIN_PASS
RELVO_CELL_NETWORK=$CELL_NETWORK
RELVO_PG_HOST_PORT=${RELVO_PG_HOST_PORT:-25432}
RELVO_REDIS_HOST_PORT=${RELVO_REDIS_HOST_PORT:-26379}
EOF
  chmod 600 "$SHARED_ENV"
fi
# shellcheck disable=SC1090
source "$SHARED_ENV"

if ! "${DOCKER[@]}" ps --format '{{.Names}}' | grep -qx "$PG_CONTAINER" || \
   ! "${DOCKER[@]}" ps --format '{{.Names}}' | grep -qx "$REDIS_CONTAINER"; then
  echo "[provision] Starting shared regional cell data tier ($PG_CONTAINER, $REDIS_CONTAINER)..."
  "${DOCKER[@]}" compose -f "$SCRIPT_DIR/docker-compose.shared-infra.yml" --env-file "$SHARED_ENV" up -d --wait
fi

# 3. Idempotently allocate/load per-tenant .env
TENANT_DIR="$TENANTS_DIR/$TENANT_SLUG"
TENANT_ENV="$TENANT_DIR/.env"

# Find another tenant in this tenants dir that already uses Redis DB index $1.
# Prints that tenant's slug and returns 0 if found; returns 1 otherwise.
redis_db_owner() {
  local want="$1" f other other_db
  for f in "$TENANTS_DIR"/*/.env; do
    [[ -f "$f" ]] || continue
    other="$(basename "$(dirname "$f")")"
    [[ "$other" == "$TENANT_SLUG" ]] && continue
    other_db="$(sed -n 's/^REDIS_DB=//p' "$f" | tail -n 1)"
    if [[ "$other_db" == "$want" ]]; then
      echo "$other"
      return 0
    fi
  done
  return 1
}

redis_db_in_use() {
  local want="$1" f other_db
  for f in "$TENANTS_DIR"/*/.env; do
    [[ -f "$f" ]] || continue
    other_db="$(sed -n 's/^REDIS_DB=//p' "$f" | tail -n 1)"
    [[ "$other_db" == "$want" ]] && return 0
  done
  return 1
}

if [[ -f "$TENANT_ENV" ]]; then
  echo "[provision] Existing tenant env found at $TENANT_ENV (idempotent reuse)."
  chmod 600 "$TENANT_ENV"
  # shellcheck disable=SC1090
  source "$TENANT_ENV"
  if ! [[ "${REDIS_DB:-}" =~ ^([0-9]|1[0-5])$ ]]; then
    echo "ERROR: Existing tenant env $TENANT_ENV has an invalid REDIS_DB '${REDIS_DB:-}'." >&2
    exit 1
  fi
  if [[ -n "$REDIS_DB_REQUESTED" && "$REDIS_DB_REQUESTED" != "$REDIS_DB" ]]; then
    echo "ERROR: Tenant '$TENANT_SLUG' already uses Redis DB $REDIS_DB; refusing to change it to $REDIS_DB_REQUESTED on re-provision." >&2
    exit 1
  fi
  if owner="$(redis_db_owner "$REDIS_DB")"; then
    echo "ERROR: Redis DB $REDIS_DB of tenant '$TENANT_SLUG' is also used by tenant '$owner'. Resolve the collision manually before re-provisioning." >&2
    exit 1
  fi
else
  if [[ -n "$REDIS_DB" ]] && ! [[ "$REDIS_DB" =~ ^([0-9]|1[0-5])$ ]]; then
    echo "ERROR: --redis-db must be an integer between 0 and 15." >&2
    exit 1
  fi
  if [[ -z "$REDIS_DB" ]]; then
    # Preferred index derived from the slug; if taken, pick the next free index (1-15).
    PREFERRED="$(python3 -c 'import hashlib,sys; h=int(hashlib.sha256(sys.argv[1].encode()).hexdigest(),16); print(1 + (h % 15))' "$TENANT_SLUG")"
    REDIS_DB=""
    for i in $(seq 0 14); do
      cand=$(( (PREFERRED - 1 + i) % 15 + 1 ))
      if ! redis_db_in_use "$cand"; then
        REDIS_DB="$cand"
        break
      fi
    done
    if [[ -z "$REDIS_DB" ]]; then
      echo "ERROR: No free Redis DB index (1-15) left in $TENANTS_DIR; refusing to provision '$TENANT_SLUG'." >&2
      exit 1
    fi
  elif owner="$(redis_db_owner "$REDIS_DB")"; then
    echo "ERROR: Redis DB $REDIS_DB is already used by tenant '$owner'; refusing to provision '$TENANT_SLUG' on the same index. Choose another --redis-db." >&2
    exit 1
  fi

  if [[ -z "$TENANT_PORT" ]]; then
    # Pick a deterministic-ish free port in 18100-18999
    TENANT_PORT="$(python3 -c 'import hashlib,sys; h=int(hashlib.sha256(sys.argv[1].encode()).hexdigest(),16); print(18100 + (h % 800))' "$TENANT_SLUG")"
  fi
  SERVER_URL="${SERVER_URL:-http://127.0.0.1:${TENANT_PORT}}"
  APP_SECRET="$(openssl rand -hex 32)"
  PG_DATABASE_PASSWORD="$(openssl rand -hex 24)"

  # Only now create the tenant directory, so a refusal above leaves nothing behind.
  mkdir -p "$TENANT_DIR"
  chmod 700 "$TENANT_DIR"

  cat > "$TENANT_ENV" <<EOF
TWENTY_IMAGE_TAG=$IMAGE_TAG
TENANT_SLUG=$TENANT_SLUG
TENANT_PORT=$TENANT_PORT
SERVER_URL=$SERVER_URL
RELVO_CELL_NETWORK=$CELL_NETWORK
IS_MULTIWORKSPACE_ENABLED=false
IS_BILLING_ENABLED=false
IS_WORKSPACE_CREATION_LIMITED_TO_SERVER_ADMINS=true
IS_SIGN_UP_DISABLED=false
APP_SECRET=$APP_SECRET
PG_DATABASE_NAME=$DB_NAME
PG_DATABASE_USER=$DB_ROLE
PG_DATABASE_PASSWORD=$PG_DATABASE_PASSWORD
PG_DATABASE_URL=postgres://${DB_ROLE}:${PG_DATABASE_PASSWORD}@${PG_CONTAINER}:5432/${DB_NAME}
REDIS_DB=$REDIS_DB
REDIS_URL=redis://${REDIS_CONTAINER}:6379/${REDIS_DB}
REDIS_CACHE_PREFIX=relvo_t_${PG_IDENT}:
STORAGE_TYPE=${STORAGE_TYPE:-local}
STORAGE_S3_REGION=${STORAGE_S3_REGION:-}
STORAGE_S3_NAME=${STORAGE_S3_NAME:-}
STORAGE_S3_ENDPOINT=${STORAGE_S3_ENDPOINT:-}
STORAGE_S3_ACCESS_KEY_ID=${STORAGE_S3_ACCESS_KEY_ID:-}
STORAGE_S3_SECRET_ACCESS_KEY=${STORAGE_S3_SECRET_ACCESS_KEY:-}
WORKSPACE_INACTIVE_DAYS_BEFORE_NOTIFICATION=365
WORKSPACE_INACTIVE_DAYS_BEFORE_SOFT_DELETION=400
WORKSPACE_INACTIVE_DAYS_BEFORE_DELETION=430
EMAIL_DRIVER=${EMAIL_DRIVER:-logger}
EMAIL_FROM_ADDRESS=${EMAIL_FROM_ADDRESS:-noreply@relvonix.com}
EMAIL_FROM_NAME=${EMAIL_FROM_NAME:-Relvo}
SERVER_MEM_LIMIT=${SERVER_MEM_LIMIT:-1536m}
SERVER_CPU_LIMIT=${SERVER_CPU_LIMIT:-1.0}
WORKER_MEM_LIMIT=${WORKER_MEM_LIMIT:-1024m}
WORKER_CPU_LIMIT=${WORKER_CPU_LIMIT:-0.5}
EOF
  chmod 600 "$TENANT_ENV"
  echo "[provision] Generated new tenant env at $TENANT_ENV (port=$TENANT_PORT, redis_db=$REDIS_DB)."
  # shellcheck disable=SC1090
  source "$TENANT_ENV"
fi

# 4. Idempotently create restricted PostgreSQL role and isolated database
echo "[provision] Ensuring isolated PostgreSQL role '$DB_ROLE' and database '$DB_NAME'..."
"${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -U "$RELVO_PG_ADMIN_USER" -d postgres <<SQL
DO \$\$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = '$DB_ROLE') THEN
    EXECUTE format('CREATE ROLE %I LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT PASSWORD %L', '$DB_ROLE', '$PG_DATABASE_PASSWORD');
  ELSE
    EXECUTE format('ALTER ROLE %I WITH PASSWORD %L', '$DB_ROLE', '$PG_DATABASE_PASSWORD');
  END IF;
END
\$\$;

REVOKE ALL ON DATABASE postgres FROM PUBLIC;
REVOKE ALL ON DATABASE template1 FROM PUBLIC;
SQL

DB_EXISTS=$("${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -tAc "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME'" -U "$RELVO_PG_ADMIN_USER" -d postgres)
if [[ "$DB_EXISTS" != "1" ]]; then
  "${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -U "$RELVO_PG_ADMIN_USER" -d postgres -c "CREATE DATABASE \"$DB_NAME\" OWNER \"$DB_ROLE\";"
fi

# Lock down DB privileges so ONLY this tenant's role (and admin) can connect
"${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -U "$RELVO_PG_ADMIN_USER" -d postgres <<SQL
REVOKE ALL ON DATABASE "$DB_NAME" FROM PUBLIC;
GRANT ALL PRIVILEGES ON DATABASE "$DB_NAME" TO "$DB_ROLE";
SQL

# 5. Start per-tenant Twenty server + worker containers
PROJECT_NAME="relvo-t-${TENANT_SLUG}"
echo "[provision] Starting tenant stack '$PROJECT_NAME' (image twentycrm/twenty:$TWENTY_IMAGE_TAG)..."
"${DOCKER[@]}" compose -p "$PROJECT_NAME" -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$TENANT_ENV" up -d

# 6. Wait for /healthz HTTP 200
HEALTH_URL="http://127.0.0.1:${TENANT_PORT}/healthz"
echo "[provision] Waiting for $HEALTH_URL..."
MAX_WAIT=180
ELAPSED=0
while [[ $ELAPSED -lt $MAX_WAIT ]]; do
  if curl -sf "$HEALTH_URL" >/dev/null 2>&1; then
    echo "[provision] Tenant '$TENANT_SLUG' is healthy at $HEALTH_URL (after ${ELAPSED}s)."
    echo "[provision] Next step: $SCRIPT_DIR/bootstrap-tenant.sh $TENANT_SLUG --email <admin-email> --password-stdin --name '<Org Name>'"
    exit 0
  fi
  sleep 3
  ELAPSED=$((ELAPSED + 3))
done

echo "ERROR: Tenant '$TENANT_SLUG' did not become healthy within ${MAX_WAIT}s." >&2
"${DOCKER[@]}" compose -p "$PROJECT_NAME" -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$TENANT_ENV" logs --tail=60 server >&2 || true
exit 1
