# Deployment

> **Status:** Draft plan, 30 Dec 2026. **No environment has been deployed.** No staging or production server, DNS record, TLS certificate or R2 bucket exists for Relvo. This document does not claim deployment readiness.
>
> Related task: [D21 · Production infrastructure and hardening](https://app.notion.com/p/444dd43e0a9d812f818fedab655d6b09). Design: [SAAS-ARCHITECTURE.md](SAAS-ARCHITECTURE.md), [TENANCY.md](TENANCY.md).

## 1. Components

| Component | Source | Notes |
| --- | --- | --- |
| Tenant CRM: `twenty-server` + `twenty-worker` | This repository, Twenty `v2.76.0` plus Relvo branding | One pair per tenant, pinned image digest, never `:latest` |
| Tenant database | PostgreSQL 16 | Dedicated database `relvo_t_<id>` and role `role_t_<id>` |
| Tenant queues/cache | Redis 8 | Dedicated ACL user and key prefix, or dedicated container |
| Tenant files | Cloudflare R2, S3-compatible | Dedicated bucket per tenant (`STORAGE_TYPE=S_3`) |
| Control plane (signup, billing, entitlements, admin, provisioning) | Private repository `haseeb099/Relvo-Platform` | Proprietary; never committed here |
| Edge | Reverse proxy (Caddy, Traefik or Nginx) behind Cloudflare | TLS, host routing, suspension gate |
| Per-tenant compose and provisioning scripts | `deploy/tenant/` | **Pending**: being built on a separate branch, not in this PR |

## 2. Environments (proposed)

| Environment | Purpose | Where | Data | State |
| --- | --- | --- | --- | --- |
| dev | Developer machines | Local Docker (PostgreSQL 16, Redis 8) | Synthetic | Verified locally for Day 2, see [ENVIRONMENT-SETUP.md](ENVIRONMENT-SETUP.md) |
| test | Automated lint, typecheck, unit and integration tests | Local or CI | Synthetic | Baseline run locally; GitHub Actions is disabled on the fork |
| staging | Production-like rehearsal: deploy, upgrade, rollback, restore, tenant provisioning | Separate host or separate compose project, separate secrets and buckets | Synthetic only | Not provisioned |
| prod | Pilot customers | UK host, pending provider approval | Customer data | Not provisioned |

Rules:
- Staging and prod never share databases, Redis, buckets, secrets or encryption keys.
- Staging uses Stripe test mode and separate email sending credentials.
- Production deployment needs explicit owner approval ([AGENTS.md §5](../AGENTS.md)).
- Every deployment records the git SHA and image digest.

## 3. Tenant deployment outline (Draft)

1. Build or pull the Relvo image for the release SHA and record its digest.
2. Create the tenant database and role, the Redis ACL user, the R2 bucket and scoped token, and per-tenant secrets (`APP_SECRET`, `ENCRYPTION_KEY`, DB password).
3. Start `twenty-server` with the mandatory baseline from [TENANCY.md §3.1](TENANCY.md): `IS_MULTIWORKSPACE_ENABLED=false`, `IS_BILLING_ENABLED=false`, `ENTERPRISE_KEY` unset, unique `APP_SECRET`, tenant-only `PG_DATABASE_URL`.
4. The upstream container entrypoint (`packages/twenty-docker/twenty/entrypoint.sh`) initialises an empty database, runs `upgrade` and registers cron jobs. The worker runs with `DISABLE_DB_MIGRATIONS=true` and `DISABLE_CRON_JOBS_REGISTRATION=true`, as in the upstream compose file.
5. Wait for `GET /healthz` to return HTTP 200 (see [MONITORING.md](MONITORING.md)).
6. Add the reverse-proxy route for `<slug>.relvonix.com`.
7. Take a first backup ([BACKUP-RESTORE.md](BACKUP-RESTORE.md)).

The concrete compose file and scripts are **pending** in `deploy/tenant/`.

## 4. TLS and DNS through Cloudflare (plan only)

No DNS change has been made or is authorised by this document. Live DNS changes need owner approval.

Proposed:
- Nameservers for `relvonix.com` on Cloudflare. Domain topology as in [SAAS-ARCHITECTURE.md §2.2](SAAS-ARCHITECTURE.md): `app`, `admin`, `api`, `<tenant-slug>.relvonix.com`, `status`.
- Proxied records (orange cloud) to the pilot host. Wildcard `*.relvonix.com` for tenant subdomains, with reserved names blocked at provisioning.
- SSL/TLS mode **Full (strict)**: origin presents a certificate Cloudflare trusts, for example a Cloudflare Origin CA certificate installed on the reverse proxy. Never use "Flexible".
- Minimum TLS 1.2, TLS 1.3 enabled, HSTS only after HTTPS is confirmed stable.
- `admin.relvonix.com` restricted with Cloudflare Access or an IP allow-list, plus MFA in the control plane.
- Origin firewall allows only Cloudflare IP ranges on 80/443; SSH by key only, no password login.
- Email DNS (SPF, DKIM, DMARC) for `relvonix.com` sending through the chosen provider, set up separately.

Verification once approved: `dig` for records, `curl -vI https://<host>/healthz` for certificate chain and status, and an SSL Labs or equivalent check.

## 5. Pre-deployment checks (Draft)

- [ ] Release SHA reviewed and merged through a PR; independent review recorded.
- [ ] Image digest recorded.
- [ ] Secrets present in the secret store, none in git or images.
- [ ] Backup taken and restore-tested for any existing tenant.
- [ ] Staging deployment of the same digest passed smoke checks.
- [ ] Rollback plan written ([UPGRADE-AND-ROLLBACK.md](UPGRADE-AND-ROLLBACK.md)).
- [ ] Owner approval for production.

## 6. Open items

- `deploy/tenant/` pending.
- Hosting provider and budget pending owner approval (SAAS-ARCHITECTURE.md Q-02).
- Tenant resource benchmark pending; see [INFRASTRUCTURE.md](INFRASTRUCTURE.md).
- [docs/CI-CD.md](CI-CD.md), listed in the D21 documentation gate, exists as a draft. GitHub Actions remains disabled until the user approves enabling it.
