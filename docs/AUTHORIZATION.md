# Relvo CRM — Control Plane Authorization & Admin Governance

> **Status:** Draft (D06 design, 30 Dec 2026). Covers the independent SaaS Control Plane (`app.relvonix.com`, `admin.relvonix.com`, `api.relvonix.com`) and its boundary with customer CRM instances. CRM-internal workspace RBAC is governed by Twenty `v2.76.0` core.

## 1. Security Principles

1. **Fail Closed:** Every API route, background action, and data query denies access unless an explicit, verified principal, tenant scope, and permission check succeed.
2. **Strict Tenant Isolation:** Customer principals can never read or mutate another organization's control-plane records, billing state, provisioning jobs, or CRM instance.
3. **Zero Unrestricted Access to Customer Data:** Relvo platform operators and administrators have **no default access** to customer CRM records, files, or user sessions.
4. **Mandatory Auditability:** Every administrative action, entitlement override, tenant suspension, and break-glass support grant is written to an append-only, tamper-evident audit log.
5. **Least Privilege & Separation of Duties:** Customer portal auth, platform admin auth, and machine-to-machine orchestrator credentials are completely separate trust domains with independent signing keys.

---

## 2. Trust Domains & Roles

### 2.1 Customer Portal RBAC (`app.relvonix.com` & `api.relvonix.com`)

All customer routes require a verified session and explicit `organization_id` membership check (backed by PostgreSQL Row-Level Security on control-plane tables as defence-in-depth).

| Role | View Org & Status | Manage Billing / Stripe Portal | Invite / Manage Org Roles | Approve Support Grant | Request GDPR Export / Erasure |
| --- | --- | --- | --- | --- | --- |
| `org_owner` | Yes | Yes | Yes (including transfer ownership) | Yes | Yes |
| `org_billing_admin` | Yes | Yes | No | No | No |
| `org_admin` | Yes | Read-only | Yes (except `org_owner`) | Yes | Export only |
| `org_member` | Basic status | No | No | No | No |

### 2.2 Relvo Platform Admin RBAC (`admin.relvonix.com`)

Access to `admin.relvonix.com` requires:
- Dedicated `admin_users` identity (never shared with customer `users` table)
- **Mandatory MFA** (WebAuthn/Passkey or TOTP) on every session
- Network restriction (Cloudflare Access / Zero Trust or VPN allowlist)
- Short session TTL (max 8 hours, 30-minute idle timeout)

| Admin Role | View Tenant Metadata & Health | Manage Billing / Credits / Refunds | Suspend / Resume / Retry Provisioning | Request Break-Glass Support Grant | Manage Admin Users & Global Config | Read Audit Logs |
| --- | --- | --- | --- | --- | --- | --- |
| `support_viewer` | Yes (no CRM data) | Read-only | No | No | No | Own actions |
| `support_operator` | Yes (no CRM data) | No | Retry failed jobs | **Yes (requires customer approval)** | No | Own actions |
| `billing_operator` | Billing metadata only | Yes (audited) | Billing suspend/resume | No | No | Billing logs |
| `platform_admin` | Yes (no CRM data) | Read-only | Yes (audited) | **Yes (requires customer approval)** | Yes (2-person review for prod) | All |
| `security_auditor` | Read-only | Read-only | No | No | No | **All (read-only)** |

---

## 3. Zero Unrestricted Customer Data Access & Break-Glass Protocol

### 3.1 Hardening Twenty Core Admin Controls
In Twenty `v2.76.0` (`packages/twenty-server/src/engine/core-modules/admin-panel/admin-panel.resolver.ts`), upstream exposes `canAccessFullAdminPanel` and `canImpersonate` flags (including `userLookupAdminPanel`, workspace chat thread queries, and impersonation).

In Twenty `v2.76.0`, these flags are fields on the user record and default to `false`. However, `sign-in-up.service.ts` sets **both** flags to `true` for the user who signs up when the instance has no server admin. The same admin panel allows full admin access to server configuration, feature flags and signing-key management.

For Relvo customer instances:
- Before D07 adopts a bootstrap flow, document who receives the first-user server-admin flags and verify the resulting permissions. Bootstrap MUST finish over an internal network before public routing is enabled, so an outside party cannot claim the instance. If the control plane creates the first user, that account MUST NOT remain a routine Relvo access path to customer data; restrict and audit its use as break-glass access or replace it with a design that gives the customer ownership without granting Relvo standing access.
- Restrict the Twenty admin panel and impersonation endpoints at the edge or through a reviewed AGPLv3 core change, unless a reviewed decision explicitly allows access.
- Routine Relvo staff accounts **MUST NOT** hold `canAccessFullAdminPanel = true` or `canImpersonate = true` on customer CRM instances.
- The Control Plane's per-tenant service API key is scoped strictly to published metadata/member/export operations needed for lifecycle management—never arbitrary interactive user impersonation.
- Direct SSH / `psql` access to customer databases is disabled for support staff and restricted to emergency infrastructure break-glass with full host-level session recording.

### 3.2 Audited Break-Glass Support Access Workflow

When a customer requests hands-on troubleshooting inside their CRM instance:

```mermaid
sequenceDiagram
    autonumber
    actor Support as Relvo Support Operator (MFA)
    participant AdminAPI as Control Plane (admin.relvonix.com)
    participant Audit as Append-Only Audit Log
    actor Customer as Customer Org Owner (app.relvonix.com)

    Support->>AdminAPI: Request SupportAccessGrant (org_id, ticket_ref, scope, ttl<=4h)
    AdminAPI->>Audit: Log SUPPORT_GRANT_REQUESTED
    AdminAPI->>Customer: Email + Portal notification with scope, operator name, TTL
    Customer->>AdminAPI: Explicitly approve grant (or deny)
    AdminAPI->>Audit: Log SUPPORT_GRANT_APPROVED
    AdminAPI->>Support: Issue time-boxed, scoped temporary credential / diagnostic view
    Note over Support,Audit: Every action under the grant logs grant_id + ticket_ref.<br/>Customer can revoke immediately at any time.
    AdminAPI->>Audit: Log SUPPORT_GRANT_EXPIRED / REVOKED & revoke credential
```

**Hard Rules for `support_access_grants`:**
- Maximum TTL: **4 hours** (non-renewable without a new customer approval).
- Mandatory `ticket_ref` linked to a real customer support ticket.
- Customer Org Owner can **revoke** the grant with one click in `app.relvonix.com`, immediately invalidating the temporary credential.
- Emergency security incident exception (e.g., active compromise where customer is unreachable): requires dual-approval (`platform_admin` + `security_auditor` or founder), logged as `EMERGENCY_BREAK_GLASS`, with mandatory post-incident customer notification under UK GDPR Art. 33/34 where applicable.

---

## 4. Immutable Admin Audit Logging

Every write or sensitive read on `admin.relvonix.com` (and every privileged control-plane mutation) MUST atomically record an entry in `admin_audit_logs`:
- **Fields:** `id`, `admin_user_id`, `target_organization_id`, `action`, `ticket_ref`, `ip_address`, `user_agent`, `metadata_redacted` (before/after diff, never secrets or raw PII), `occurred_at` (UTC).
- **Fail Closed:** If the audit entry cannot be written, privileged actions and sensitive reads MUST NOT proceed. External infrastructure actions record an audit intent first and the outcome afterwards.
- **Tamper Resistance:** The Control Plane database role has `INSERT` and `SELECT` only on `admin_audit_logs` (`UPDATE` and `DELETE` revoked). Audit events are also streamed asynchronously to independent log storage (Better Stack / immutable WORM R2 bucket) so even a compromised control-plane DB cannot erase history.
- **Retention:** Minimum 12 months online, 6 years archived for billing/compliance events (aligned with UK statutory requirements).

---

## 5. Machine-to-Machine & Secret Handling

- **Control Plane ↔ Tenant CRM:** Each tenant has a unique, rotatable API key and webhook HMAC secret stored in KMS/secrets manager (`crm_instances.secret_ref`). Compromise of one tenant's key cannot access any other tenant.
- **Control Plane ↔ Stripe / Resend / R2:** Environment-isolated credentials (`dev`, `staging`, `prod`); zero credentials in Git, Notion, Docker images, or logs.
- **Secret Rotation:** Automated or runbook-backed rotation every 90 days (and immediately on suspected exposure) for API keys, webhook secrets, and DB credentials.
- **CSRF, CORS & Cookies:** Strict origin allowlist per subdomain (`app.relvonix.com`, `admin.relvonix.com`, `<slug>.relvonix.com`), `HttpOnly`, `Secure`, `SameSite=Lax` cookies, and CSRF token verification on state-changing browser requests.

---

## 6. Negative Authorization Test Matrix (Mandatory Pre-Pilot Gate)

Before Pilot Days 21–25 GO/NO-GO, automated tests MUST verify every row below fails closed:

| Test Case | Expected Result |
| --- | --- |
| `org_member` attempts to open Stripe Billing Portal or request GDPR erasure | HTTP 403 Forbidden |
| Authenticated `org_owner` of Org A requests Org B's subscription, jobs, or export (IDOR) | HTTP 403/404 (RLS + middleware block) |
| Customer JWT presented to `admin.relvonix.com` API | HTTP 401/403 (distinct issuer/audience & signing key) |
| `support_viewer` attempts to suspend tenant or create a credit override | HTTP 403 Forbidden + audit log entry |
| `support_operator` attempts to use an unapproved, expired, or customer-revoked `SupportAccessGrant` | HTTP 403 Forbidden + credential rejected |
| Admin user without verified MFA attempts any `admin.relvonix.com` mutation | HTTP 403 MFA Required |
| Application DB role attempts `DELETE` or `UPDATE` on `admin_audit_logs` | PostgreSQL `PERMISSION DENIED` |
| Forged or replayed Stripe webhook / CRM webhook signature | HTTP 400 Rejected |
