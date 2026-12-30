# Relvo CRM — Local Development Environment Setup

> Status: Draft, verified on the Relvo agent Linux box on 2026-12-30. Tested on Linux only; WSL2 and macOS have not been verified.
> Source: twentyhq/twenty tag `twenty/v2.76.0`, commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`.
> Evidence logs are retained with the Day 2 working files and are not committed.

## 1. Machine

| Item | Value |
| --- | --- |
| OS | Debian GNU/Linux 13 (trixie), x86_64, 8 vCPU, 15 GB RAM, no swap |
| Init | PID 1 is `tini` (no systemd). Package post-install scripts cannot start services (`policy-rc.d` denies start). |
| Privileges | The local user has passwordless `sudo`. |
| Repo | A local clone of upstream, detached at `twenty/v2.76.0` (`eebb068...`), remote `origin` = twentyhq/twenty |

## 2. Toolchain (verified versions)

| Tool | Required by pinned tag | Installed | How |
| --- | --- | --- | --- |
| Node.js | 26.15.1 (`.nvmrc`), `^26.5.1` (engines) | **v26.15.1** | nvm v0.40.3 in `~/.nvm`, `nvm alias default 26.15.1` |
| Corepack | Node 26 no longer bundles Corepack (upstream docs) | **0.37.0** | `npm install -g corepack@latest` |
| Yarn | yarn@4.18.1 (`packageManager`) | **4.18.1** | `corepack enable`, pinned by `.yarnrc.yml` `yarnPath` |
| Docker Engine | for `docker-compose.dev.yml` | **26.1.5** (Debian `docker.io`) | daemon started manually with `sudo dockerd` (no systemd) |
| Docker Compose | v2 | **2.26.1** (Debian `docker-compose`) | apt |
| PostgreSQL | `postgres:16` | **16.16** in container `twenty-dev-db-1` | `docker compose -f docker-compose.dev.yml up -d` |
| Redis | `redis:8`, `--maxmemory-policy noeviction` | **8.12.2**, policy `noeviction` | same compose file |

Notes:
- nvm refuses to work while `NPM_CONFIG_PREFIX=/home/<user>/.local` is set. Run `unset NPM_CONFIG_PREFIX` before `nvm use`.
- Corepack could not write `/usr/local/share/corepack`; set `COREPACK_HOME=$HOME/.cache/corepack`.
- The system Node `/usr/local/bin/node` is still v24.24.0. Shells must load nvm first:
  ```bash
  unset NPM_CONFIG_PREFIX
  export NVM_DIR="$HOME/.nvm" COREPACK_HOME="$HOME/.cache/corepack"
  . "$NVM_DIR/nvm.sh" && nvm use   # reads .nvmrc -> 26.15.1
  ```
- Docker works on this machine, so the native fallback (PostgreSQL 16 from PGDG, Redis 8.0.2 from Debian) was **not** needed for running the stack. Those native packages were installed while checking feasibility and are left installed but not running.

## 3. Start services

```bash
sudo dockerd > /tmp/dockerd.log 2>&1 &        # only if the daemon is not running (no systemd here)
cd packages/twenty-docker
sudo docker compose -f docker-compose.dev.yml up -d
sudo docker compose -f docker-compose.dev.yml ps   # db and redis should be (healthy)
```
Image digests pulled on 2026-12-30:
- `postgres:16` `sha256:8c56a5f8982cf54400049fdfa1887ac6c3894f9a3c2e1c96646a69a7b9751084`
- `redis:8` `sha256:1a83f8503a70bf0197c8a1dbf96a12ade5954714e9170955cc6e9159431b7a71`

The compose file uses the local-only development credentials `postgres/postgres` from upstream. They are not production secrets.

## 4. Environment files (no real secrets)

Following `packages/twenty-docs/developers/contribute/capabilities/local-setup.mdx`:
```bash
cp ./packages/twenty-front/.env.example ./packages/twenty-front/.env
cp ./packages/twenty-server/.env.example ./packages/twenty-server/.env
# replace APP_SECRET=replace_me_with_a_random_string with a locally generated value:
openssl rand -hex 32   # paste into APP_SECRET; never commit it
```
Both `.env` files are ignored by git (`.gitignore`: `**/**/.env`). `git status` shows no tracked changes after setup. No Enterprise key was set.

## 5. Install and initialise

```bash
yarn install --immutable          # exit 0, 88 s wall clock; "Done with warnings in 1m 27s"
npx nx database:reset twenty-server   # exit 0, 165 s; builds, creates schema, runs 182 legacy migrations + upgrade commands, seeds dev workspace
```
`yarn install` reports "build scripts disabled" for native packages because upstream sets `enableScripts: false` in `.yarnrc.yml`. `bcrypt` and `@swc/core` still load correctly (checked with `require()`).

## 6. Run

```bash
npx nx start twenty-server    # http://localhost:3000
npx nx start twenty-front     # http://localhost:3001 (Vite)
npx nx worker twenty-server   # background worker (not started in D02)
```
Health checks recorded in D02:
- `curl http://localhost:3000/healthz` -> HTTP 200 `{"status":"ok","info":{},"error":{},"details":{}}`
- `curl http://localhost:3001/` -> HTTP 200, HTML with `<title>Twenty</title>`; `/src/index.tsx` -> HTTP 200
- `POST /metadata {"query":"{ __typename }"}` -> HTTP 200 `{"data":{"__typename":"Query"}}`

## 7. Known environment issues

- `npx nx test twenty-server`: 2 tests in `local.driver.spec.ts` fail on this machine because file modification times have coarse resolution (about 1 ms steps; ~190 of 200 rapid overwrite pairs got identical `mtimeMs`). The driver's checksum is `ino-size-mtimeMs`, so overwriting a file with same-length content can look unchanged. See [BASELINE-TEST-REPORT.md](BASELINE-TEST-REPORT.md) and [KNOWN-ISSUES.md](KNOWN-ISSUES.md).
- Docker daemon and containers do not restart automatically after a box restart (no systemd). Start them manually as above.
