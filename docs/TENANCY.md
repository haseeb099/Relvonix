# Relvo CRM — Tenancy Model & Data Isolation Architecture

> **Status:** Draft (D06 design, 30 Dec 2026). Source-code findings verified against `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`). Runtime provisioning benchmarks are unverified and marked Draft.

## 1. Source-Code Findings from Twenty `v2.76.0`

Before choosing a tenancy architecture, we audited the actual Twenty `v2.76.0` server source code in `packages/twenty-server/src/`. Five verified technical and licensing constraints govern how Twenty can be operated without an Enterprise key:

### 1.1 `IS_MULTIWORKSPACE_ENABLED` Defaults to `false`
- **Source:** `packages/twenty-server/src/engine/core-modules/twenty-config/config-variables.ts:2454`
  ```ts
  IS_MULTIWORKSPACE_ENABLED = false;
  ```
- When `false`, Twenty operates in **single-workspace mode**: once the first workspace is created (`workspaceCount > 0`), public sign-up for new workspaces is disabled (`sign-in-up.service.ts:494-502`), and workspace URLs use the single configured domain rather than wildcard tenant subdomains (`workspace-domains.service.ts:106,172,338`).
- Additionally, `IS_WORKSPACE_CREATION_LIMITED_TO_SERVER_ADMINS = true` by default (`config-variables.ts:573`), restricting subsequent workspace creation to users with `canAccessFullAdminPanel = true` (`sign-in-up.service.ts:584-607`).

### 1.2 Hard 5-Workspace Cap Without an Enterprise Key
- **Source:**
  - `packages/twenty-server/src/engine/core-modules/auth/constants/max-workspaces-without-organization-key.constant.ts:1`:
    ```ts
    export const MAX_WORKSPACES_WITHOUT_ENTERPRISE_KEY = 5;
    ```
  - `packages/twenty-server/src/engine/core-modules/auth/services/sign-in-up.service.ts:609-627`:
    ```ts
    private async assertWorkspaceCountWithinLimit(workspaceCount: number): Promise<void> {
      if (this.enterprisePlanService.isValid()) {
        return;
      }
      if (workspaceCount < MAX_WORKSPACES_WITHOUT_ENTERPRISE_KEY) {
        return;
      }
      throw new AuthException(
        `Cannot create more than ${MAX_WORKSPACES_WITHOUT_ENTERPRISE_KEY} workspaces without a valid enterprise key`,
        AuthExceptionCode.FORBIDDEN_EXCEPTION,
        { userFriendlyMessage: msg`Workspace limit reached. A valid Organization key is required to create more workspaces.` },
      );
    }
    ```
- **Implication:** A single shared Twenty instance running without an Enterprise key **cannot host more than 5 workspaces**. Bypassing or patching `assertWorkspaceCountWithinLimit` or `EnterprisePlanService` is explicitly prohibited by Relvo's licence rules (`AGENTS.md §4`).

### 1.3 Instance-Wide 25-Seat Cap for Custom AI Providers
- **Source:** `packages/twenty-server/src/engine/core-modules/enterprise/constants/max-seats-without-organization-key.constant.ts:6` (`/* @license Enterprise */`) and `custom-ai-provider-access.service.ts`:
  ```ts
  export const MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25;
  ```
- This threshold counts **distinct users across the entire Twenty instance**, not per workspace. Sharing one instance across multiple SMEs (e.g., 5 workspaces × 6 users = 30 users) immediately crosses the 25-seat threshold and disables complimentary custom AI provider access.

### 1.4 Database Schema & Workspace Lifecycle Internals
- Within a Twenty instance, workspace metadata lives in the shared `core` PostgreSQL schema (`WorkspaceEntity`), while each workspace's CRM objects live in its own PostgreSQL schema (`workspace.databaseSchema`, enforced via a DB check constraint on `WorkspaceEntity`).
- Workspace states are defined in `packages/twenty-shared/src/workspace/types/WorkspaceActivationStatus.ts`:
  `ONGOING_CREATION`, `PENDING_CREATION`, `CREATED`, `ACTIVE`, `INACTIVE`, `SUSPENDED`, `PRE_CREATED`.
- **Workspace Creation & Deletion via Published GraphQL API:**
  - `auth.resolver.ts`: `signUpInWorkspace` (public endpoint protected by `CaptchaGuard`) creates a user and initial workspace when `workspaceCount === 0`, returning a `loginToken` and `workspaceUrls`. `checkWorkspaceSubdomainAvailability` and `getWorkspaceCreationDefaults` are exposed for workspace setup.
  - `workspace.resolver.ts`: `activateWorkspace` transitions a workspace to active; `deleteCurrentWorkspace` suspends and deletes the workspace (guarding against deleting the last server admin).
  - **Inactivity Cron Warning:** `config-variables.ts:2456-2487` sets `WORKSPACE_INACTIVE_DAYS_BEFORE_NOTIFICATION = 7`, `WORKSPACE_INACTIVE_DAYS_BEFORE_SOFT_DELETION = 14`, and `WORKSPACE_INACTIVE_DAYS_BEFORE_DELETION = 21`. These timers count from `suspendedAt` for workspaces whose Twenty status is `SUSPENDED`; they do not delete active workspaces merely because nobody uses them. Relvo suspends tenants at the reverse proxy and leaves the Twenty workspace status unchanged. Relvo deployments MUST configure these safely so paying or suspended tenants are never unexpectedly purged by Twenty's background cleaner before Relvo's retention window expires.

---

## 2. Tenancy Options Evaluation

| Criterion | Option A: Shared Multi-Workspace (Single Twenty Instance) | Option B: Dedicated Per-Tenant Instances (Recommended) | Option C: Pooled 5-Workspace Shards |
| --- | --- | --- | --- |
| **Licence Compliance (Zero Enterprise Key)** | **FAIL** — Blocked at 5 workspaces (`MAX_WORKSPACES_WITHOUT_ENTERPRISE_KEY = 5`) and 25 distinct users for custom AI. | **PASS** — Each instance runs `IS_MULTIWORKSPACE_ENABLED=false` (1 workspace, ≤ 25 seats on Starter/Pro/Business). Genuine customer isolation. | **FRAGILE** — Hits 25-seat instance cap with just 3 Professional tenants; complex shard rebalancing; risks appearing as a cap-evasion workaround. |
| **Data Isolation & Blast Radius** | Low — Shared `core` DB schema, shared Redis queues, shared `APP_SECRET`, shared Node process. A bug or CVE affects all tenants. | **High** — Dedicated DB + credentials, isolated Redis namespace/instance, dedicated `APP_SECRET`, isolated container runtime, scoped R2 prefix/credentials. | Medium — 5 tenants share blast radius, DB credentials, and process memory. |
| **UK GDPR / EU Data Residency** | Difficult — Single DB cannot cleanly pin individual tenants to UK vs EU without regional copies anyway. | **Native** — Each tenant instance is deployed into its chosen regional cell (`uk-lon` or `eu-fra`). | Moderate — Requires regional shards anyway. |
| **GDPR Erasure & Backup Restore** | High risk — Restoring one tenant from a shared PG backup risks overwriting other tenants; logical schema restore is error-prone. | **Clean** — Per-tenant encrypted `pg_dump` / PITR restore and cryptographic erasure (drop DB + revoke KMS key + delete R2 prefix). | High risk — Same shared-DB restore hazard across 5 tenants. |
| **Upstream Upgrade Safety** | High risk — All customers upgrade simultaneously; one failed migration breaks everyone. | **Safe** — Canary upgrades (pilot/internal tenant first, then staggered cohorts) with per-tenant rollback. | Medium — Upgrades affect 5 tenants at once. |
| **Infrastructure Cost (Pilot)** | Lowest (~1 container stack total). | **Higher per tenant** — Mitigated by container packing on UK VPS + shared PG server with strict per-tenant DB/role isolation (Starter/Pro) and dedicated PG for Business. | Slightly lower than Option B, much higher operational complexity. |

### Decision
**Adopt Option B: Dedicated Per-Tenant CRM Instances** (recorded in [ADR 0003](adr/0003-dedicated-per-tenant-crm-instances.md)). Dedicated instances provide genuine customer data isolation, native UK/EU data residency, clean per-tenant backup/restore/erasure, canary upgrades, and full compliance with Twenty's unmodified single-workspace free edition (`IS_MULTIWORKSPACE_ENABLED=false`, `IS_BILLING_ENABLED=false`, `ENTERPRISE_KEY` unset).

> **Compliance note:** Dedicated instances are chosen for genuine security, regulatory (UK GDPR/EU residency), and operational isolation—not as a device to evade paid Enterprise features. Tenants requiring > 25 seats on a single instance with custom AI providers will either use Relvo's independent external AI gateway app or require an explicit commercial licence review.

---

## 3. Dedicated Per-Tenant Instance Architecture

Each tenant provisioned by `relvonix-platform` receives an isolated runtime unit inside their selected regional cell:

```mermaid
flowchart LR
    subgraph RegionalCell["Regional Cell (uk-lon or eu-fra)"]
        Proxy["Edge Reverse Proxy (Caddy / Traefik / Nginx)<br/>TLS + Host Routing + Suspension Gate"]
        subgraph TenantUnit["Tenant Runtime Unit (<slug>.relvonix.com)"]
            Srv["twenty-server container<br/>Pinned image, non-root, read-only rootfs"]
            Wrk["twenty-worker container<br/>Pinned image, non-root"]
        end
        subgraph Storage["Isolated Tenant Data Stores"]
            PG[("PostgreSQL 16<br/>Dedicated DB: relvo_t_<id><br/>Dedicated Role: role_t_<id><br/>No cross-DB privileges")]
            Redis[("Redis 8<br/>Dedicated ACL user & key prefix<br/>or dedicated container (Business)")]
            R2[("Cloudflare R2 (Regional)<br/>Bucket/Prefix: tenants/<id>/<br/>Scoped R2 API Token")]
        end
    end

    Proxy -->|"HTTPS"| Srv
    Srv --> PG
    Wrk --> PG
    Srv --> Redis
    Wrk --> Redis
    Srv --> R2
    Wrk --> R2
```

### 3.1 Per-Tenant Environment Configuration (Mandatory Baseline)
Every customer CRM instance MUST be configured with:
- `IS_MULTIWORKSPACE_ENABLED=false`
- `IS_BILLING_ENABLED=false`
- `ENTERPRISE_KEY=` *(unset)*
- `SERVER_URL=https://<slug>.relvonix.com`
- Unique per-tenant `APP_SECRET` (256-bit random, stored in KMS/secrets manager)
- Unique per-tenant `PG_DATABASE_URL` with a PostgreSQL role that has `REVOKE ALL ON DATABASE` for all other databases and `CONNECT` only on `relvo_t_<id>`
- `STORAGE_TYPE=S_3` and a **dedicated R2 bucket per tenant** (`STORAGE_S3_NAME`), with unique `STORAGE_S3_*` credentials limited to that bucket. Long-lived R2 API tokens are scoped to buckets, and Twenty `v2.76.0` has no configurable storage prefix; keeping backups and exports out of the tenant's runtime bucket ensures a compromised CRM cannot delete its own backups. Any other references in the D06 design to a tenant storage prefix (`tenants/<org_id>/`) should be read as this dedicated bucket.
- `WORKSPACE_INACTIVE_DAYS_BEFORE_NOTIFICATION`, `WORKSPACE_INACTIVE_DAYS_BEFORE_SOFT_DELETION`, and `WORKSPACE_INACTIVE_DAYS_BEFORE_DELETION` set to positive, strictly increasing values consistent with Relvo's retention policy, so that Twenty's internal cleaner does not race with Relvo's control-plane retention policy (to be verified in D07).

### 3.2 Resource Sizing & Cost Guardrails (Draft — To Be Benchmarked in D07–D10)
- **Pilot / Starter Tier Packing:** Run multiple isolated tenant container pairs (`twenty-server` + `twenty-worker`) on a hardened UK Linux host with strict Docker memory/CPU cgroup limits, backed by a regional PostgreSQL 16 instance enforcing per-tenant databases and roles (zero cross-tenant DB privileges).
- **Business / High-Isolation Tier:** Dedicated PostgreSQL and Redis instances (or dedicated VPS node) for stricter noisy-neighbour isolation.
- **Action item:** Benchmark actual idle and active RAM/CPU usage of Twenty `v2.76.0` server + worker during D07–D10 to validate Starter (£29/month) unit economics before commercial launch.

---

## 4. Provisioning, Suspension, Backup, Export & Deletion

### 4.1 Provisioning (Idempotent)
1. Control plane acquires an idempotency lock on `provisioning_jobs(idempotency_key)`.
2. Allocates secrets in KMS (`APP_SECRET`, DB password, R2 token, webhook HMAC secret).
3. Creates PostgreSQL database `relvo_t_<id>` and restricted role `role_t_<id>`.
4. Deploys `twenty-server` and `twenty-worker` containers from the exact pinned digest (never `:latest`), runs migrations, and waits for `GET /healthz` HTTP 200.
5. Bootstraps the initial workspace via published GraphQL API (or documented CLI/seed step if automated signup cannot pass the configured CAPTCHA; do not build a CAPTCHA bypass — **Draft: verify exact non-interactive bootstrap flow in D07**). Keep the instance unreachable from the public internet during bootstrap.
6. Registers `<slug>.relvonix.com` on the regional reverse proxy with automated TLS only after bootstrap and permission checks complete, then sets `CRMInstance.status = active`. Tenant slugs MUST be validated as DNS labels and MUST NOT collide with reserved names such as `app`, `admin`, `api`, `apps`, `docs`, `status` and `www`.
7. Any unrecoverable step during initial provisioning triggers compensating rollback (remove route → stop/remove containers → drop DB/role → revoke KMS secrets). Automatic destruction is allowed only before the instance has been opened to the customer; later failures preserve data and alert operations.

### 4.2 Suspension & Reactivation
- **Trigger:** Billing grace period expires (`SUBSCRIPTION.status = past_due` past grace window) or verified abuse/security hold.
- **Mechanism:**
  1. Regional reverse proxy switches `<slug>.relvonix.com` to a Relvo-branded "Account Suspended" interstitial with links to `app.relvonix.com/billing` (to pay/reactivate) and `app.relvonix.com/data-export` (GDPR Art. 20 export & AGPL source notice).
  2. `twenty-worker` is stopped (halting background jobs/emails/webhooks); `twenty-server` is scaled to 0 after any pending export completes.
  3. Tenant database and R2 files remain encrypted and untouched during the retention grace window (default 30 days).
- **Reactivation:** On Stripe `invoice.paid` / `customer.subscription.updated`, after confirming the current Stripe subscription is active, worker starts containers, verifies `/healthz`, and restores reverse-proxy routing, only for billing suspensions. Abuse and security holds require a separate audited admin release.

### 4.3 Backups & Restore
- **Automated Daily Backups:** Encrypted per-tenant `pg_dump` (custom format, compressed, AES-256 encrypted with regional KMS key) uploaded to region-pinned Cloudflare R2 backup bucket (`backups/<region>/<org_id>/<timestamp>.dump.enc`).
- **Retention:** 30-day rolling backups for active tenants; RPO/RTO targets to be formally agreed before Pilot Days 21–25 gate (proposed pilot target: RPO 24h, RTO 4h).
- **Restore Verification:** Automated periodic restore test into an ephemeral verification database; manual restore runbook verified before pilot launch.

### 4.4 UK GDPR Export (Art. 20) & Erasure (Art. 17)
- **Scope:** These are proposed organisation-wide workflows. Individual data subject requests (access under Art. 15, portability, rectification, or erasure of a single person) must also be supported through a verified manual process before pilot launch. Erasure remains subject to legal retention obligations.
- **Export:** Customer Org Owner requests export via `app.relvonix.com`. Control plane calls the tenant's published REST/GraphQL APIs (temporarily waking `twenty-server` on an internal-only interface if suspended) to generate a portable JSON/CSV archive + attached files, stores it encrypted in R2 with a 72-hour signed download URL, and logs completion in `data_lifecycle_requests`.
- **Erasure:** Upon verified erasure request (or post-cancellation retention expiry):
  1. Remove reverse-proxy route and stop/destroy containers.
  2. Drop tenant PostgreSQL database `relvo_t_<id>` and role `role_t_<id>`.
  3. Delete all objects in the tenant's dedicated R2 bucket and the tenant's export artifacts.
  4. Delete Redis data and remove backup access for the tenant. Delete per-tenant backups immediately if they use a per-tenant encryption key, then destroy that key; if backups share a regional key, retain only those encrypted backups until the 30-day backup window expires, exclude the tenant from normal restores, and reapply the erasure if a restore occurs.
  5. Delete or anonymise control-plane personal data that is no longer needed (with retention for audit logs defined separately), retain only legally mandated invoicing/tax records (e.g., HMRC 6-year VAT/invoice retention in Stripe/Control Plane) with CRM PII stripped, and record erasure certificate in `data_lifecycle_requests`.

---

## 5. UK GDPR & EU Data Residency

| Requirement | Relvo Design |
| --- | --- |
| **Regional Pinning** | `organizations.data_region` is selected at signup (`uk-lon` at pilot launch; `eu-fra` when EU cell launches) and is immutable without an explicit audited migration. |
| **UK Hosting (Pilot)** | Control plane + `uk-lon` regional cell hosted in the United Kingdom (e.g., London VPS/cloud). Cloudflare R2 has no UK-only jurisdiction: its jurisdictions are `eu`, `us` and `fedramp`, and location hints are best effort only. Use EU-jurisdiction R2 buckets for UK pilot tenants after legal review of that transfer arrangement, or choose another provider if UK-only storage is required. |
| **EU Hosting (Expansion)** | Separate `eu-fra` regional cell (e.g., Frankfurt) for EU tenants, with EU-jurisdiction R2 buckets, so that primary CRM databases, files, and backups are stored in the EEA. Move or replicate the relevant control-plane data regionally before promising EU-only processing, because the pilot control plane is hosted in the UK. |
| **Subprocessors** | Documented subprocessor list (Stripe, Cloudflare/R2, Resend, Better Stack, VPS host, optional AI providers) published before pilot launch; DPAs executed with each. |
| **International Transfers** | Where a subprocessor processes personal data outside the UK/EEA (e.g., US-headquartered vendors), rely on an applicable adequacy decision or UK IDTA / EU SCCs + Transfer Risk Assessment (TRA). Email sync, AI providers, outreach apps, logs and customer-configured webhooks may process CRM record content outside the chosen region; they need an approved transfer assessment before being enabled, or must remain disabled for that tenant. This design has not been assessed for GDPR compliance. |
| **Lawful Basis & Notices** | Privacy Policy, Terms of Service, Data Processing Agreement (DPA), and DPIA (where high-risk processing such as AI/outreach applies) reviewed by legal counsel prior to Pilot Days 21–25 gate. |

---

## 6. Tenancy Isolation Verification Matrix (Pre-Pilot Gate)

Before onboarding any pilot customer (Days 21–25 gate), the following automated and manual tests MUST pass and be recorded at exact commit SHA:
1. **Cross-Tenant DB Isolation:** Connect as `role_t_A` and assert `PERMISSION DENIED` when attempting to connect to `relvo_t_B` or read control-plane tables.
2. **Cross-Tenant Storage Isolation:** Use Tenant A's R2 token to attempt `GetObject` / `ListObjects` on `tenants/<org_B>/` and assert HTTP 403.
3. **Cross-Tenant API & Webhook Isolation:** Attempt to use Tenant A's API key or JWT against `<slug-b>.relvonix.com` and assert HTTP 401/403; attempt to replay Tenant A's webhook signature for Tenant B and assert rejection.
4. **Provisioning Idempotency & Rollback:** Trigger duplicate `ProvisioningJob` with same `idempotency_key` (assert single instance created); inject failure at step 4 (assert DB, containers, and secrets are cleanly rolled back).
5. **Backup Restore & Erasure:** Restore Tenant A's encrypted backup to a clean DB and verify record integrity; execute erasure workflow and confirm zero residual DB, R2, or secret artifacts.
