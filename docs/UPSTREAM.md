# Relvo CRM — Upstream Tracking (Twenty CRM)

> **Status:** Draft. Day 1 audit, updated 30 Dec 2026 to record the fork bootstrap.

## Pinned Upstream Release

| Field | Value |
| --- | --- |
| Upstream repository | `https://github.com/twentyhq/twenty.git` |
| Relvo core repository | `https://github.com/haseeb099/Relvonix.git` (public native GitHub fork of `twentyhq/twenty`) |
| Pinned release tag | `twenty/v2.76.0` |
| Companion SDK tag | `sdk/v2.76.0` |
| Exact commit SHA | `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` |
| Upstream commit date | `2026-12-29T08:10:44Z` (published GitHub Release `2026-12-29T12:34:37Z`) |
| Commit subject | `i18n - translations (#34586)` |
| Release channel | Stable (`draft: false`, `prerelease: false`) |

### Why `twenty/v2.76.0` (and not `twenty/v2.77.0`)

On 2026-12-30 at 08:59:32 +0100, tag `twenty/v2.77.0` (`2b1490d0156cb16dad301c55062da81652530415`) was pushed to `twentyhq/twenty`, but as of 2026-12-30 08:30 UTC it had **no published GitHub Release**. Per the upstream sync policy (stable published releases only), `twenty/v2.76.0` is the latest officially published stable release.

## Repository state at bootstrap (30 Dec 2026)

| Ref | Commit |
| --- | --- |
| `main` (default branch) | `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` |
| `develop` at initial bootstrap | `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` |
| tag `twenty/v2.76.0` | `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4` |

- Because the repository is a GitHub fork, GitHub shows `twentyhq/twenty` as the parent. Local clones should still add an `upstream` remote as below.
- `main` and `develop` are protected: pull request required, at least 1 approving review on `main` and 0 on `develop` (owner decision on 30 Dec 2026; an independent review is still required), stale reviews dismissed, conversations must be resolved, force pushes and deletions disabled, merge commits allowed, linear history not required.
- GitHub Actions is disabled on the fork.

## Git Remotes Convention

```bash
git remote add origin https://github.com/haseeb099/Relvonix.git
git remote add upstream https://github.com/twentyhq/twenty.git
git remote set-url --push upstream DISABLED
```

## Verification Commands

```bash
git fetch upstream --tags
git rev-parse twenty/v2.76.0^{commit}
# Expected: eebb0688834b3dea04afd4fe8f14dcdd1fb871f4
git merge-base --is-ancestor eebb0688834b3dea04afd4fe8f14dcdd1fb871f4 HEAD
```

## Sync Policy Summary

- **Cadence:** Daily read-only release + security advisory check; weekly stable-release integration proposal; manual `workflow_dispatch` supported.
- **Channel:** Stable published GitHub Releases only (`draft: false`, `prerelease: false`, matching `twenty/v*`).
- **Mode:** Starts in **check-only** mode. Write automation (creating `sync/twenty-<version>` branches and PRs) activates only after explicit human approval and verified CI/licence gates.
- **Merge strategy:** Always `git merge --no-ff` from `develop` on `sync/twenty-<version>` branches; never squash or rebase upstream sync merges; never force-push or reset branches to upstream.
- **Conflict handling:** The check-only workflow aborts the dry-run merge and reports conflicted paths in its job summary; it does not open issues. The planned write-enabled sync would also open or update a tracking issue, only after approval. Conflicts are resolved individually by a developer with human review.

## Check-only sync workflow

`.github/workflows/upstream-sync.yml` checks for newer stable upstream releases and lists recent upstream security advisories, then does a dry-run merge that is always aborted. It has `contents: read` permission only, pins `actions/checkout` to a full commit SHA, and never pushes, opens pull requests or merges. It has not run, because GitHub Actions is disabled on the fork. Design notes are in the Day 1 upstream sync design; the runbook for an actual sync is:

1. Confirm the candidate is a stable published GitHub Release tagged `twenty/v*`.
2. Create `sync/twenty-<version>` from `develop`.
3. `git merge --no-ff <candidate-sha>` and resolve conflicts file by file, checking [CUSTOMIZATIONS.md](CUSTOMIZATIONS.md).
4. Review changes to `LICENSE`, `.github/TRADEMARK.md`, Enterprise-marked files and workflows.
5. Run lint, typecheck and tests, and record results.
6. Open a pull request into `develop`, record it in [UPSTREAM-CHANGELOG.md](UPSTREAM-CHANGELOG.md), and wait for review and human merge approval.
