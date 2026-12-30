# Monitoring

> **Status:** Draft proposal, 30 Dec 2026. No monitoring is deployed. Better Stack is available to the owner and is described here only as a **proposal**.
>
> Related task: [D21 · Production infrastructure and hardening](https://app.notion.com/p/444dd43e0a9d812f818fedab655d6b09).

## 1. Health endpoints

Twenty `v2.76.0` exposes `GET /healthz`:

- Defined in `packages/twenty-server/src/engine/core-modules/health/controllers/health.controller.ts`; `ApiPath.Health = 'healthz'` in `packages/twenty-shared/src/types/ApiPath.ts`.
- Public endpoint (`PublicEndpointGuard`), implemented with NestJS Terminus `health.check([])` with **no indicators**. It shows that the server process responds; it does **not** check PostgreSQL, Redis or storage.
- Day 2 baseline: HTTP 200 with `{"status":"ok",...}` ([BASELINE-TEST-REPORT.md](BASELINE-TEST-REPORT.md)).
- The upstream compose file uses `curl --fail http://localhost:3000/healthz` as the server health check.

The `twenty-worker` has no HTTP health endpoint in the upstream compose file. Monitor it by container state, restart count and queue activity.

Because `/healthz` is shallow, add dependency checks from the host or monitoring agent:

| Check | Command (Draft) | Healthy |
| --- | --- | --- |
| Tenant server | `curl -fsS https://<slug>.relvonix.com/healthz` | HTTP 200 and `status: ok` |
| Tenant database | `pg_isready -h <db-host>` and `psql -d relvo_t_<id> -Atc 'select 1'` | exit 0 |
| Redis | `redis-cli -h <redis-host> --user <user> ping` (supply the password outside the command line) | `PONG` |
| Worker | `docker inspect -f '{{.State.Status}} {{.RestartCount}}' <worker>` | running, restart count stable |
| Disk | `df -h` | below 80% used |
| Backup freshness | newest `<tenant>-*.dump.gpg` younger than 26 h | yes |
| TLS certificate | `curl -vI https://<host>/` | valid, more than 14 days left |

## 2. What to monitor (from the pilot gate)

The pilot gate asks for monitoring of uptime, queue, storage, DB and errors.

| Area | Signal | Proposed alert |
| --- | --- | --- |
| Uptime | External HTTPS check per tenant and control plane | 2 consecutive failures |
| Queue | BullMQ waiting/failed job counts in Redis | Failed jobs growing, or oldest waiting job older than 15 min |
| Storage | R2 bucket size and errors in server logs | Upload/download errors, unexpected growth |
| Database | Connections, size, slow queries, replication if added | Connections above 80% of max, disk above 80% |
| Errors | Server and worker logs, optional `SENTRY_DSN` (supported by Twenty config) | New error spike |
| Host | CPU, RAM, disk, OOM kills | RAM above 85%, any OOM kill |
| Backups | Backup job exit code and age | Any failure or stale backup |
| Certificates | Expiry | Under 14 days |

## 3. Better Stack (proposal)

- Uptime monitors for each public hostname, checking `/healthz` for tenant CRMs.
- Heartbeats for scheduled jobs such as nightly backups.
- Log collection from host and containers, with retention agreed.
- Status page at `status.relvonix.com` ([SAAS-ARCHITECTURE.md §2.2](SAAS-ARCHITECTURE.md)).
- On-call and incident notifications.

No Better Stack monitor has been created. Creating monitors or paid plans needs owner approval. Better Stack would become a subprocessor and belongs on the subprocessor list.

## 4. Open items

- Deploy monitoring in staging first.
- Decide log retention and personal-data handling in logs.
- Define alert recipients and response times ([runbooks/INCIDENT-RESPONSE.md](runbooks/INCIDENT-RESPONSE.md)).
