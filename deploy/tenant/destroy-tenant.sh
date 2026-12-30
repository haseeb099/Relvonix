#!/usr/bin/env bash
# Relvo CRM — Guarded Per-Tenant Instance Teardown Script
# Usage:
#   ./destroy-tenant.sh <tenant-slug> --confirm-destroy=<tenant-slug>
#
# Guard: refuses to run unless --confirm-destroy=<exact-tenant-slug> is supplied.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TENANTS_DIR="${RELVO_TENANTS_DIR:-/tmp/relvo-tenants}"
PG_CONTAINER="${RELVO_PG_CONTAINER:-relvo-cell-pg}"
REDIS_CONTAINER="${RELVO_REDIS_CONTAINER:-relvo-cell-redis}"

# Shared strict tenant-slug validation (3-32 char lowercase DNS label, not reserved).
# shellcheck source=deploy/tenant/lib-tenant-slug.sh
source "$SCRIPT_DIR/lib-tenant-slug.sh"

if [[ -n "${DOCKER_CMD:-}" ]]; then
  read -r -a DOCKER <<< "$DOCKER_CMD"
elif docker info >/dev/null 2>&1; then
  DOCKER=(docker)
elif sudo -n docker info >/dev/null 2>&1; then
  DOCKER=(sudo docker)
else
  echo "ERROR: Cannot connect to Docker daemon." >&2
  exit 1
fi

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <tenant-slug> --confirm-destroy=<tenant-slug>" >&2
  exit 2
fi

TENANT_SLUG="$1"
CONFIRM_ARG="$2"

# Validate BEFORE the slug is used in file paths, compose project names or SQL.
# Without this, a slug such as "../x" or an SQL fragment could escape the
# tenants directory (rm -rf) or inject SQL into the admin psql session.
relvo_validate_slug "$TENANT_SLUG" || exit 1

if [[ "$CONFIRM_ARG" != "--confirm-destroy=${TENANT_SLUG}" ]]; then
  echo "ABORTED: Safety guard failed. You must pass --confirm-destroy=${TENANT_SLUG} to destroy tenant '$TENANT_SLUG'." >&2
  exit 1
fi

PG_IDENT="${TENANT_SLUG//-/_}"
DB_NAME="relvo_t_${PG_IDENT}"
DB_ROLE="role_t_${PG_IDENT}"
PROJECT_NAME="relvo-t-${TENANT_SLUG}"
TENANT_DIR="$TENANTS_DIR/$TENANT_SLUG"
TENANT_ENV="$TENANT_DIR/.env"
SHARED_ENV="$TENANTS_DIR/.shared-infra.env"

if [[ -f "$SHARED_ENV" ]]; then
  # shellcheck disable=SC1090
  source "$SHARED_ENV"
fi

REDIS_DB=""
if [[ -f "$TENANT_ENV" ]]; then
  # shellcheck disable=SC1090
  source "$TENANT_ENV"
fi

# The env file is sourced, so only trust a strictly numeric Redis DB index.
if [[ -n "${REDIS_DB:-}" ]] && ! [[ "$REDIS_DB" =~ ^([0-9]|1[0-5])$ ]]; then
  echo "ERROR: Tenant env $TENANT_ENV has an invalid REDIS_DB value; refusing to continue." >&2
  exit 1
fi

echo "[destroy] Stopping and removing containers and local volumes for '$PROJECT_NAME'..."
if [[ -f "$TENANT_ENV" ]]; then
  "${DOCKER[@]}" compose -p "$PROJECT_NAME" -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$TENANT_ENV" down -v --remove-orphans || true
else
  "${DOCKER[@]}" compose -p "$PROJECT_NAME" -f "$SCRIPT_DIR/docker-compose.yml" down -v --remove-orphans || true
fi

if "${DOCKER[@]}" ps --format '{{.Names}}' | grep -qx "$PG_CONTAINER"; then
  echo "[destroy] Terminating connections and dropping PostgreSQL database '$DB_NAME' and role '$DB_ROLE'..."
  "${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -U "${RELVO_PG_ADMIN_USER:-relvo_admin}" -d postgres <<SQL
SELECT pg_terminate_backend(pid) FROM pg_stat_activity WHERE datname = '$DB_NAME' AND pid <> pg_backend_pid();
DROP DATABASE IF EXISTS "$DB_NAME";
DROP ROLE IF EXISTS "$DB_ROLE";
SQL
fi

if [[ -n "$REDIS_DB" ]] && "${DOCKER[@]}" ps --format '{{.Names}}' | grep -qx "$REDIS_CONTAINER"; then
  echo "[destroy] Flushing Redis DB $REDIS_DB..."
  "${DOCKER[@]}" exec "$REDIS_CONTAINER" redis-cli -n "$REDIS_DB" FLUSHDB >/dev/null || true
fi

if [[ -d "$TENANT_DIR" ]]; then
  echo "[destroy] Removing runtime env directory $TENANT_DIR..."
  rm -rf "$TENANT_DIR"
fi

echo "[destroy] Tenant '$TENANT_SLUG' destroyed cleanly."
