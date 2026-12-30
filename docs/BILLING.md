# Relvo CRM — Independent Billing & Entitlements Design

> **Status:** Draft (D06 design, 30 Dec 2026). Stripe test mode only during development and pilot validation. Proposed pricing tiers below are **not approved commercial offers** and require owner, legal, and tax/VAT sign-off before live launch.

## 1. Licence Boundary & Separation

Upstream Twenty contains 348 files marked `/* @license Enterprise */` across `packages/twenty-server/src/engine/core-modules/` `billing/` (279), `billing-webhook/` (26), `usage/` (29) and `usage-limit/` (14) (governed by *The Twenty.com Commercial License*).

Relvo CRM **MUST NOT** enable, import, copy, or modify upstream Twenty billing code:
- Every customer CRM instance runs with `IS_BILLING_ENABLED=false` and `ENTERPRISE_KEY` unset.
- All subscription management, Stripe API calls, webhook processing, invoicing, and plan/seat/add-on entitlements live exclusively in the independent proprietary control plane (`relvonix-platform`).
- This preserves clean proprietary ownership under the Twenty Application Exception (pending legal confirmation; see [ADR 0002](adr/0002-independent-saas-control-plane-separation.md) and [ADR 0004](adr/0004-stripe-billing-control-plane-provider.md)).

---

## 2. Proposed Subscription Plans & Entitlements (Draft — Not Approved Offers)

Aligned with the Notion Commercial Launch & Pricing specification (GBP first; EUR and international currencies after tax/VAT review):

| Plan Code | Proposed Price (Draft) | Included Seats | Core Entitlements | Add-Ons |
| --- | --- | --- | --- | --- |
| `starter` | £29 / month (ex. VAT) | Up to 3 users | Dedicated CRM instance, core CRM objects, basic workflows, email sync, daily encrypted backups | Optional metered add-ons (when verified) |
| `professional` | £79 / month (ex. VAT) | Up to 10 users | Everything in Starter + AI credit allowance, outreach & enrichment apps *(only once tested and gated)* | Metered AI/outreach overages |
| `business` | £199 / month (ex. VAT) | Up to 25 users | Everything in Professional + advanced apps, priority support, higher storage/backup retention *(only once ready)* | Dedicated DB/node option, metered voice/AI |

**Commercial Guardrails:**
- **No selling unverified features:** Plans may only expose entitlements that have passed their corresponding QA gate.
- **25-Seat Alignment:** Business caps at 25 users, staying within Twenty's complimentary `MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25` threshold for self-hosted instances. Larger customers (> 25 seats) are handled via custom Enterprise evaluation.
- **Tax & VAT:** Configure Stripe Tax for UK VAT (and EU VAT/OSS when expanding to EU) only after accountant/legal review confirms registration thresholds and B2B reverse-charge handling.

---

## 3. Stripe Integration Architecture

### 3.1 PCI Posture (Zero Card Data Storage)
- Relvo **never** collects, processes, or stores raw payment card numbers, CVVs, or bank details.
- Initial sign-up and plan selection redirect to **Stripe-hosted Checkout** (`stripe.checkout.sessions.create`).
- Payment method updates, invoice PDF downloads, VAT ID updates, and self-service cancellations use the **Stripe Customer Portal** (`stripe.billingPortal.sessions.create`).
- Separate Stripe API keys are strictly enforced per environment:
  - Development / Staging / Pilot QA: **Stripe Test Mode** (`sk_test_*` or a restricted key, plus a separate `whsec_*` webhook signing secret).
  - Production: **Stripe Live Mode** (`sk_live_*` or a restricted key, plus a separate `whsec_*` webhook signing secret), enabled only after passing the commercial launch gate and explicit owner approval.

### 3.2 Webhook Verification & Idempotency
Endpoint: `POST https://api.relvonix.com/v1/webhooks/stripe`

1. **Raw Body Signature Verification:** Capture the unmodified raw request payload and verify the `Stripe-Signature` header via `stripe.webhooks.constructEvent(rawBody, sig, STRIPE_WEBHOOK_SECRET)`. Reject invalid or missing signatures with HTTP 400 immediately; log anomaly without echoing secrets. Keep the SDK's default timestamp tolerance to limit replay of old requests. Use raw-body parsing only for this route. After verification, reject events whose `livemode` does not match the environment; Stripe signing secrets use the same `whsec_` prefix in both modes.
   - Bind every event to an organisation through the server-created mapping between Stripe customer and organisation. Do not trust browser redirects or customer-supplied metadata alone to grant entitlements.
2. **Database-Backed Idempotency Ledger:** Insert `stripe_event_id` into `subscription_events` with a `UNIQUE` constraint inside a database transaction:
   - If `stripe_event_id` already exists with status `processed` or `ignored`, return HTTP 200 immediately (idempotent no-op).
   - If `received` or `failed`, re-enqueue safely.
   - Use `INSERT ... ON CONFLICT DO NOTHING` so concurrent duplicate deliveries return a safe response. Workers claim an event conditionally; business changes, entitlement updates and marking the event `processed` commit in one control-plane transaction. Provisioning uses its own unique job key.
3. **Out-of-Order Event Protection:** Do not blindly overwrite subscription state with stale webhook payloads. Stripe does not guarantee event order, and different events can share the same `created` second. The worker serialises processing per organisation and fetches the authoritative `stripe.subscriptions.retrieve(subId)` before mutating `subscriptions` and `entitlement_snapshots`.
4. **Fast Ack + Async Processing:** Persist the verified event row and enqueue a BullMQ job with a deterministic job ID derived from the Stripe event ID, returning HTTP 200 to Stripe within < 2 seconds to prevent webhook timeouts. A transactional outbox or a scheduled reconciler re-enqueues persisted events that were not queued, so a crash between the database write and the queue write cannot lose an event. If the event cannot be persisted, return an error so Stripe retries. Failed jobs retry with exponential backoff and alert Better Stack on dead-lettering.

### 3.3 Handled Stripe Webhook Events

| Stripe Event | Control Plane Action |
| --- | --- |
| `checkout.session.completed` | Link `stripe_customer_id` and `stripe_subscription_id` to `organization_id`. Grant entitlements and enqueue `ProvisioningJob` (idempotent) only if `payment_status` is `paid` or `no_payment_required` and the retrieved subscription is `active` or `trialing`. If payment is pending, wait. |
| `checkout.session.async_payment_succeeded` / `checkout.session.async_payment_failed` | On success, retrieve the subscription and grant entitlements and provision once (idempotent). On failure, do not provision; notify the customer. |
| `customer.subscription.created` / `updated` | Store or reconcile the event even if it arrives before `checkout.session.completed`. Sync plan, status (`trialing`, `active`, `past_due`, `canceled`), `current_period_end`, `cancel_at_period_end`; recompute `entitlement_snapshots` without granting paid entitlements while the initial payment is pending. |
| `invoice.paid` | Retrieve the current subscription. If it is `active` or `trialing` and no other overdue invoice remains, mark it healthy and clear `grace_period_ends_at`; if the instance was `suspended` solely for non-payment, enqueue `resume` job and email receipt link. Never lift an abuse or security hold because of a payment. |
| `invoice.payment_failed` | Transition subscription to match the retrieved Stripe subscription (normally `past_due`); if it is still unpaid, set `grace_period_ends_at` only if not already set (default 7 days from first failure, so repeated failures do not extend the grace period); send dunning email via Resend with Stripe Portal link. |
| `customer.subscription.deleted` | Transition that subscription to `canceled`; if the organisation has no other active or trialing subscription, enqueue `suspend` job (preserving data for 30-day retention window); notify Org Owner with export link. |
| `charge.dispute.created` | Alert `billing_operator` via Better Stack / admin queue; flag organization for manual review (never auto-delete data on dispute). |

---

## 4. Subscription & Grace Period State Machine

```mermaid
stateDiagram-v2
    [*] --> incomplete : Checkout started
    incomplete --> trialing : Trial started (optional)
    incomplete --> active : First invoice paid
    trialing --> active : Trial converts & invoice paid
    trialing --> past_due : Trial ends, payment fails
    trialing --> canceled : Trial canceled before conversion

    active --> past_due : Renewal invoice.payment_failed
    past_due --> active : Retry succeeds (invoice.paid)
    past_due --> suspended : Grace period (7d) expires unpaid
    suspended --> active : Late payment succeeds (invoice.paid)

    active --> canceled : Customer cancels (at period end)
    suspended --> canceled : Unpaid cancel threshold (e.g. 21d)
    canceled --> deletion_scheduled : Post-cancel retention (30d) expires
    deletion_scheduled --> [*] : GDPR-compliant decommission
```

**Mandatory Safeguards:**
- **Dunning Schedule (Draft):** Day 0 (payment failed email), Day 3 (reminder), Day 6 (24h suspension warning), Day 7 (instance suspended). Stripe Smart Retries handle automatic card retries.
- **Data Export Always Available:** Even in `suspended` or `canceled` (pre-deletion) states, the Org Owner can log into `app.relvonix.com` to export CRM data (UK GDPR Art. 20) and view AGPLv3 corresponding-source notices.

---

## 5. Entitlements, Seat Limits & Metered Usage

### 5.1 Entitlement Computation
- `entitlement_snapshots` stores the authoritative, materialized limits for each organization (`max_seats`, `storage_gb_limit`, `ai_credits_monthly`, `enabled_app_codes`), derived from `plan_entitlements` plus any audited admin overrides.
- Every first-party Relvo app (`relvonix-apps`) queries the Control Plane Entitlement API (`GET /v1/internal/entitlements/:orgId`, short-lived cached) before executing metered or gated actions.

### 5.2 Seat Limit Enforcement (Without Touching Enterprise Code)
Because Twenty's own billing/seat enforcement is Enterprise-licensed and disabled (`IS_BILLING_ENABLED=false`), Relvo enforces plan seat limits via published interfaces:
1. **Observation:** Control plane periodically polls the tenant's published GraphQL API (`workspaceMembers` count) and listens to member-creation webhooks, updating `crm_instances.observed_active_seats` and `usage_meters`.
2. **Soft Enforcement (MVP):** If `observed_active_seats > entitlement_snapshots.max_seats`:
   - Immediate banner/email to Org Owner prompting upgrade via Stripe Portal within a 7-day grace window.
   - Prevents further seat-invitations initiated from the Relvo Control Plane portal.
3. **Hard Enforcement (Future Evaluation):** If commercial experience shows soft enforcement is insufficient, evaluate a minimal, clean AGPLv3 seat-webhook or pre-invite check in `haseeb099/Relvonix` (never touching Enterprise files).

### 5.3 Upgrades, Downgrades & Metered Add-Ons
- **Upgrade (e.g., Starter → Professional):** Immediate Stripe proration (`proration_behavior: 'create_prorations'`), immediate recomputation of `entitlement_snapshots`.
- **Downgrade (e.g., Professional → Starter):** Scheduled for `current_period_end`. Pre-check verifies `observed_active_seats <= target_plan.max_seats`; if exceeded, customer is guided to deactivate excess seats before downgrade takes effect.
- **Metered Add-Ons (Phase 3+):** Proprietary apps (AI gateway, RingDong voice, lead enrichment) emit signed usage events to `usage_meters`. Hard monthly spend caps are enforced in the Control Plane before calling external paid APIs to protect both Relvo and customer budgets.

---

## 6. Test-Mode Verification Plan (Pilot Days 21–25 Gate)

Before Pilot GO/NO-GO, execute and record evidence (commit SHA, logs, Stripe test event IDs) for:
1. Successful Checkout (Stripe test card `4242...`) → idempotent tenant provisioning.
2. Declined card (`4000...0002`) → `past_due` transition + dunning email + no duplicate provisioning.
3. Webhook replay (send identical `stripe_event_id` twice) → second request returns HTTP 200 and performs zero duplicate mutations.
4. Invalid webhook signature → rejected with HTTP 400.
5. Plan upgrade & downgrade → proration and `entitlement_snapshots` updated accurately.
6. Suspension on grace expiry → `<slug>.relvonix.com` shows suspension page, worker stops, data export still works; subsequent payment reactivates cleanly.
7. Cancellation & receipt verification → Stripe invoice/receipt delivered; retention timer set.
