# CI/CD

> **Status:** Draft, 30 Dec 2026. The Relvo CI workflow is written and checked with actionlint, but it has **never run on GitHub**, because GitHub Actions is disabled on this fork by the owner's decision. GitHub Actions stays disabled until the user (the repository owner) approves enabling it. Nothing in this document has been applied to repository settings.
>
> Related task: [D21 · Production infrastructure and hardening](https://app.notion.com/p/444dd43e0a9d812f818fedab655d6b09).

## 1. Current state

| Item | State |
| --- | --- |
| GitHub Actions on `haseeb099/Relvonix` | Disabled (`enabled: false`, checked through the GitHub API on 30 Dec 2026) |
| Inherited upstream workflow files | 60 files in `.github/workflows/`, unchanged |
| Relvo check-only upstream sync | `.github/workflows/upstream-sync.yml` (added by Relvo; does not run while Actions is disabled) |
| Relvo CI | `.github/workflows/relvo-ci.yml` (added by this change; does not run while Actions is disabled) |
| Required status checks in branch protection | None on `develop` or `main` |
| Checks today | Run locally and recorded in pull requests and [QA-REPORT.md](QA-REPORT.md) |

## 2. Relvo CI workflow

File: [`.github/workflows/relvo-ci.yml`](../.github/workflows/relvo-ci.yml).

| Property | Design |
| --- | --- |
| Trigger | `pull_request` targeting `develop` or `main` |
| Permissions | `permissions: contents: read` at workflow level; checkouts use `persist-credentials: false` |
| Secrets | None |
| Pinned actions | `actions/checkout` v7.0.1 `3d3c42e5aac5ba805825da76410c181273ba90b1`; `actions/setup-node` v7.2.0 `8fccf151e3ba8038c300f83b40c8fd1e94f9c5ce`. Both SHAs were checked against the tag through the GitHub API on 30 Dec 2026 |
| Concurrency | `relvo-ci-<PR number>`, `cancel-in-progress: true`, so a newer push cancels the older run |
| Toolchain | Node.js 26.15.1, Corepack, Yarn 4.18.1 (pinned by `packageManager` and `.yarnrc.yml` `yarnPath`), `yarn install --immutable` |

Jobs:

| Job (check name) | What it does |
| --- | --- |
| `Detect changed areas` | Compares the pull request base and head. If every changed file is Markdown, under `docs/`, or an image, it marks the change as documentation-only |
| `Relvo docs link check` | Light job. Runs `python3 scripts/ci/check-doc-links.py`, which checks relative links in `docs/**/*.md` and the Relvo root documents (`AGENTS.md`, `CHANGELOG.md`, `PLAN.md`, `NOTICE.md`, `SECURITY.md`, `CONTRIBUTING.md`, `THIRD-PARTY-NOTICES.md`). No Node install, no secrets |
| `Relvo lint, typecheck and unit tests` | Runs only when code or configuration changed. Installs dependencies, then runs `nx affected` for `lint`, `typecheck` and `test` limited to `twenty-shared`, `twenty-front`, `twenty-server` and `twenty-emails`, against the pull request base SHA. `twenty-emails` has no unit test target, so `test` runs for the other three |
| `Relvo CI result` | Always runs. Passes only if change detection and the docs link check succeeded and, when code changed, the code job succeeded. A code job skipped because the change is documentation-only counts as acceptable |

Why the result job exists: a skipped job can leave a required status check waiting. Requiring only `Relvo CI result` gives branch protection one check that always reports.

Not covered by this workflow: server integration tests, browser E2E, production builds, dependency vulnerability scanning, and the private `Relvo-Platform` repository. These remain local or later CI work.

### 2.1 Local validation (30 Dec 2026)

See [QA-REPORT.md §3.4](QA-REPORT.md) for the recorded results of actionlint and of the local dry run, including the checks that did not complete.

## 3. Inherited upstream workflows

The fork inherited 60 workflow files from `twentyhq/twenty` ([KNOWN-ISSUES.md KI-002](KNOWN-ISSUES.md)). If Actions were enabled with these files active, upstream automation could run in the Relvo fork, including deployment, publishing, scheduled syncs and bots. Several use `pull_request_target` or `workflow_run`, which run with a write-capable token.

| Group | Files | Trigger (from the file) |
| --- | --- | --- |
| Deployment | `cd-deploy-main.yaml`, `cd-deploy-tag.yaml`, `cd-storybook-ui.yaml` | `push` to `main` or tags such as `twenty/v*` |
| Publishing | `publish-npm-packages.yaml` | `push` |
| Privileged PR automation | `ci-sensitive-paths-approval.yaml`, `ci-utils.yaml`, `external-contributor-pr-auto-draft.yaml`, `pr-review-dispatch.yaml`, `preview-env-dispatch.yaml` | `pull_request_target` (some also `workflow_run`, `merge_group`) |
| Post-CI automation | `post-ci-comments.yaml`, `visual-regression-dispatch.yaml` | `workflow_run` |
| Review events | `pr-review-relay.yaml` | `pull_request_review` |
| Scheduled jobs | `ci-ai-catalog-sync.yaml`, `ci-dpa-subprocessors-sync.yaml`, `ci-mcp-catalog-sync.yaml`, `ci-server-integration-test-timings.yaml`, `docs-i18n-pull.yaml`, `i18n-pull.yaml`, `website-i18n-pull.yaml` | `schedule` (some also `workflow_dispatch`) |
| Translation pushes | `docs-i18n-push.yaml`, `i18n-push.yaml`, `website-i18n-push.yaml` | `push` to `main` |
| Upstream pull request CI | `ci-agent-skills.yaml`, `ci-agent-skills-drift.yaml`, `ci-app-docs-drift.yaml`, `ci-blocked-contributors.yaml`, `ci-breaking-changes.yaml`, `ci-cli.yaml`, `ci-client-sdk.yaml`, `ci-companion.yaml`, `ci-docs.yaml`, `ci-e2e-main.yaml`, `ci-emails.yaml`, `ci-example-app-hello-world.yaml`, `ci-example-app-postcard.yaml`, `ci-front.yaml`, `ci-front-component-renderer.yaml`, `ci-knip.yaml`, `ci-sdk.yaml`, `ci-server.yaml`, `ci-shared.yaml`, `ci-test-docker-compose.yaml`, `ci-twenty-apps.yaml`, `ci-ui.yaml`, `ci-utils-test.yaml`, `ci-website.yaml`, `ci-zapier.yaml`, `app-prod-parity-e2e-dispatch.yaml`, `website-preview-dispatch.yaml`, `ci-merge-queue.yaml` | `pull_request`, mostly limited to `main` and `v[0-9]+.[0-9]+`; some also `merge_group` |
| Push CI | `ci-main.yaml` | `push` to `main` |
| Manual only | `ci-release-create.yaml` | `workflow_dispatch` |
| Reusable only | `changed-files.yaml`, `ci-cache-warm.yaml`, `ci-cross-version-upgrade.yaml`, `ci-front-storybook-test.yaml`, `ci-pick-runner.yaml`, `ci-server-integration-test.yaml`, `discover-apps.yaml`, `open-pull-request.yaml` | `workflow_call` only; they run only when another workflow calls them |

Most upstream pull request workflows only target `main` or version branches, but pushes to `main`, tags, schedules and `pull_request_target` events would still start upstream jobs. Do not rely on branch filters alone.

### 3.1 Recommended: disable each inherited workflow through the GitHub API

This keeps the upstream files byte-identical, so later upstream syncs do not conflict. Disabling a workflow is a repository setting, not a file change.

Proposed steps (not executed; each needs the owner's approval because they change Actions settings):

1. Keep Actions disabled while preparing.
2. List workflow IDs: `gh api repos/haseeb099/Relvonix/actions/workflows --paginate --jq '.workflows[] | [.id, .path, .state] | @tsv'`. This may return nothing useful while Actions is disabled; if so, list them right after step 4 and disable immediately, before any pull request or push happens.
3. For each of the 60 inherited files: `gh api -X PUT repos/haseeb099/Relvonix/actions/workflows/<file-name>/disable`.
4. Enable Actions only after the owner approves: `gh api -X PUT repos/haseeb099/Relvonix/actions/permissions -F enabled=true`.
5. Confirm states: every inherited workflow `disabled_manually`; `relvo-ci.yml` and, if wanted, `upstream-sync.yml` `active`.
6. Open a test pull request into `develop` and confirm only Relvo workflows ran.

Re-check after every upstream sync, because a sync can add new upstream workflow files. New files arrive enabled.

### 3.2 Alternative: path filters or file changes

Adding `paths` filters, or renaming or deleting files, would modify upstream files. That creates merge conflicts on every upstream sync and is recorded as a Relvo customization. It is not recommended. Repository-level Actions disable remains the current control.

## 4. Proposed branch protection status checks (proposal only)

No branch protection has been changed.

| Branch | Proposed required status check | Notes |
| --- | --- | --- |
| `develop` | `Relvo CI result` | Add only after Actions is enabled and the check has reported at least once on a pull request, otherwise pull requests can be blocked waiting for a check that never reports |
| `main` | `Relvo CI result` | Promotion to `main` still needs the owner's approval and the existing approving review |

Keep the other protection settings as they are: pull requests required, conversations resolved, force-pushes and deletions blocked.

## 5. Deployment

There is no deployment pipeline. Deployment plans are in [DEPLOYMENT.md](DEPLOYMENT.md) and [UPGRADE-AND-ROLLBACK.md](UPGRADE-AND-ROLLBACK.md). Production deployment needs the owner's approval.
