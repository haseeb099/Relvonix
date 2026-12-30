# Infrastructure

> **Status:** Draft proposal, 30 Dec 2026. No infrastructure has been provisioned. Sizing is a proposal until the per-tenant benchmark (pending) reports measured numbers.
>
> Related task: [D21 · Production infrastructure and hardening](https://app.notion.com/p/444dd43e0a9d812f818fedab655d6b09).

## 1. Layout (proposed)

One UK pilot host (or a small pair) runs:

- Reverse proxy / edge.
- Control plane services from the private `Relvo-Platform` repository.
- PostgreSQL 16, with one database and role per tenant, plus the control-plane database kept separate.
- Redis 8 with per-tenant ACL users and key prefixes.
- One `twenty-server` and one `twenty-worker` container per tenant, with memory and CPU limits.

Cloudflare provides DNS, proxying and TLS at the edge. Cloudflare R2 holds one bucket per tenant plus a separate backup bucket. See [TENANCY.md §3](TENANCY.md).

## 2. Proposed small pilot server sizing

These figures are **placeholders for planning**, not measurements.

| Resource | Proposed pilot host | Reason |
| --- | --- | --- |
| vCPU | 4 | Headroom for several tenant server/worker pairs and PostgreSQL |
| RAM | 8–16 GB | Twenty server and worker are Node.js processes; per-tenant footprint to be measured |
| Disk | 80–160 GB NVMe | Databases, images, local backup staging |
| OS | Ubuntu 24.04 LTS or Debian 12 | Docker Engine, unattended security updates |
| Location | United Kingdom | UK pilot data residency target |

Capacity estimate method, to be filled from the benchmark:

`tenants_max = floor((RAM_total - RAM_os_db_redis_proxy) / RAM_per_tenant_pair)`

The per-tenant benchmark of Twenty `v2.76.0` server and worker (idle and active RAM/CPU) is **pending** from the tenant deployment work on a separate branch. Until it reports, no claim is made that the £29 Starter price covers a dedicated instance ([SAAS-ARCHITECTURE.md R-02](SAAS-ARCHITECTURE.md)).

Per-tenant container limits should be set from the benchmark, with alerts before the host reaches memory pressure.

## 3. Hardening checklist (Draft, not applied)

- [ ] SSH keys only, root login disabled, non-default admin user with sudo.
- [ ] Host firewall: only 80/443 from Cloudflare ranges, SSH from admin addresses.
- [ ] Automatic security updates.
- [ ] Docker: containers run as non-root where the image allows, memory/CPU limits, no published database or Redis ports on public interfaces.
- [ ] PostgreSQL and Redis reachable only on the internal Docker network.
- [ ] Secrets in a secret store or root-only files, never in git.
- [ ] Time sync (chrony) for logs and backup timestamps.
- [ ] Off-host encrypted backups ([BACKUP-RESTORE.md](BACKUP-RESTORE.md)).
- [ ] Monitoring and alerting ([MONITORING.md](MONITORING.md)).

## 4. Data residency notes

- Cloudflare R2 has no UK-only jurisdiction; its jurisdictions are `eu`, `us` and `fedramp`. EU-jurisdiction buckets are proposed for UK pilot tenants, subject to legal review ([TENANCY.md §5](TENANCY.md)).
- Backups stored in R2 follow the same constraint.

## 5. Open items

- Provider choice and budget approval.
- Benchmark results.
- Whether staging shares the pilot host (separate compose project) or gets its own host.
