# ADR 0003: Dedicated per-tenant CRM instances over shared multi-workspace

- **Status:** Proposed (Draft), 30 Dec 2026 — pending independent review and owner approval
- **Date:** 30 Dec 2026
- **Related task:** [D06, design independent SaaS control plane](https://app.notion.com/p/444dd43e0a9d81a38e7bc90110b873f7)

## Context

Relvo must host multiple SME customers securely across the UK and EU while operating on Twenty `v2.76.0` without an Enterprise key.

Source-code verification of `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`) established:
1. `IS_MULTIWORKSPACE_ENABLED` defaults to `false` (`config-variables.ts:2454`), and `IS_WORKSPACE_CREATION_LIMITED_TO_SERVER_ADMINS` defaults to `true` (`config-variables.ts:573`).
2. Without a valid Enterprise key, `assertWorkspaceCountWithinLimit` (`sign-in-up.service.ts:609-627`) enforces a hard cap of `MAX_WORKSPACES_WITHOUT_ENTERPRISE_KEY = 5` workspaces per instance (`max-workspaces-without-organization-key.constant.ts:1`).
3. Custom AI provider access is capped at `MAX_SEATS_WITHOUT_ENTERPRISE_KEY = 25` distinct users **per instance** (`max-seats-without-organization-key.constant.ts:6`, `custom-ai-provider-access.service.ts`).
4. In shared multi-workspace mode, tenants share a single `core` database schema, Redis instance, Node process, and `APP_SECRET`, complicating per-tenant UK GDPR erasure, backup restore, and regional data residency.

## Options considered

1. **Option A: Shared multi-workspace on one Twenty instance.** Blocked at 5 workspaces and 25 instance-wide users without an Enterprise key; poor blast-radius isolation; difficult UK/EU residency pinning.
2. **Option B: Dedicated per-tenant CRM instances (Recommended).** Each tenant gets an isolated Twenty container pair (`twenty-server` + `twenty-worker`) running unmodified single-workspace mode (`IS_MULTIWORKSPACE_ENABLED=false`, `IS_BILLING_ENABLED=false`, `ENTERPRISE_KEY` unset), with a dedicated PostgreSQL database and role, isolated Redis namespace/instance, scoped R2 storage prefix/token, and dedicated `APP_SECRET`, deployed in the tenant's chosen region (`uk-lon` or `eu-fra`).
3. **Option C: Pooled 5-workspace shards.** Still hits the 25-seat instance cap with as few as 3 Professional tenants, shares failure blast radius across 5 customers, and adds sharding complexity without providing true tenant isolation.

## Decision

Adopt **Option B: Dedicated per-tenant CRM instances**, orchestrated by the independent SaaS control plane (`relvonix-platform`). See [TENANCY.md](../TENANCY.md) for the full isolation, provisioning, backup, and UK GDPR/EU data residency design.

## Consequences and trade-offs

- **Positive:** Genuine customer data isolation; native UK/EU regional pinning; clean per-tenant backup/restore and GDPR Art. 17 cryptographic erasure; canary upstream upgrades; designed to use Twenty's free self-hosted edition without patching any Enterprise checks (pending legal review).
- **Negative:** Higher baseline RAM/CPU cost per tenant than shared multi-workspace; requires automated container orchestration and per-tenant health monitoring.
- **Action item:** Benchmark actual RAM/CPU footprint of Twenty `v2.76.0` server + worker during D07–D10 to confirm Starter (£29/month) unit economics before commercial launch.
