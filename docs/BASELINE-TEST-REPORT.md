# Relvo CRM — Baseline Test Report

> Status: Draft evidence, 2026-12-30. Only results actually executed are listed.
> Commit under test: `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` (tag `twenty/v2.76.0`), detached HEAD, no tracked-file changes.
> Toolchain: Node v26.15.1, Yarn 4.18.1, Docker 26.1.5, PostgreSQL 16.16 (container), Redis 8.12.2 (container).
> Raw logs are retained with the Day 2 working files and are not committed (one `<label>.log` per command, summary in `results.tsv`).

## Results

| Check | Command | Exit | Result | Wall time |
| --- | --- | ---: | --- | ---: |
| Install | `yarn install --immutable` | 0 | Done with warnings (peer range warnings YN0060, build scripts disabled YN0004) | 88 s |
| DB init + migrations + seed | `npx nx database:reset twenty-server` | 0 | Successfully ran; 182 legacy migrations executed | 165 s |
| Lint shared | `npx nx lint twenty-shared` | 0 | 0 warnings, 0 errors | 3 s |
| Lint server | `npx nx lint twenty-server` | 0 | 24 warnings, 0 errors; formatting OK | 31 s |
| Lint front | `npx nx lint twenty-front` | 0 | 33 warnings, 0 errors; formatting OK | 34 s |
| Typecheck shared | `npx nx typecheck twenty-shared` | 0 | Passed | 2 s |
| Typecheck server | `npx nx typecheck twenty-server` | 0 | Passed | 37 s |
| Typecheck front | `npx nx typecheck twenty-front` | 0 | Passed | 29 s |
| Unit shared | `npx nx test twenty-shared` | 0 | Suites 442/442 passed; Tests 4360/4360 passed | 18 s |
| Unit server | `npx nx test twenty-server` | **1** | Suites: 1 failed, 4 skipped, 2424 passed, 2429 total; Tests: **2 failed**, 15 skipped, 17273 passed, 17290 total; Snapshots 134/134 | 251 s |
| Unit front | `npx nx test twenty-front` | 0 | Suites 2095/2095 passed; Tests 11367/11367 passed | 316 s |
| Server health | `curl http://localhost:3000/healthz` | 0 | HTTP 200, `{"status":"ok",...}` | — |
| Front health | `curl http://localhost:3001/` | 0 | HTTP 200, title "Twenty" | — |

Totals for unit tests: 33,000 passed, 2 failed, 15 skipped.

## The two failing server tests

File: `packages/twenty-server/src/engine/core-modules/file-storage/drivers/__tests__/local.driver.spec.ts`, `describe('move')`:
- "should refuse to move an object that changed since it was inspected"
- "should leave the source in place when the precondition fails"

Both failed with "Received promise resolved instead of rejected": the move went ahead although the file had been overwritten after inspection.

Cause (investigated, not fixed): `LocalDriver` identifies a file by `buildStatChecksum = ino-size-mtimeMs`. The tests overwrite `file.txt` with content of the same length, keeping inode and size, so detection depends on `mtimeMs` changing. On this box the clock behind file timestamps advances in coarse steps: a local timestamp-resolution probe found 191/200 (in the system temporary directory) and 189/200 (in the checkout's working filesystem) rapid overwrite pairs with identical inode, size and mtimeMs. Re-running just this spec file three times gave 2, 2 and 1 failures, so it is timing-dependent. This looks like an environment/timestamp-resolution issue rather than a Relvo change; the source tree is unmodified. It may also be a real weakness in the checksum (same-size overwrite within one timestamp tick is undetected), which is worth raising upstream or handling in Relvo later. No source change was made.

## Not run (and why)

- Integration tests (`npx nx test:integration twenty-server`): not in the D02 baseline list given for this run.
- Browser E2E (`twenty-e2e-testing`): excluded by instruction.
- Production builds of server/front as separate checks: not requested; builds ran as dependencies of database reset and start.
- Worker process (`npx nx worker twenty-server`): not started; health checks covered server and front.
- The 4 skipped server suites / 15 skipped tests are skipped by upstream Jest configuration, not by us.

## Secrets check

- `.env` files were created from `.env.example` with a locally generated `APP_SECRET`; both are git-ignored.
- `git status --short` in the clone shows no modified or untracked, non-ignored files.
- Nothing had been committed or pushed by the Day 2 environment run itself.
