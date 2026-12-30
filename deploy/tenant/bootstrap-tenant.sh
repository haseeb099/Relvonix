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
#   ./bootstrap-tenant.sh <tenant-slug> --email <email> --password <password> [--name <display-name>] [--keep-server-admin]

set -euo pipefail

TENANTS_DIR="${RELVO_TENANTS_DIR:-/tmp/relvo-tenants}"
PG_CONTAINER="${RELVO_PG_CONTAINER:-relvo-cell-pg}"

if [[ -n "${DOCKER_CMD:-}" ]]; then
  DOCKER=(${DOCKER_CMD})
elif docker info >/dev/null 2>&1; then
  DOCKER=(docker)
elif sudo -n docker info >/dev/null 2>&1; then
  DOCKER=(sudo docker)
else
  echo "ERROR: Cannot connect to Docker daemon." >&2
  exit 1
fi

usage() {
  echo "Usage: $0 <tenant-slug> --email <email> --password <password> [--name <display-name>] [--keep-server-admin]" >&2
  exit 2
}

[[ $# -ge 1 ]] || usage
TENANT_SLUG="$1"
shift

ADMIN_EMAIL=""
ADMIN_PASSWORD=""
DISPLAY_NAME=""
KEEP_SERVER_ADMIN="false"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --email) ADMIN_EMAIL="$2"; shift 2 ;;
    --password) ADMIN_PASSWORD="$2"; shift 2 ;;
    --name) DISPLAY_NAME="$2"; shift 2 ;;
    --keep-server-admin) KEEP_SERVER_ADMIN="true"; shift 1 ;;
    -h|--help) usage ;;
    *) echo "ERROR: Unknown argument: $1" >&2; usage ;;
  esac
done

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

BOOTSTRAP_JSON=$(python3 - "$METADATA_URL" "$SERVER_URL" "$ADMIN_EMAIL" "$ADMIN_PASSWORD" "$DISPLAY_NAME" <<'PY'
import json, sys, urllib.request, urllib.error

meta_url, server_url, email, password, display_name = sys.argv[1:6]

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

USER_ID=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["userId"])' "$BOOTSTRAP_JSON")
ACCESS_TOKEN=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1])["accessToken"])' "$BOOTSTRAP_JSON")

# Step 6: Revoke server-level admin panel & impersonation flags on customer user (default)
SERVER_ADMIN_REVOKED="false"
if [[ "$KEEP_SERVER_ADMIN" != "true" ]]; then
  "${DOCKER[@]}" exec -i "$PG_CONTAINER" psql -v ON_ERROR_STOP=1 -U "${RELVO_PG_ADMIN_USER:-relvo_admin}" -d "$PG_DATABASE_NAME" >/dev/null <<SQL
UPDATE core."user"
SET "canAccessFullAdminPanel" = false,
    "canImpersonate" = false
WHERE id = '$USER_ID';
SQL
  SERVER_ADMIN_REVOKED="true"
fi

# Verify final state via published /metadata GraphQL API
FINAL_JSON=$(python3 - "$METADATA_URL" "$SERVER_URL" "$ACCESS_TOKEN" "$BOOTSTRAP_JSON" "$SERVER_ADMIN_REVOKED" "$TENANT_SLUG" <<'PY'
import json, sys, urllib.request

meta_url, server_url, token, boot_str, revoked, slug = sys.argv[1:7]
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

echo "$FINAL_JSON"
