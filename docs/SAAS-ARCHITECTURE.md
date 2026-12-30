# Relvo CRM — Independent SaaS Control Plane Architecture

> **Status:** Draft (D06 design, 30 Dec 2026). Pending independent review and owner approval before creating the private platform repository or beginning implementation.
>
> **Pinned CRM core:** [`haseeb099/Relvonix`](https://github.com/haseeb099/Relvonix) at `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`).

## 1. Purpose and Licence Boundary

Relvo CRM is a commercial, AI-powered CRM SaaS targeting SMEs in the United Kingdom and European Union. Its CRM core is built on the open-source Twenty CRM (`AGPLv3` with the **Twenty Application Exception**).

To build a commercially sustainable SaaS with **zero Twenty Enterprise subscription fees** and full licence compliance, the **Relvo SaaS Control Plane** MUST be architected as a genuinely independent proprietary platform:

1. **Strict Repository and Runtime Separation:** Control-plane source code, billing logic, tenant orchestration, and commercial portals MUST live in a separate private repository (proposed: `haseeb099/relvonix-platform`, not yet created; requires owner approval) and deploy as independent services. Nothing from the control plane is committed to the public core repository `haseeb099/Relvonix`.
2. **Published Application Interfaces Only:** The control plane communicates with customer Twenty CRM instances **exclusively** via published Application Interfaces:
   - GraphQL API (`/graphql`, `/metadata`)
   - REST API (`/rest/*`)
   - Outbound/inbound Webhooks
   - Twenty App SDK / CLI (`twenty-sdk`, `twenty-cli`, MIT-licensed)
   - Infrastructure/container lifecycle management (provisioning, health checks, backups, routing)
   The control plane MUST NOT import Twenty server TypeScript modules, link against Twenty internal libraries, or connect directly to a customer CRM's PostgreSQL schema.
3. **Zero Upstream Enterprise Billing Reuse:** Upstream billing-related modules under `packages/twenty-server/src/engine/core-modules/` (`billing/`, `billing-webhook/`, `usage/` and `usage-limit/`; 348 `/* @license Enterprise */` files in total) are governed by *The Twenty.com Commercial License*. All Relvo CRM instances run with `IS_BILLING_ENABLED=false` and `ENTERPRISE_KEY` unset. Relvo implements its own independent billing, plan, and entitlement system using Stripe.
4. **AGPLv3 §13 Corresponding-Source Compliance:** Any modification made to the Twenty core (`haseeb099/Relvonix`) remains AGPLv3 and publicly available via the fork. Commercial suspension or billing enforcement MUST never block customers from accessing corresponding-source notices or exercising their data export rights.

> **Legal review note (Draft):** Reliance on the Twenty Application Exception for the control plane and the treatment of upstream Enterprise-marked files in the public fork (`KI-001`) remain subject to qualified legal review before commercial launch. See [LICENSE-AUDIT.md](LICENSE-AUDIT.md) and [ADR 0002](adr/0002-independent-saas-control-plane-separation.md).

---

## 2. Repository and Domain Boundaries

### 2.1 Repository Layout

| Repository | Status | Visibility | Licence | Responsibility |
| --- | --- | --- | --- | --- |
| `haseeb099/Relvonix` | **Exists** | Public (fork) | AGPLv3 (upstream notices retained) | Rebranded Twenty CRM core, governance docs, sync tooling |
| `haseeb099/relvonix-platform` | **Proposed** (needs approval) | Private | Proprietary (independent) | SaaS control plane API, tenant portal, admin console, provisioner, Stripe billing |
| `haseeb099/relvonix-apps` | **Proposed** (future) | Private | Proprietary (SDK/API boundary) | First-party Relvo apps (RingDong voice, AI gateway, outreach, etc.) |
| `haseeb099/relvonix-infrastructure` | **Proposed** (future) | Private | Private (subject to AGPL §13 check) | IaC, Docker Compose / orchestration templates, secret references (no raw secrets) |
| `haseeb099/relvonix-website` | **Proposed** (future) | Private | Proprietary | Public marketing site (`relvonix.com`) |

### 2.2 Proposed Domain Topology (Draft — No Live DNS Changes Yet)

| Domain | Service | Access |
| --- | --- | --- |
| `relvonix.com` | Marketing site | Public |
| `app.relvonix.com` | Control Plane Customer Portal (signup, onboarding, billing, team & org settings) | Authenticated customers |
| `admin.relvonix.com` | Control Plane Operator Console (tenant health, audited support grants, ops) | MFA-verified Relvo staff (VPN/Zero Trust restricted) |
| `api.relvonix.com` | Control Plane API & Webhook Receiver (Stripe, CRM webhooks) | API / TLS / signature verified |
| `<tenant-slug>.relvonix.com` | Dedicated Customer CRM Instance (Twenty `v2.76.0` core) | Tenant users only; reserved service names cannot be registered as tenant slugs |
| `apps.relvonix.com` | Relvo App Catalog (future Phase 3) | Public / authenticated |
| `docs.relvonix.com` | Customer documentation | Public |
| `status.relvonix.com` | Better Stack status page | Public |

---

## 3. High-Level System Architecture

```mermaid
flowchart TB
    subgraph Public["Public & Customer Edge (Cloudflare DNS / TLS / WAF)"]
        Browser["Customer Browser"]
        AdminBrowser["Relvo Operator Browser (MFA + Zero Trust)"]
        StripeExt["Stripe (Checkout, Portal, Webhooks)"]
    end

    subgraph ControlPlane["Independent SaaS Control Plane (relvonix-platform — Proprietary)"]
        PortalUI["Customer Portal UI<br/>(app.relvonix.com)"]
        AdminUI["Admin Console UI<br/>(admin.relvonix.com)"]
        CPApi["Control Plane API<br/>(api.relvonix.com)"]
        Worker["Provisioner & Billing Worker<br/>(BullMQ)"]
        CPDB[("Control Plane PostgreSQL 16<br/>(Tenants, Plans, Subs, Audit Logs)")]
        CPRedis[("Control Plane Redis 8<br/>(Queues, Rate Limits, Cache)")]
    end

    subgraph External["External Managed Services"]
        Resend["Resend / SMTP<br/>(Transactional Email)"]
        R2["Cloudflare R2<br/>(Encrypted Backups & Tenant Files)"]
        BetterStack["Better Stack<br/>(Uptime, Logs, Alerts)"]
    end

    subgraph DataPlane["CRM Data Plane (UK / EU Regional Cells — Dedicated Per-Tenant Instances)"]
        EdgeProxy["Regional Reverse Proxy / Ingress<br/>(TLS + Tenant Suspension Gate)"]
        subgraph TenantA["Tenant A (<slug-a>.relvonix.com)"]
            CRMA["Twenty Server + Worker<br/>(IS_MULTIWORKSPACE_ENABLED=false<br/>IS_BILLING_ENABLED=false)"]
            DBA[("Tenant A PG DB<br/>+ Isolated Credentials")]
        end
        subgraph TenantB["Tenant B (<slug-b>.relvonix.com)"]
            CRMB["Twenty Server + Worker<br/>(IS_MULTIWORKSPACE_ENABLED=false<br/>IS_BILLING_ENABLED=false)"]
            DBB[("Tenant B PG DB<br/>+ Isolated Credentials")]
        end
    end

    Browser --> PortalUI
    Browser --> EdgeProxy
    AdminBrowser --> AdminUI
    StripeExt -->|"Signed Webhooks"| CPApi

    PortalUI --> CPApi
    AdminUI --> CPApi
    CPApi --> CPDB
    CPApi --> CPRedis
    CPApi -->|"Checkout / Portal API"| StripeExt
    Worker --> CPDB
    Worker --> CPRedis
    Worker --> Resend
    Worker -->|"Provision / Suspend / Backup"| EdgeProxy
    Worker -->|"Published GraphQL / REST API"| CRMA
    Worker -->|"Published GraphQL / REST API"| CRMB

    EdgeProxy --> CRMA
    EdgeProxy --> CRMB
    CRMA --> DBA
    CRMB --> DBB
    CRMA -->|"Tenant-scoped Prefix"| R2
    CRMB -->|"Tenant-scoped Prefix"| R2
    CPApi --> BetterStack
    Worker --> BetterStack
```

---

## 4. Proposed Tech Stack for `relvonix-platform` (Draft)

| Layer | Proposed Choice | Justification |
| --- | --- | --- |
| **Runtime & Language** | **TypeScript 5.x on Node.js 26 LTS** | Matches Twenty `v2.76.0` (`Node 26.15.1`, TypeScript); single language across core, control plane, and SDK apps; strong static typing for billing/state machines. |
| **API Framework** | **Fastify 5** (with TypeBox/Zod schema validation) | Lightweight, low memory footprint (critical for £15–80/month pilot budget), native TypeScript schema validation, fast raw-body handling for Stripe webhook verification. *(Alternative: NestJS if team prefers matching Twenty's DI conventions.)* |
| **Database & ORM** | **PostgreSQL 16 + Drizzle ORM** | Same PG 16 engine as Twenty; Drizzle provides explicit SQL migrations, type-safe queries, zero runtime reflection overhead, and clean support for PostgreSQL Row-Level Security (RLS). |
| **Background Jobs** | **BullMQ on Redis 8** | Reliable idempotent job queues with exponential backoff, dead-letter queues, and concurrency controls for provisioning, webhook replay, and backup jobs. |
| **Web UI (Portal & Admin)** | **Next.js (App Router) + Tailwind CSS** | Clean separation between `app.relvonix.com` and `admin.relvonix.com` (separate builds or strict host-based routing + middleware), SSR/RSC support, rapid UI delivery. |
| **Authentication** | **Dedicated Control Plane Auth** (Argon2id passwords, HttpOnly Secure SameSite cookies, TOTP/WebAuthn MFA, optional OIDC) | Keeps control-plane identity decoupled from Twenty core; mandatory MFA for `admin.relvonix.com`. |
| **Billing** | **Stripe Node SDK** (Checkout, Customer Portal, Webhooks, Stripe Tax) | PCI SAQ-A (zero card storage), GBP/EUR multi-currency, UK/EU VAT support. |
| **Transactional Email** | **Resend** (with SMTP fallback) | Matches Notion commercial stack; clean delivery logs and React Email templates. |
| **Secrets Management** | **SOPS + age** (pilot) → **Cloud KMS / Vault / Infisical** (production) | Zero plaintext secrets in Git or Notion; per-tenant credential isolation and rotation. |
| **Observability** | **Structured JSON logs (Pino) + OpenTelemetry + Better Stack** | Redacted logs (no PII/secrets), uptime checks, queue depth and DB alerts. |

---

## 5. Control Plane Data Model (ERD)

All control-plane entities reside in the **Control Plane PostgreSQL database**, completely separate from any customer CRM database.

```mermaid
erDiagram
    ORGANIZATIONS ||--o{ ORGANIZATION_MEMBERS : has
    ORGANIZATIONS ||--o| CRM_INSTANCES : owns
    ORGANIZATIONS ||--o{ SUBSCRIPTIONS : holds
    ORGANIZATIONS ||--o{ ENTITLEMENT_SNAPSHOTS : has
    ORGANIZATIONS ||--o{ USAGE_METERS : records
    ORGANIZATIONS ||--o{ PROVISIONING_JOBS : executes
    ORGANIZATIONS ||--o{ SUPPORT_ACCESS_GRANTS : authorizes
    ORGANIZATIONS ||--o{ DATA_LIFECYCLE_REQUESTS : tracks

    USERS ||--o{ ORGANIZATION_MEMBERS : belongs_to
    PLANS ||--o{ PLAN_ENTITLEMENTS : defines
    PLANS ||--o{ SUBSCRIPTIONS : governs
    SUBSCRIPTIONS ||--o{ SUBSCRIPTION_EVENTS : logs

    ADMIN_USERS ||--o{ ADMIN_AUDIT_LOGS : writes
    ADMIN_USERS ||--o{ SUPPORT_ACCESS_GRANTS : requests

    ORGANIZATIONS {
        uuid id PK
        string name
        string slug UK
        string status "pending|active|suspended|deletion_scheduled|deleted"
        string data_region "uk-lon|eu-fra"
        string billing_email
        string vat_number
        string country_code
        timestamp created_at
        timestamp updated_at
    }

    USERS {
        uuid id PK
        string email UK
        string password_hash
        string full_name
        boolean email_verified
        boolean mfa_enabled
        timestamp created_at
    }

    ORGANIZATION_MEMBERS {
        uuid id PK
        uuid organization_id FK
        uuid user_id FK
        string role "org_owner|org_billing_admin|org_admin|org_member"
        timestamp invited_at
        timestamp accepted_at
    }

    CRM_INSTANCES {
        uuid id PK
        uuid organization_id FK
        string subdomain UK
        string data_region "uk-lon|eu-fra"
        string status "queued|provisioning|active|suspending|suspended|decommissioning|deleted"
        string pinned_image_tag "e.g. relvo-crm:v2.76.0-r1"
        string host_node_id
        string db_name
        string storage_prefix
        string secret_ref "Vault/KMS path — never plaintext"
        int observed_active_seats
        timestamp last_health_check_at
        timestamp created_at
    }

    PLANS {
        uuid id PK
        string code UK "starter|professional|business"
        string name
        string currency "GBP|EUR"
        int unit_amount_minor "e.g. 2900"
        string billing_interval "month|year"
        string stripe_product_id
        string stripe_price_id
        boolean is_active
    }

    PLAN_ENTITLEMENTS {
        uuid id PK
        uuid plan_id FK
        string feature_key "max_seats|ai_credits_monthly|app_slots|storage_gb"
        string value_type "integer|boolean|string"
        string limit_value
    }

    SUBSCRIPTIONS {
        uuid id PK
        uuid organization_id FK
        uuid plan_id FK
        string stripe_customer_id
        string stripe_subscription_id UK
        string status "trialing|active|past_due|unpaid|canceled|incomplete"
        timestamp current_period_start
        timestamp current_period_end
        timestamp trial_ends_at
        timestamp grace_period_ends_at
        boolean cancel_at_period_end
        timestamp updated_at
    }

    SUBSCRIPTION_EVENTS {
        uuid id PK
        string stripe_event_id UK "Idempotency key"
        string event_type
        uuid subscription_id FK
        string processing_status "received|processed|ignored|failed"
        jsonb payload_redacted
        timestamp received_at
        timestamp processed_at
    }

    ENTITLEMENT_SNAPSHOTS {
        uuid id PK
        uuid organization_id FK
        int max_seats
        int storage_gb_limit
        int ai_credits_monthly
        jsonb enabled_app_codes
        string source "plan|override"
        timestamp computed_at
    }

    USAGE_METERS {
        uuid id PK
        uuid organization_id FK
        string metric_key "active_seats|storage_bytes|ai_credits|voice_minutes"
        bigint quantity
        timestamp period_start
        timestamp period_end
        timestamp recorded_at
    }

    PROVISIONING_JOBS {
        uuid id PK
        uuid organization_id FK
        string idempotency_key UK
        string job_type "provision|upgrade|suspend|resume|backup|export|decommission"
        string status "queued|running|succeeded|failed|rolled_back"
        string current_step
        jsonb step_checkpoints
        string error_code
        timestamp started_at
        timestamp finished_at
    }

    ADMIN_USERS {
        uuid id PK
        string email UK
        string role "support_viewer|support_operator|billing_operator|platform_admin|security_auditor"
        boolean mfa_enforced
        boolean is_active
        timestamp last_login_at
    }

    ADMIN_AUDIT_LOGS {
        uuid id PK
        uuid admin_user_id FK
        uuid target_organization_id FK
        string action
        string ticket_ref
        string ip_address
        jsonb metadata_redacted
        timestamp occurred_at
    }

    SUPPORT_ACCESS_GRANTS {
        uuid id PK
        uuid organization_id FK
        uuid requested_by_admin_id FK
        uuid approved_by_user_id FK
        string ticket_ref
        string scope "read_health|config_diagnostics|temporary_support"
        string status "requested|approved|active|revoked|expired"
        timestamp expires_at
        timestamp revoked_at
    }

    DATA_LIFECYCLE_REQUESTS {
        uuid id PK
        uuid organization_id FK
        uuid requested_by_user_id FK
        string request_type "gdpr_export|gdpr_erasure"
        string status "requested|verified|processing|completed|failed"
        string artifact_ref
        timestamp requested_at
        timestamp completed_at
    }
```

---

## 6. Published Interface Boundaries (Control Plane ↔ Twenty Core)

The control plane interacts with each dedicated customer CRM instance **only** through published interfaces:

| Direction | Interface | Purpose | Auth Mechanism |
| --- | --- | --- | --- |
| Control Plane → CRM | `GET /healthz` | Liveness and readiness monitoring | Internal network / TLS |
| Control Plane → CRM | GraphQL `/graphql` (`signUpInWorkspace`, `activateWorkspace`, `workspace` queries, `workspaceMembers`) | Initial tenant workspace bootstrap, seat count observation, workspace metadata sync | Scoped per-tenant API Key / initial bootstrap token stored in KMS |
| Control Plane → CRM | REST `/rest/*` & GraphQL `/metadata` | Data export orchestration (GDPR Art. 20), app entitlement checks | Per-tenant scoped API Key |
| CRM → Control Plane | Outbound Webhooks | Workspace member added/removed events (for real-time seat quota checks), app lifecycle events | HMAC-SHA256 signed webhook secret per tenant |
| Control Plane → Edge/Orchestrator | Container / Reverse Proxy API | Provision container stack, suspend/resume ingress routing, run encrypted `pg_dump` backups, rolling image upgrades, full decommission | mTLS / signed orchestrator credentials |

**Explicitly Forbidden Couplings:**
- No direct SQL queries from Control Plane into any tenant's PostgreSQL database.
- No importing `packages/twenty-server` or `packages/twenty-shared` internal billing/auth services into `relvonix-platform`.
- No modifying `EnterprisePlanService` or setting unauthorized `ENTERPRISE_KEY` values.

---

## 7. Tenant Provisioning Flow (Idempotent & Reversible)

```mermaid
sequenceDiagram
    autonumber
    actor Customer
    participant Portal as Control Plane API
    participant Stripe as Stripe Checkout
    participant Queue as Provisioner Worker (BullMQ)
    participant Infra as Regional Host / Edge Proxy
    participant CRM as Dedicated Twenty Instance

    Customer->>Portal: Sign up (org name, slug, data_region=uk-lon, plan)
    Portal->>Portal: Create Organization (status=pending) + Org Owner
    Portal->>Stripe: Create Checkout Session (customer_id, plan, idempotency_key)
    Stripe-->>Customer: Hosted Checkout Page
    Customer->>Stripe: Complete payment / start trial
    Stripe->>Portal: Webhook checkout.session.completed (HMAC verified)
    Portal->>Portal: Record event in subscription_events (idempotent)
    Portal->>Portal: Activate Subscription & EntitlementSnapshot
    Portal->>Queue: Enqueue ProvisioningJob (idempotency_key=org_id:provision)

    Queue->>Infra: 1. Generate per-tenant secrets (APP_SECRET, DB creds, R2 prefix) in KMS
    Queue->>Infra: 2. Create isolated PG database & dedicated DB role
    Queue->>Infra: 3. Start Twenty server + worker containers (pinned image, IS_MULTIWORKSPACE_ENABLED=false, IS_BILLING_ENABLED=false)
    Queue->>CRM: 4. Run database migrations & poll GET /healthz
    Queue->>CRM: 5. Bootstrap first workspace via published GraphQL API & generate scoped API key
    Queue->>Infra: 6. Configure <slug>.relvonix.com TLS route on Edge Proxy
    Queue->>Portal: 7. Mark CRMInstance=active & ProvisioningJob=succeeded
    Portal->>Customer: Send welcome email via Resend with <slug>.relvonix.com login link

    Note over Queue,Infra: On failure at any step: retry idempotently (max 3).<br/>If unrecoverable, execute compensating rollback:<br/>remove ingress route -> stop containers -> drop DB -> revoke KMS secrets -> mark failed & alert ops.
```

---

## 8. Lifecycle State Machines

### 8.1 Tenant & CRM Instance Lifecycle

```mermaid
stateDiagram-v2
    [*] --> pending : Org created
    pending --> provisioning : Checkout/trial confirmed
    provisioning --> active : Health check + bootstrap passed
    provisioning --> failed : Unrecoverable error (rolled back)
    failed --> provisioning : Manual/auto retry
    active --> suspended : Billing grace expired / Admin abuse hold
    suspended --> active : Payment recovered / Admin release
    active --> deletion_scheduled : Owner cancellation or GDPR erasure
    suspended --> deletion_scheduled : Retention window elapsed (e.g. 30d)
    deletion_scheduled --> deleted : Export window closed -> containers, DB, R2, backups purged
    deleted --> [*]
```

### 8.2 Subscription Lifecycle

See [BILLING.md](BILLING.md) for the complete Stripe subscription state machine (`trialing`, `active`, `past_due`, `suspended`, `canceled`).

---

## 9. Security, UK GDPR & EU Data Residency Summary

- **Zero Unrestricted Admin Access:** Platform operators have no default access to customer CRM data. Support access requires an explicit, time-boxed, customer-approved `SupportAccessGrant` and writes to append-only `admin_audit_logs`. See [AUTHORIZATION.md](AUTHORIZATION.md).
- **Data Residency:** Each organization selects a `data_region` at signup (`uk-lon` for UK customers at pilot launch; `eu-fra` for EU customers when the EU regional cell is provisioned). The design aims to keep primary tenant CRM databases, Redis, and Cloudflare R2 buckets in that region or an approved equivalent; Cloudflare R2 has no UK-only jurisdiction. See [TENANCY.md](TENANCY.md) for exceptions and open checks.
- **GDPR Rights:** Export (Art. 20) and Erasure (Art. 17) are first-class control-plane workflows (`data_lifecycle_requests`) that remain accessible even when a subscription is suspended.

---

## 10. Phased Migration & Implementation Plan (Draft)

| Phase | Days (Roadmap) | Milestone | Verification Gate |
| --- | --- | --- | --- |
| **Phase 0: Design & Approval** | Day 6 (D06) | Approve architecture, tenancy model, billing design, and private repo creation (`haseeb099/relvonix-platform`). | Independent review of D06 PR + owner sign-off on repo creation. |
| **Phase 1: Control Plane MVP** | Days 7–14 | Scaffold `relvonix-platform` (Fastify, PG 16, Drizzle, BullMQ), org/user auth, Stripe test-mode Checkout & webhook idempotency, Docker Compose single-node provisioner. | Unit + integration tests for idempotency, RBAC, and negative cross-tenant checks. |
| **Phase 2: Pilot Deployment (UK)** | Days 15–25 | Deploy control plane + first dedicated SME tenant instance in UK region (`uk-lon`), Cloudflare DNS/TLS, R2 encrypted backups, Resend emails, Better Stack monitoring. | Pilot Security & Production Acceptance Gate (Days 21–25): backup restore test, Stripe test-mode end-to-end, GDPR pack, GO/NO-GO review. |
| **Phase 3: Multi-Node & App Entitlements** | Days 26–50 | Automated multi-node scheduling, per-tenant app installation & metered add-on billing, webhook-driven seat enforcement. | Day 50 six-app integration & permission gate. |
| **Phase 4: EU Cell & Enterprise Readiness** | Days 51–90 | Add `eu-fra` regional cell, automated zero-downtime rolling upgrades of pinned Twenty releases, load & DR testing, formal legal/penetration review. | Days 86–90 release QA & DR gate. |

---

## 11. Risks and Open Questions

| ID | Risk / Question | Impact | Proposed Mitigation / Next Step |
| --- | --- | --- | --- |
| **R-01** | **Legal sign-off on Application Exception & public fork (`KI-001`)** | High (commercial blocker) | Obtain qualified legal review confirming that `relvonix-platform` qualifies under the Twenty Application Exception and resolving `KI-001` before accepting paid customers. |
| **R-02** | **Per-tenant memory/CPU cost at Starter (£29/mo) tier** | High (unit economics) | Measure actual RAM/CPU footprint of a single idle and active Twenty `v2.76.0` server + worker container during D07–D10; optimize container packing and shared-host PG clusters with per-tenant DB isolation. |
| **R-03** | **Initial workspace bootstrap via GraphQL API** | Medium (automation) | Verify exact non-interactive `signUpInWorkspace` / `activateWorkspace` mutation sequence against a fresh `v2.76.0` instance with `IS_MULTIWORKSPACE_ENABLED=false` during D07; document any gaps. |
| **R-04** | **Seat limit enforcement without patching Enterprise code** | Medium (revenue leakage) | Observe seat count via published GraphQL `workspaceMembers` query + webhooks; enforce soft warning + billing overage/upgrade prompt in Control Plane. Evaluate whether a minimal AGPL core hook is needed if hard seat caps are required. |
| **R-05** | **UK/EU VAT & Stripe Tax registration** | Medium (compliance) | Confirm UK VAT registration threshold and EU OSS requirements with an accountant before enabling live Stripe mode. |
| **Q-01** | **Private platform repo name & creation** | Approval needed | Owner to approve creating private repo `haseeb099/relvonix-platform`. |
| **Q-02** | **Pilot hosting provider (UK VPS / Cloud)** | Approval needed | Owner to approve UK hosting provider (e.g., Hetzner/DigitalOcean/AWS `eu-west-2`) within £10–30/month pilot budget before Phase 2. |
