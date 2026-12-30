# Relvo CRM — Per-Tenant Provisioning, Bootstrap & Resource Benchmark

> **Status:** Verified in local sandbox (30 Dec 2026) against pinned image `twentycrm/twenty:v2.76.0` (upstream commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`, Relvo `develop` base `a2d794e76b3f75730e166c891ead9e6157d77913`). Cost figures below are estimates based on published VPS pricing checked on 30 Dec 2026.

## 1. Deployment Template Overview

The dedicated per-tenant deployment template lives under [`deploy/tenant/`](../deploy/tenant/) and implements [ADR 0003](adr/0003-dedicated-per-tenant-crm-instances.md) and [docs/TENANCY.md](TENANCY.md):

| File | Purpose |
| --- | --- |
| `deploy/tenant/docker-compose.shared-infra.yml` | Regional cell shared PostgreSQL 16 + Redis 8 stack for Pilot/Starter packing mode. |
| `deploy/tenant/docker-compose.yml` | Per-tenant `twenty-server` + `twenty-worker` containers pinned to `twentycrm/twenty:v2.76.0`, bound to `127.0.0.1:<port>` with `/healthz` healthcheck and cgroup memory/CPU limits. |
| `deploy/tenant/.env.template` | Documented per-tenant environment baseline (no real secrets). |
| `deploy/tenant/provision-tenant.sh` | Idempotent tenant provisioning: validates DNS slug, generates unique secrets, creates restricted PG role `role_t_<id>` and database `relvo_t_<id>`, revokes `PUBLIC` privileges, starts containers, and waits for `/healthz` HTTP 200. |
| `deploy/tenant/bootstrap-tenant.sh` | Non-interactive first workspace & admin creation via Twenty's published `/metadata` GraphQL API, plus revocation of auto-granted server-admin flags on customer users. |
| `deploy/tenant/destroy-tenant.sh` | Guarded teardown requiring `--confirm-destroy=<slug>`; removes containers, volumes, PG DB/role, Redis DB, and runtime `.env`. |

### Mandatory Free Single-Workspace Baseline
Every provisioned tenant runs unmodified Twenty `v2.76.0` with:
- `IS_MULTIWORKSPACE_ENABLED=false`
- `IS_BILLING_ENABLED=false`
- `ENTERPRISE_KEY` **unset** (omitted from container environment)
- `IS_WORKSPACE_CREATION_LIMITED_TO_SERVER_ADMINS=true`
- Unique 256-bit `APP_SECRET` per tenant
- Dedicated PostgreSQL database `relvo_t_<id>` and restricted role `role_t_<id>` (`NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT`) with `PUBLIC` `CONNECT` revoked on all databases
- Dedicated Redis DB index (`REDIS_URL=redis://...:6379/<db>`) and `REDIS_CACHE_PREFIX=relvo_t_<id>:`
- **Shared Redis DB indexes are not a tenant-isolation boundary.** All tenants on a shared Redis use the same Redis server without per-tenant Redis ACLs, and any client that can reach that Redis can `SELECT` another tenant's DB index. The DB index and `REDIS_CACHE_PREFIX` only separate keys for well-behaved clients; they do not stop a compromised tenant container from reading or flushing another tenant's Redis data. `provision-tenant.sh` refuses an explicit `--redis-db` already used by another tenant in the same tenants directory (and picks the next free index when none is given), which prevents accidental collisions and cross-tenant `FLUSHDB` on destroy, but is not an access control. Treat shared Redis as trusted cell infrastructure; use a dedicated Redis instance (or Redis ACL users) where stronger isolation is required.
- Dedicated storage configuration (`STORAGE_TYPE=local` in local sandbox; `STORAGE_TYPE=S_3` with a dedicated per-tenant R2 bucket in production)

---

## 2. Verified Non-Interactive Bootstrap Flow (Open Question A)

### Finding
**Yes — a fresh single-workspace Twenty `v2.76.0` instance can be bootstrapped 100% non-interactively via Twenty's published GraphQL API, with two important discoveries verified against the live image:**

1. **Endpoint is `POST /metadata`, not `POST /graphql`:**
   - Core authentication and workspace lifecycle mutations (`signUp`, `signUpInNewWorkspace`, `getAuthTokensFromLoginToken`, `activateWorkspace`, `currentUser`) are served at `/metadata`. Calling `/graphql` unauthenticated returns `UNAUTHENTICATED`, because `/graphql` is the workspace-scoped CRM object API.
2. **Two-step workspace creation is required when `workspaceCount === 0`:**
   - Calling `signUpInWorkspace` directly on an empty instance fails with `BAD_USER_INPUT: "Workspace name is required"` (`sign-in-up.service.ts:742-750`), because `SignUpInput` does not accept `displayName`.
   - The working published sequence implemented in `deploy/tenant/bootstrap-tenant.sh` is:
     1. `POST /metadata` — `signUp(email, password)` → creates the first user and returns a workspace-agnostic JWT (`tokens.accessOrWorkspaceAgnosticToken.token`).
     2. `POST /metadata` — `signUpInNewWorkspace(input: { displayName })` (with `Authorization: Bearer <agnostic-jwt>`) → creates the first workspace in `PENDING_CREATION` and returns `loginToken` + `workspace.id`.
     3. `POST /metadata` — `getAuthTokensFromLoginToken(loginToken, origin)` → exchanges `loginToken` (passing `origin: SERVER_URL` as a required GraphQL argument) for a workspace-scoped JWT.
     4. `POST /metadata` — `activateWorkspace(data: { displayName })` (with `Authorization: Bearer <workspace-jwt>`) → creates the tenant workspace PostgreSQL schema, seeds standard CRM objects, and transitions `activationStatus` to `ACTIVE`.

### `CaptchaGuard` Handling
- Source verification (`packages/twenty-server/src/engine/core-modules/captcha/captcha.service.ts:10-18`): when `CAPTCHA_DRIVER` is unset, `CaptchaService.validate()` returns `{ success: true }`.
- **Operational rule:** Keep `CAPTCHA_DRIVER` unset during provisioning while `twenty-server` is bound strictly to loopback/private networking (`127.0.0.1:<port>`) and unreachable from the public internet. Do not patch `CaptchaGuard`. Once workspace 1 is `ACTIVE` with `IS_MULTIWORKSPACE_ENABLED=false`, public workspace creation is automatically rejected by Twenty (`FORBIDDEN / SIGNUP_DISABLED`).

### Handling Auto-Granted Server Admin Privileges
- **Verified behaviour:** On a fresh instance with zero server admins, Twenty automatically sets **both** `canAccessFullAdminPanel = true` and `canImpersonate = true` on the first user (`sign-in-up.service.ts:760,783-791`).
- **Live confirmation:** Both `tenant-alpha` and `tenant-beta` returned `initialCanAccessFullAdminPanel: true` and `initialCanImpersonate: true` immediately after `activateWorkspace`.
- **Mitigation implemented in `bootstrap-tenant.sh`:**
  - By default (when bootstrapping a customer Org Owner), `bootstrap-tenant.sh` immediately revokes both server-level flags in `core."user"` (`canAccessFullAdminPanel = false, canImpersonate = false`) before the instance is exposed on the reverse proxy, while leaving the user's Workspace Admin role intact (verified by creating and querying CRM `Company` records via `/graphql`).
  - Alternatively, operators may pass `--keep-server-admin` if bootstrapping a dedicated internal Relvo system account first and inviting the customer Org Owner separately (note that keeping a second user consumes 1 seat against the 25-seat custom AI provider threshold).

---

## 3. Live Verification & Isolation Test Results (30 Dec 2026)

Two test tenants (`tenant-alpha` on `127.0.0.1:18101` / Redis DB `1`, and `tenant-beta` on `127.0.0.1:18102` / Redis DB `2`) were provisioned, bootstrapped, tested, benchmarked, and torn down:

| Check | Result | Evidence |
| --- | --- | --- |
| **Provisioning idempotency** | **PASS** | Running `provision-tenant.sh tenant-alpha` twice reused the existing `.env`, DB, role, and healthy containers cleanly. |
| **Non-interactive bootstrap (Alpha & Beta)** | **PASS** | `tenant-alpha` (`55034477-6109-4e7a-9f82-e13fdc16cb7f`) and `tenant-beta` (`87d05937-c32a-41ff-9994-ea5d1d8f5129`) both reached `activationStatus: "ACTIVE"`. |
| **Bootstrap idempotency** | **PASS** | Re-running `bootstrap-tenant.sh tenant-alpha` returned the existing `ACTIVE` workspace cleanly without errors. |
| **Server-admin revocation** | **PASS** | `initialCanAccessFullAdminPanel: true, initialCanImpersonate: true` → `finalCanAccessFullAdminPanel: false, finalCanImpersonate: false` on both tenants; customer JWT still created and queried `Company` records on `/graphql`. |
| **Cross-tenant PostgreSQL isolation** | **PASS** | Connecting as `role_t_tenant_alpha` to `relvo_t_tenant_beta` failed with `FATAL: permission denied for database "relvo_t_tenant_beta" (User does not have CONNECT privilege.)` (exit code 2). Same denial on `postgres` DB. |
| **Cross-tenant API / JWT isolation** | **PASS** | `tenant-alpha`'s JWT returned `Alpha Secret Client Ltd` on `tenant-alpha` `/graphql` (HTTP 200), and was rejected on `tenant-beta` `/metadata` and `/graphql` with `UNAUTHENTICATED: "Token invalid."`. |
| **Single-workspace lock** | **PASS** | A second `signUp` call on `tenant-alpha` (`IS_MULTIWORKSPACE_ENABLED=false`) was rejected with `FORBIDDEN / SIGNUP_DISABLED ("New workspace setup is disabled")`. |
| **Destroy safety guard & cleanup** | **PASS** | `destroy-tenant.sh tenant-alpha --confirm-destroy=wrong-slug` aborted with exit code 1; valid `--confirm-destroy=<slug>` cleanly removed containers, volumes, DBs, roles, Redis DBs, and runtime envs. |

---

## 4. Per-Tenant Resource Benchmark (Open Question B)

Measured via `docker stats --no-stream` on Linux (8 vCPU, 15 GiB RAM host, Docker 26.1.5) running two active `twentycrm/twenty:v2.76.0` tenants sharing one `postgres:16` and one `redis:8` container.

### 4.1 Idle Footprint (10 samples, 2s interval, post-bootstrap)

| Container | CPU Avg | CPU Peak | RAM Avg | RAM Peak |
| --- | ---: | ---: | ---: | ---: |
| `relvo-t-tenant-alpha-server-1` | 0.80% | 3.42% | 676.6 MiB | 685.6 MiB |
| `relvo-t-tenant-alpha-worker-1` | 50.07% | 52.92% | 564.1 MiB | 703.7 MiB |
| `relvo-t-tenant-beta-server-1` | 1.23% | 3.36% | 661.2 MiB | 682.4 MiB |
| `relvo-t-tenant-beta-worker-1` | 50.68% | 53.00% | 486.3 MiB | 681.0 MiB |
| `relvo-cell-pg` (shared across 2 tenants) | 0.96% | 4.58% | 209.6 MiB | 246.2 MiB |
| `relvo-cell-redis` (shared across 2 tenants) | 0.68% | 2.11% | 27.7 MiB | 29.0 MiB |

### 4.2 Light Synthetic Load (100 sequential authenticated `/graphql` `companies` reads on `tenant-alpha`)
- **Throughput:** 100 / 100 succeeded in **1.13 s** (**88.7 req/s**).
- **Snapshot during load:** `tenant-alpha-server-1` **681.8 MiB RAM**, `relvo-cell-pg` **172.2 MiB RAM / 3.57% CPU**, `relvo-cell-redis` **26.8 MiB RAM / 0.15% CPU**.

### 4.3 Per-Tenant Totals & Operational Findings

| Component | Idle Avg RAM | Observed Peak RAM | Recommended Production Budget |
| --- | ---: | ---: | ---: |
| `twenty-server` | ~669 MiB | ~686 MiB | 900–1,024 MiB (cgroup cap `1536m`) |
| `twenty-worker` | ~525 MiB | ~704 MiB | 700–768 MiB (cgroup cap `1024m`) |
| Shared PG 16 share (÷2; lower at higher density) | ~105 MiB | ~123 MiB | ~100–150 MiB |
| Shared Redis 8 share (÷2) | ~14 MiB | ~15 MiB | ~20–30 MiB |
| **Total per active tenant** | **~1,313 MiB (~1.28 GiB)** | **~1,528 MiB (~1.49 GiB)** | **~1.75–2.0 GiB RAM** |

> **Important worker CPU finding (logged as [KI-010](KNOWN-ISSUES.md)):** Both `twenty-worker` containers stayed near **50% CPU** (hitting their `0.5` vCPU cgroup ceiling) throughout the 20-second post-bootstrap idle window. Before packing >4 tenants per 4-vCPU host, profile `yarn worker:prod` over a longer settled window (15–30 minutes) to determine whether this is post-activation queue/cron catch-up or a continuous polling loop.

---

## 5. Per-Tenant Cost Estimate vs Draft £29/Month Starter Price

> **Estimate disclaimer:** All figures below are **estimates** calculated on 30 Dec 2026 from published VPS pricing (excl. VAT, backups, R2 storage, transactional email, Stripe fees, and engineering/support overhead). Exchange rates used for indicative GBP conversion: `£1 ≈ $1.26 USD ≈ €1.18 EUR`.

### Published VPS Pricing Checked (30 Dec 2026)
- **DigitalOcean Basic Droplets** (UK London `lon1` region available; source: [digitalocean.com/pricing/droplets](https://www.digitalocean.com/pricing/droplets)):
  - `4 GiB RAM / 2 vCPU / 80 GiB SSD`: **$24.00/mo** (~£19.05/mo)
  - `8 GiB RAM / 4 vCPU / 160 GiB SSD`: **$48.00/mo** (~£38.10/mo)
  - `16 GiB RAM / 8 vCPU / 320 GiB SSD`: **$96.00/mo** (~£76.19/mo)
- **Hetzner Cloud** (EU Germany/Finland regions; no UK datacentre; sources: [hetzner.com/cloud](https://www.hetzner.com/cloud/) and [trackvps.com/hetzner-cloud-pricing](https://trackvps.com/hetzner-cloud-pricing)):
  - `CPX32` (shared AMD, 4 vCPU / 8 GB RAM, Germany, incl. IPv4): **€35.99/mo** (~£30.50/mo)
  - `CPX42` (shared AMD, 8 vCPU / 16 GB RAM, Germany, incl. IPv4): **€69.99/mo** (~£59.31/mo)
  - `CAX41` (Arm64, 16 vCPU / 32 GB RAM, incl. IPv4 — *requires Arm64 image verification*): **€41.49/mo** (~£35.16/mo)

### Estimated Per-Tenant Monthly Compute Cost (Packing at ~1.75–2.0 GiB RAM/Tenant + OS/DB Headroom)

| Host Option | Monthly Host Cost | Safe Tenant Density | Est. Compute Cost / Tenant / Mo | % of £29 Starter Price |
| --- | --- | --- | --- | ---: |
| DigitalOcean Basic 4 GiB / 2 vCPU (UK `lon1`, dedicated 1-tenant) | $24 (~£19.05) | 1 tenant | ~£19.05 | 65.7% *(not viable for Starter)* |
| DigitalOcean Basic 8 GiB / 4 vCPU (UK `lon1`, packed) | $48 (~£38.10) | 3–4 tenants | **~£9.52–£12.70** | 32.8%–43.8% |
| DigitalOcean Basic 16 GiB / 8 vCPU (UK `lon1`, packed) | $96 (~£76.19) | 7–8 tenants | **~£9.52–£10.88** | 32.8%–37.5% |
| Hetzner CPX32 8 GB / 4 vCPU (EU DE, packed) | €35.99 (~£30.50) | 3–4 tenants | **~£7.63–£10.17** | 26.3%–35.1% |
| Hetzner CPX42 16 GB / 8 vCPU (EU DE, packed) | €69.99 (~£59.31) | 7–8 tenants | **~£7.41–£8.47** | 25.6%–29.2% |
| Hetzner CAX41 32 GB / 16 vCPU (EU Arm64, packed — *unverified*) | €41.49 (~£35.16) | 14–16 tenants | **~£2.20–£2.51** | 7.6%–8.7% |

### Commercial Assessment Against Draft £29/Month Starter Price
- **Packed UK/EU x86_64 hosting (~£7.40–£12.70/tenant compute + ~£2–£3/tenant for Stripe fees, R2 storage, backups, and Resend email = ~£9.50–£15.70/tenant direct COGS):**
  - **Viable at £29/month** (~46%–67% direct gross margin) **provided** that:
    1. Starter tenants are packed onto 8–16+ GiB hosts rather than given a dedicated VPS each.
    2. `twenty-worker` idle CPU ([KI-010](KNOWN-ISSUES.md)) settles or is tuned so CPU does not bottleneck packing before RAM does.
    3. Idle/suspended tenants are scaled to zero per [TENANCY.md §4.2](TENANCY.md).
- **Dedicated VPS per tenant (~£19+/mo compute alone)** is **not** viable for £29 Starter and should be reserved for Business/Enterprise tiers (£79–£199+/mo).
- **Future margin lever:** Verifying Twenty `v2.76.0` on Arm64 (e.g., Hetzner CAX or AWS Graviton) could cut EU compute COGS below £3/tenant/month.
