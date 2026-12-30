#!/usr/bin/env bash
# Relvo CRM — Non-Interactive Tenant Workspace Bootstrap Script
# Uses Twenty v2.76.0's published Core/Metadata GraphQL API (/metadata) to create
# and activate the first workspace and admin user on a fresh single-workspace instance:
#   1. signUp(email, password) -> workspace-agnostic JWT
#   2. signUpInNewWorkspace(input: { displayName }) -> loginToken + workspace.id
#   3. getAuthTokensFromLoginToken(loginToken, origin) -> workspace-scoped JWT
#   4. activateWorkspace(data: {}) -> provisions workspace schema & transitions to ACTIVE
#   5. (Default) Revokes auto-granted server-admin flags (canAccessFullAdminPanel,
#      canImpersonate) on customer users while keeping their Workspace Admin role.
#
# Usage:
#   ./bootstrap-tenant.sh <tenant-slug> --email <email> [--password-stdin] [--name <display-name>] [--keep-server-admin]
#
# The admin password is read from stdin (--password-stdin) or from the
# RELVO_BOOTSTRAP_PASSWORD environment variable, never from argv, so it does not
# show up in the process list.

set -euo pipefail

TENANTS_DIR="${RELVO_TENANTS_DIR:-/tmp/relvo-tenants}"
PG_CONTAINER="${RELVO_PG_CONTAINER:-relvo-cell-pg}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

usage() {
  echo "Usage: $0 <tenant-slug> --email <email> [--password-stdin] [--name <display-name>] [--keep-server-admin]" >&2
  echo "Password: pass --password-stdin (read from stdin) or set RELVO_BOOTSTRAP_PASSWORD." >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
TENANT_SLUG="$1"
shift

ADMIN_EMAIL=""
ADMIN_PASSWORD=""
DISPLAY_NAME=""
KEEP_SERVER_ADMIN="false"
PASSWORD_STDIN="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --email) ADMIN_EMAIL="$2"; shift 2 ;;
    --password)
      echo "ERROR: --password puts the password in the process list (argv). Use --password-stdin or set RELVO_BOOTSTRAP_PASSWORD instead." >&2
      exit 2 ;;
    --password-stdin) PASSWORD_STDIN="true"; shift 1 ;;
    --name) DISPLAY_NAME="$2"; shift 2 ;;
    --keep-server-admin) KEEP_SERVER_ADMIN="true"; shift 1 ;;
    -h|--help) usage ;;
    *) echo "ERROR: Unknown argument: $1" >&2; usage ;;
  esac
done

relvo_validate_slug "$TENANT_SLUG" || exit 1

if [[ "$PASSWORD_STDIN" == "true" ]]; then
  IFS= read -r ADMIN_PASSWORD || true
elif [[ -n "${RELVO_BOOTSTRAP_PASSWORD:-}" ]]; then
  ADMIN_PASSWORD="$RELVO_BOOTSTRAP_PASSWORD"
fi
[[ -n "$ADMIN_EMAIL" && -n "$ADMIN_PASSWORD" ]] || usage
DISPLAY_NAME="${DISPLAY_NAME:-$TENANT_SLUG}"

TENANT_ENV="$TENANTS_DIR/$TENANT_SLUG/.env"
SHARED_ENV="$TENANTS_DIR/.shared-infra.env"
if [[ ! -f "$TENANT_ENV" ]]; then
  echo "ERROR: Tenant env not found at $TENANT_ENV. Run provision-tenant.sh first." >&2
  exit 1
fi
# shellcheck disable=SC1090
source "$TENANT_ENV"
if [[ -f "$SHARED_ENV" ]]; then
  # shellcheck disable=SC1090
  source "$SHARED_ENV"
fi

METADATA_URL="http://127.0.0.1:${TENANT_PORT}/metadata"

BOOTSTRAP_JSON=$(RELVO_BS_META_URL="$METADATA_URL" RELVO_BS_SERVER_URL="$SERVER_URL" \
  RELVO_BS_EMAIL="$ADMIN_EMAIL" RELVO_BS_PASSWORD="$ADMIN_PASSWORD" RELVO_BS_NAME="$DISPLAY_NAME" \
  python3 - <<'PY'
import json, os, urllib.request, urllib.error

meta_url = os.environ["RELVO_BS_META_URL"]
server_url = os.environ["RELVO_BS_SERVER_URL"]
email = os.environ["RELVO_BS_EMAIL"]
password = os.environ["RELVO_BS_PASSWORD"]
display_name = os.environ["RELVO_BS_NAME"]

def gql(query, variables=None, token=None):
    payload = json.dumps({"query": query, "variables": variables or {}}).encode("utf-8")
    headers = {
        "Content-Type": "application/json",
        "Origin": server_url,
    }
    if token:
        headers["Authorization"] = f"Bearer {token}"
    req = urllib.request.Request(meta_url, data=payload, headers=headers, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=120) as resp:
            body = json.loads(resp.read().decode("utf-8"))
    except urllib.error.HTTPError as e:
        err_body = e.read().decode("utf-8", errors="replace")
        raise SystemExit(f"HTTP {e.code} calling {meta_url}: {err_body}")
    if body.get("errors"):
        raise SystemExit(f"GraphQL errors: {json.dumps(body['errors'])}")
    return body["data"]

# Step 1: signUp (creates first user and returns workspace-agnostic JWT)
# Idempotent fallback to signIn if user already exists.
try:
    su = gql("""
    mutation SignUp($email: String!, $password: String!) {
      signUp(email: $email, password: $password) {
        tokens { accessOrWorkspaceAgnosticToken { token expiresAt } }
        availableWorkspaces {
          availableWorkspacesForSignIn { id displayName }
        }
      }
    }
    """, {"email": email, "password": password})
    agnostic_token = su["signUp"]["tokens"]["accessOrWorkspaceAgnosticToken"]["token"]
    existing_ws = su["signUp"]["availableWorkspaces"]["availableWorkspacesForSignIn"]
except SystemExit:
    si = gql("""
    mutation SignIn($email: String!, $password: String!) {
      signIn(email: $email, password: $password) {
        tokens { accessOrWorkspaceAgnosticToken { token expiresAt } }
        availableWorkspaces {
          availableWorkspacesForSignIn { id displayName }
        }
      }
    }
    """, {"email": email, "password": password})
    agnostic_token = si["signIn"]["tokens"]["accessOrWorkspaceAgnosticToken"]["token"]
    existing_ws = si["signIn"]["availableWorkspaces"]["availableWorkspacesForSignIn"]

# Step 2: signUpInNewWorkspace (creates the first workspace with displayName)
if not existing_ws:
    ws_create = gql("""
    mutation SignUpInNewWorkspace($input: SignUpInNewWorkspaceInput) {
      signUpInNewWorkspace(input: $input) {
        loginToken { token expiresAt }
        workspace { id }
      }
    }
    """, {"input": {"displayName": display_name}}, token=agnostic_token)
    login_token = ws_create["signUpInNewWorkspace"]["loginToken"]["token"]
    workspace_id = ws_create["signUpInNewWorkspace"]["workspace"]["id"]
else:
    workspace_id = existing_ws[0]["id"]
    lt_res = gql("""
    mutation GetLoginToken($email: String!, $password: String!, $origin: String!) {
      getLoginTokenFromCredentials(email: $email, password: $password, origin: $origin) {
        loginToken { token expiresAt }
      }
    }
    """, {"email": email, "password": password, "origin": server_url})
    login_token = lt_res["getLoginTokenFromCredentials"]["loginToken"]["token"]

# Step 3: getAuthTokensFromLoginToken (exchange loginToken for workspace-scoped JWT)
auth = gql("""
mutation GetAuthTokensFromLoginToken($loginToken: String!, $origin: String!) {
  getAuthTokensFromLoginToken(loginToken: $loginToken, origin: $origin) {
    tokens {
      accessOrWorkspaceAgnosticToken { token expiresAt }
      refreshToken { token expiresAt }
    }
  }
}
""", {"loginToken": login_token, "origin": server_url})
access_token = auth["getAuthTokensFromLoginToken"]["tokens"]["accessOrWorkspaceAgnosticToken"]["token"]

# Step 4: activateWorkspace (provisions workspace schema & standard CRM objects -> ACTIVE)
activated = gql("""
mutation ActivateWorkspace($data: ActivateWorkspaceInput!) {
  activateWorkspace(data: $data) {
    id
    displayName
    activationStatus
  }
}
""", {"data": {"displayName": display_name}}, token=access_token)

# Step 5: Inspect currentUser before server-admin revocation
me = gql("""
query CurrentUser {
  currentUser {
    id
    email
    canAccessFullAdminPanel
    canImpersonate
    currentWorkspace { id displayName activationStatus }
  }
}
""", token=access_token)

print(json.dumps({
    "workspaceId": workspace_id,
    "displayName": activated["activateWorkspace"]["displayName"],
    "activationStatus": activated["activateWorkspace"]["activationStatus"],
    "userId": me["currentUser"]["id"],
    "email": me["currentUser"]["email"],
    "initialCanAccessFullAdminPanel": me["currentUser"]["canAccessFullAdminPanel"],
    "initialCanImpersonate": me["currentUser"]["canImpersonate"],
    "accessToken": access_token,
}))
PY
)

USER_ID=$(RELVO_BS_JSON="$BOOTSTRAP_JSON" python3 -c 'import json,os; print(json.loads(os.environ["RELVO_BS_JSON"])["userId"])')
ACCESS_TOKEN=$(RELVO_BS_JSON="$BOOTSTRAP_JSON" python3 -c 'import json,os; print(json.loads(os.environ["RELVO_BS_JSON"])["accessToken"])')

# The user id is interpolated into SQL below; accept only a canonical UUID.
if ! [[ "$USER_ID" =~ ^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$ ]]; then
  echo "ERROR: Bootstrap returned a user id that is not a UUID; refusing to continue." >&2
  exit 1
fi

# Step 6: Revoke server-level admin panel & impersonation flags on customer user (default)
SERVER_ADMIN_REVOKED="false"
if [[ "$KEEP_SERVER_ADMIN" != "true" ]]; then
  UPDATED=$("${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -tA -U "${RELVO_PG_ADMIN_USER:-relvo_admin}" -d "$PG_DATABASE_NAME" <<SQL
WITH upd AS (
  UPDATE core."user"
  SET "canAccessFullAdminPanel" = false,
      "canImpersonate" = false
  WHERE id = '$USER_ID'
  RETURNING 1
)
SELECT count(*) FROM upd;
SQL
)
  if [[ "$UPDATED" != "1" ]]; then
    echo "ERROR: Server-admin revocation updated '$UPDATED' rows for user $USER_ID (expected 1); failing closed." >&2
    exit 1
  fi
  SERVER_ADMIN_REVOKED="true"
fi

# Verify final state via published /metadata GraphQL API
FINAL_JSON=$(RELVO_BS_META_URL="$METADATA_URL" RELVO_BS_SERVER_URL="$SERVER_URL" RELVO_BS_TOKEN="$ACCESS_TOKEN" \
  RELVO_BS_JSON="$BOOTSTRAP_JSON" RELVO_BS_REVOKED="$SERVER_ADMIN_REVOKED" RELVO_BS_SLUG="$TENANT_SLUG" \
  python3 - <<'PY'
import json, os, urllib.request

meta_url = os.environ["RELVO_BS_META_URL"]
server_url = os.environ["RELVO_BS_SERVER_URL"]
token = os.environ["RELVO_BS_TOKEN"]
boot_str = os.environ["RELVO_BS_JSON"]
revoked = os.environ["RELVO_BS_REVOKED"]
slug = os.environ["RELVO_BS_SLUG"]
boot = json.loads(boot_str)
payload = json.dumps({"query": "query { currentUser { id email canAccessFullAdminPanel canImpersonate currentWorkspace { id displayName activationStatus } } }"}).encode("utf-8")
req = urllib.request.Request(meta_url, data=payload, headers={"Content-Type": "application/json", "Origin": server_url, "Authorization": f"Bearer {token}"}, method="POST")
with urllib.request.urlopen(req, timeout=30) as resp:
    me = json.loads(resp.read().decode("utf-8"))["data"]["currentUser"]

out = {
    "tenantSlug": slug,
    "workspaceId": me["currentWorkspace"]["id"],
    "displayName": me["currentWorkspace"]["displayName"],
    "activationStatus": me["currentWorkspace"]["activationStatus"],
    "userId": me["id"],
    "email": me["email"],
    "initialCanAccessFullAdminPanel": boot["initialCanAccessFullAdminPanel"],
    "initialCanImpersonate": boot["initialCanImpersonate"],
    "finalCanAccessFullAdminPanel": me["canAccessFullAdminPanel"],
    "finalCanImpersonate": me["canImpersonate"],
    "serverAdminRevoked": revoked == "true",
}
print(json.dumps(out, indent=2))
PY
)


# Fail closed: unless the operator explicitly asked to keep server admin, both
# server-level flags must be false in the database AND as seen through the API.
if [[ "$KEEP_SERVER_ADMIN" != "true" ]]; then
  DB_FLAGS=$("${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -tA -U "${RELVO_PG_ADMIN_USER:-relvo_admin}" -d "$PG_DATABASE_NAME" \
    -c "SELECT \"canAccessFullAdminPanel\"::text || ',' || \"canImpersonate\"::text FROM core.\"user\" WHERE id = '$USER_ID'")
  API_FLAGS=$(RELVO_BS_FINAL="$FINAL_JSON" python3 -c 'import json,os; d=json.loads(os.environ["RELVO_BS_FINAL"]); print(str(d["finalCanAccessFullAdminPanel"]).lower() + "," + str(d["finalCanImpersonate"]).lower())')
  if [[ "$DB_FLAGS" != "false,false" || "$API_FLAGS" != "false,false" ]]; then
    echo "ERROR: Server-admin flags are not revoked (db='$DB_FLAGS', api='$API_FLAGS'); failing closed." >&2
    exit 1
  fi
fi

echo "$FINAL_JSON"
