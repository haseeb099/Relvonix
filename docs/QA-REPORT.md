# QA report

> **Status:** Draft, 30 Dec 2026. This report lists only results that were actually run and recorded. Areas without evidence are marked **Not tested**. It is not a release approval.
>
> Related tasks: [D25 · Pilot release decision & customer onboarding](https://app.notion.com/p/444dd43e0a9d81798d4ef1164ab17e39), [D21 · Production infrastructure and hardening](https://app.notion.com/p/444dd43e0a9d812f818fedab655d6b09).

## 1. Template for a QA run

Copy this section for each release candidate or QA cycle.

| Field | Value |
| --- | --- |
| QA cycle / release candidate | |
| Commit SHA under test | |
| Branch | |
| Date (Europe/London) | |
| Environment | OS, Node, Yarn, PostgreSQL, Redis, browser |
| Tester | |
| Independent reviewer | |

| Area | Check | Command or method | Result (pass / fail / not tested) | Evidence |
| --- | --- | --- | --- | --- |
| Install | Immutable install | `yarn install --immutable` | | |
| Static checks | Lint, typecheck | `nx lint`, `nx typecheck` | | |
| Unit tests | Shared, server, front | `nx test <project>` | | |
| Integration tests | Server | `nx test:integration twenty-server` | | |
| Browser E2E | Core flows | `twenty-e2e-testing` | | |
| Builds | Front, server, emails | `nx build <project>` | | |
| Documentation | Relative links | `python3 scripts/ci/check-doc-links.py` | | |
| Security | Auth, sessions, permissions | D22 test plan | | |
| Tenant isolation | Cross-tenant negative tests | [TENANCY.md §6](TENANCY.md) | | |
| Billing | Stripe test mode | [BILLING.md §6](BILLING.md) | | |
| Backup and restore | Tenant database | [BACKUP-RESTORE.md](BACKUP-RESTORE.md) | | |
| Upgrade and rollback | Rehearsal | [UPGRADE-AND-ROLLBACK.md](UPGRADE-AND-ROLLBACK.md) | | |

Skipped tests, known failures and their causes must be listed. Never record a result that was not run.

## 2. Current status summary

| Area | Status | Evidence |
| --- | --- | --- |
| Baseline lint, typecheck, unit tests on pinned `twenty/v2.76.0` | Passed, except 2 timing-dependent server unit tests | [BASELINE-TEST-REPORT.md](BASELINE-TEST-REPORT.md), commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` |
| Local environment and health checks | Passed locally | [ENVIRONMENT-SETUP.md](ENVIRONMENT-SETUP.md) |
| Rebrand checks | Targeted checks passed on the rebrand branch; not merged into `develop` | [Relvonix PR #4](https://github.com/haseeb099/Relvonix/pull/4), open at the time of writing |
| Backup and restore rehearsal | Passed locally with synthetic data | [BACKUP-RESTORE.md §3](BACKUP-RESTORE.md) |
| Relvo CI workflow | Written and linted; never run on GitHub | [CI-CD.md](CI-CD.md) |
| Integration tests, browser E2E | **Not tested** | [KNOWN-ISSUES.md KI-008](KNOWN-ISSUES.md) |
| Security, permissions, tenant isolation | **Not tested** | [COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md) items 9 and 10 |
| Billing end to end | **Not tested** | [COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md) item 12 |
| Staging deployment, monitoring, upgrade and rollback rehearsal | **Not tested**; nothing deployed | [DEPLOYMENT.md](DEPLOYMENT.md) |

## 3. Evidence detail

> Sections 3.1 to 3.3 summarise earlier, separate work. They were not rerun for this change; the linked source reports and pull requests are the records for those results. Section 3.4 contains the checks recorded for this change.

### 3.1 Baseline on `twenty/v2.76.0` (Day 2)

Commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`, Node 26.15.1, Yarn 4.18.1, PostgreSQL 16.16, Redis 8.12.2.

| Check | Result |
| --- | --- |
| `yarn install --immutable` | Passed |
| `nx database:reset twenty-server` | Passed, 182 legacy migrations |
| Lint `twenty-shared`, `twenty-server`, `twenty-front` | Passed, 0 errors |
| Typecheck `twenty-shared`, `twenty-server`, `twenty-front` | Passed |
| Unit `twenty-shared` | 4,360 of 4,360 passed |
| Unit `twenty-server` | 17,273 passed, **2 failed**, 15 skipped |
| Unit `twenty-front` | 11,367 of 11,367 passed |
| Server `/healthz` and front `/` | HTTP 200 |

The 2 failures are in `local.driver.spec.ts` and depend on file timestamp resolution on the test machine ([KI-009](KNOWN-ISSUES.md)). They were not fixed.

### 3.2 Rebrand checks (branch `feature/relvo-branding`, PR #4)

Recorded by the rebranding work on 30 Dec 2026 against application code at `78952ebe86`:

| Check | Result |
| --- | --- |
| `yarn install --immutable` | Passed |
| `nx lint twenty-front`, `nx typecheck twenty-front` | Passed |
| Targeted unit tests (front, shared `BrandConfig`, server getting-started) | 403 passed, 0 failed |
| Lint and format of changed server files | Passed |
| `nx build twenty-front`, `nx build twenty-server`, `nx build twenty-emails` | Passed |
| Local browser check of the login page | Relvo logo, favicon and "Built on Twenty (AGPLv3)" link shown; server health HTTP 200 |

Not run there: full unit suites, integration tests, full browser E2E, staging email delivery. These results are on the open PR #4 branch and are not part of `develop` until it is merged.

### 3.3 Backup and restore rehearsal (PR #3, merged)

Local rehearsal with synthetic data in PostgreSQL 16.16: encrypted backup, database dropped, restore into a new database. All 6 tables matched by row count (28,650 rows) and content fingerprint. Tampered file, missing checksum, existing target database, missing key and wrong passphrase were refused. [The independent review](https://github.com/haseeb099/Relvonix/pull/3#pullrequestreview-6558558825) re-ran the checks: 29 of 29 passed after fixes. Not proven: a real Twenty tenant database, off-host or R2 copies, file storage backups.

### 3.4 CI and QA documentation checks (this change)

These local checks were run on 30 Dec 2026 (Europe/London, GMT). The initial dry run used Node 26.15.1, Corepack 0.37.0 and Yarn 4.18.1, on this branch before `develop` at `f9818c3` was merged in. Raw logs are retained outside the repository.

| Check | Observed result | Evidence log |
| --- | --- | --- |
| `actionlint .github/workflows/relvo-ci.yml` | Pass, exit 0, no output | `actionlint.log` |
| `python3 scripts/ci/check-doc-links.py` (initial) | Pass, exit 0: checked 250 relative links in 43 files; 0 broken | `docs-link-check.log` |
| `nx show projects --affected --base=origin/develop --projects=twenty-shared,twenty-front,twenty-server,twenty-emails` | Exit 0; no projects listed | `affected-projects.log` |
| `nx affected -t lint --base=origin/develop --projects=...`, docs-only changes | Exit 0; "No tasks were run" | `affected-lint-docs-only.log` |
| `nx show projects --affected --files=packages/twenty-shared/src/index.ts --projects=twenty-shared,twenty-front,twenty-server,twenty-emails` | Exit 0; listed `twenty-shared`, `twenty-front`, `twenty-server` and `twenty-emails` | `affected-projects-shared-change.log` |
| `nx show projects --affected --base=origin/develop --exclude='*,!twenty-shared,!twenty-front,!twenty-server,!twenty-emails'` | Exit 0; no projects listed. This uses the exclusion filter in the final workflow | `affected-projects-docs-only.log` |
| Affected lint for a shared-code change using `--projects` | **Incomplete.** The log lists 12 projects and shows four dependency tasks completing; it ends without a final result, and no exit code was recorded | `affected-lint.log` |
| `nx lint twenty-shared --parallel=1` | Pass, exit 0: 0 warnings and 0 errors across 2206 files; formatting check passed on 2212 files. Three dependent tasks were read from the local Nx cache | `lint-shared.log` |
| `nx lint twenty-emails --parallel=1 --skip-nx-cache` | Pass, exit 0: 0 warnings and 0 errors across 101 files; formatting check passed on 72 files; no untranslated production strings | `lint-emails.log` |
| Server lint | **Incomplete.** The log shows the three dependency tasks completing and the `twenty-server:lint` command starting; it ends without a final result, and no exit code was recorded | `lint-server.log` |

The Nx commands above were run through `corepack yarn nx`, and the exit codes were recorded in the dry run's result summary. That incomplete affected lint run listed 12 projects even though its log shows a `--projects` flag naming four; the final workflow instead uses `--exclude`.

Rerun on 30 Dec 2026 after merging `develop` at `f9818c3`:

| Check | Observed result |
| --- | --- |
| `actionlint .github/workflows/relvo-ci.yml` | Pass, exit 0, no output |
| `python3 scripts/ci/check-doc-links.py` | Pass, exit 0: checked 344 relative links in 53 files; 0 broken |
| Action pin verification through the GitHub API | The pinned commit SHAs match the `actions/checkout` v7.0.1 and `actions/setup-node` v7.2.0 tags |
| GitHub Actions repository setting through the GitHub API | Disabled (`enabled: false`) |

Not run in this dry run: typecheck, unit tests, frontend lint, the complete workflow end to end, and any run on GitHub. The workflow has not run on GitHub. GitHub Actions stays disabled until the user approves enabling it.

## 4. Open QA gaps before the pilot

- Full unit suites on the rebranded code after PR #4 merges.
- Server integration tests and browser E2E.
- Authentication, session, permission and API token tests.
- Cross-tenant isolation tests.
- Stripe test-mode billing flows.
- Staging deployment smoke tests, monitoring, upgrade and rollback rehearsal.
- Backup and restore on a real tenant database and file storage.
- CI running on GitHub, which needs the owner's approval to enable Actions.

The first-customer gate remains **NO-GO**; see [COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md).
