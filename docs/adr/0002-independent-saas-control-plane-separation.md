# ADR 0002: Independent proprietary SaaS control plane separation

- **Status:** Proposed (Draft), 30 Dec 2026 — pending independent review and owner approval
- **Date:** 30 Dec 2026
- **Related task:** [D06, design independent SaaS control plane](https://app.notion.com/p/444dd43e0a9d81a38e7bc90110b873f7)

## Context

Relvo CRM is built on Twenty (`AGPLv3` with the **Twenty Application Exception**), forked at `haseeb099/Relvonix` and pinned to `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`).

To operate Relvo as a commercial SaaS in the UK and EU with zero Twenty Enterprise subscription fees, Relvo requires multi-tenant signup, organization management, Stripe billing, plan entitlements, tenant provisioning, GDPR lifecycle workflows, and an audited operator console.

Embedding this commercial SaaS control plane inside `haseeb099/Relvonix` would:
1. Subject the commercial control-plane code to AGPLv3 copyleft obligations.
2. Create merge conflicts on every upstream Twenty synchronization.
3. Risk accidental coupling to upstream's 348 `/* @license Enterprise */` billing-related files.

## Options considered

1. **Option A: Independent proprietary control plane in a separate private repository (Recommended).** Build the SaaS control plane in a new private repository (proposed name: `haseeb099/relvonix-platform`), deploying it as independent services that communicate with customer Twenty instances exclusively through published Application Interfaces (REST/GraphQL APIs, webhooks, SDK/CLI, and container/proxy orchestration).
2. **Option B: Build SaaS billing and tenant management directly inside `haseeb099/Relvonix`.** Keeps a single repository, but forces commercial SaaS code under AGPLv3, increases upstream merge conflicts, and blurs licence boundaries.
3. **Option C: Purchase a Twenty Enterprise licence and enable upstream multi-workspace billing.** Eliminates custom billing work but contradicts the business objective of zero Twenty subscription fees and creates vendor lock-in.

## Decision

Adopt **Option A**: build an independent proprietary SaaS control plane in a separate private repository (proposed: `haseeb099/relvonix-platform`, not yet created; requires explicit owner approval).

Strict boundary rules:
- Zero control-plane code, secrets, or customer data may be committed to `haseeb099/Relvonix`.
- The control plane MUST NOT import Twenty internal modules, connect directly to customer CRM PostgreSQL schemas, or reuse any `/* @license Enterprise */` code.
- All CRM core interactions MUST use published Application Interfaces (`/graphql`, `/metadata`, `/rest/*`, webhooks, `/healthz`).
- Any modifications made to Twenty core remain AGPLv3 in `haseeb099/Relvonix` with §13 corresponding-source access preserved.

## Consequences and trade-offs

- **Positive:** Clean licence boundary aligned with the Twenty Application Exception; minimal upstream merge friction; independent release cadence for commercial features.
- **Negative:** Requires maintaining a second repository, separate auth/portal UI, and cross-service orchestration.
- **Open requirement:** Qualified legal review is still required before commercial launch to confirm Application Exception eligibility alongside `KI-001`. Owner approval is required before creating `haseeb099/relvonix-platform`.
