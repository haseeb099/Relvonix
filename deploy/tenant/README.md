# Relvo CRM — Per-Tenant Deployment Template

Dedicated per-tenant Twenty `v2.76.0` runtime template implementing [ADR 0003](../../docs/adr/0003-dedicated-per-tenant-crm-instances.md) and [docs/TENANCY.md](../../docs/TENANCY.md).

## Files

| File | Purpose |
| --- | --- |
| `docker-compose.shared-infra.yml` | Shared regional cell PostgreSQL 16 + Redis 8 (Pilot/Starter packing mode). |
| `docker-compose.yml` | Per-tenant `twenty-server` + `twenty-worker` containers pinned to `twentycrm/twenty:v2.76.0`. |
| `.env.template` | Documented environment template (`IS_MULTIWORKSPACE_ENABLED=false`, `IS_BILLING_ENABLED=false`, `ENTERPRISE_KEY` unset). |
| `provision-tenant.sh` | Idempotently creates the tenant's isolated PG DB/role, unique secrets, starts containers, and waits for `/healthz`. |
| `bootstrap-tenant.sh` | Non-interactively creates and activates the first workspace and admin user via Twenty's published GraphQL API, and revokes auto-granted server-admin flags on customer users. |
| `lib-tenant-slug.sh` | Shared strict slug validation (lowercase DNS label, 3-32 chars, reserved names rejected) sourced by the provision, bootstrap and destroy scripts. |
| `destroy-tenant.sh` | Guarded teardown (`--confirm-destroy=<slug>`) removing containers, volumes, DB, role, Redis DB, and runtime env. |

## Quickstart (Local Sandbox)

```bash
# 1. Provision a tenant (loopback-only)
./deploy/tenant/provision-tenant.sh acme-demo --port 18101 --redis-db 1

# 2. Bootstrap the initial workspace and admin user non-interactively
# The admin password is read from stdin or RELVO_BOOTSTRAP_PASSWORD, never from argv.
printf '%s' "$ACME_ADMIN_PASSWORD" | ./deploy/tenant/bootstrap-tenant.sh acme-demo \
  --email owner@acme-demo.example \
  --password-stdin \
  --name 'Acme Demo Ltd'

# 3. Tear down when finished (guard required)
./deploy/tenant/destroy-tenant.sh acme-demo --confirm-destroy=acme-demo
```

For full architecture, isolation guarantees, benchmark results, and unit-economics analysis, see [docs/TENANT-PROVISIONING.md](../../docs/TENANT-PROVISIONING.md).
