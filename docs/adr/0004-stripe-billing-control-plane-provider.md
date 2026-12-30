# ADR 0004: Stripe as billing provider in the independent control plane

- **Status:** Proposed (Draft), 30 Dec 2026 — pending independent review and owner approval
- **Date:** 30 Dec 2026
- **Related task:** [D06, design independent SaaS control plane](https://app.notion.com/p/444dd43e0a9d81a38e7bc90110b873f7)

## Context

Relvo needs commercial subscription billing (GBP first for the UK market, then EUR for EU expansion), trials, upgrades/downgrades, dunning, and optional metered app add-ons.

Upstream Twenty's billing-related modules (348 files across `billing/`, `billing-webhook/`, `usage/` and `usage-limit/` in `packages/twenty-server/src/engine/core-modules/`) are marked `/* @license Enterprise */` and must not be used or copied. Relvo also requires zero storage of payment card data (PCI SAQ-A posture) and strict webhook verification and idempotency.

## Options considered

1. **Option A: Stripe (Hosted Checkout + Customer Portal + Verified Webhooks) in `relvonix-platform` (Recommended).** Industry-standard UK/EU support (GBP/EUR, Bacs/SEPA/cards, Stripe Tax/VAT), hosted Checkout and Billing Portal keep card data completely off Relvo servers, mature Node SDK, and rich test mode.
2. **Option B: Merchant of Record (Paddle / Lemon Squeezy).** Simplifies international VAT remittance, but higher transaction fees and less flexible metered/hybrid B2B invoicing workflows; can be re-evaluated if EU VAT OSS overhead proves material.
3. **Option C: Custom invoicing / manual bank transfer.** Acceptable only for bespoke Enterprise contracts, not self-serve SME SaaS.

## Decision

Adopt **Option A: Stripe**, integrated exclusively inside the independent proprietary control plane (`relvonix-platform`), starting in **Stripe Test Mode** until the commercial launch gate and owner approval are completed.

Key design rules (detailed in [BILLING.md](../BILLING.md)):
- All customer CRM instances run with `IS_BILLING_ENABLED=false`.
- Use Stripe-hosted Checkout and Customer Portal (zero card data on Relvo servers).
- Verify all webhook signatures with raw request bodies (`stripe.webhooks.constructEvent`) and enforce database-backed idempotency via `subscription_events(stripe_event_id UNIQUE)`.
- Never block customer GDPR Art. 20 data export or AGPLv3 §13 source notices during billing suspension.

## Consequences and trade-offs

- **Positive:** Fast self-serve checkout, PCI SAQ-A scope, clean separation from Twenty Enterprise billing, strong UK/EU currency support.
- **Negative:** Relvo remains merchant of record and must confirm UK VAT registration and EU VAT/OSS compliance (with Stripe Tax) before enabling Stripe Live Mode.
