# ADR 0001: Native GitHub fork of Twenty, pinned at twenty/v2.76.0

- **Status:** Accepted by the user on 30 Dec 2026
- **Date:** 30 Dec 2026
- **Related task:** [D01, pin upstream and audit licences](https://app.notion.com/p/444dd43e0a9d81f7aa79d67dca3565f0)

## Context

Relvo CRM is built on Twenty. The Day 1 audit pinned upstream `twentyhq/twenty` at the latest stable published release, `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`).

The audit found 1,011 files marked `/* @license Enterprise */`, governed by The Twenty.com Commercial License, which restricts publishing and distribution without a subscription. 388 non-Enterprise production files import those files, so they cannot simply be deleted. The target repository `haseeb099/Relvonix` was public. Pushing a plain clone of upstream history into a public repository that is not a GitHub fork would publish those files outside GitHub's fork network. The audit asked for a legal or owner decision before publication.

## Options considered

1. **Option A: native GitHub fork.** Recreate `haseeb099/Relvonix` as a native GitHub fork of `twentyhq/twenty`, keeping upstream history and GitHub's fork relationship.
2. **Private development repository** with a separate publication strategy later.
3. **Strip the Enterprise-marked files** and stub the import sites before publication.
4. **Buy a Twenty Enterprise subscription.**

## Decision

On 30 Dec 2026 the user chose **Option A**: recreate `haseeb099/Relvonix` as a native GitHub fork of `twentyhq/twenty`. The user deleted the previous empty repository and authorised proceeding.

Later on 30 Dec 2026 the user also decided:

- Recreate `main` at the pinned SHA. The fork's `main` had initially arrived at upstream's latest commit, 70 commits ahead of the pin.
- Disable GitHub Actions on the fork until Relvo workflows are reviewed.

## Result

- `haseeb099/Relvonix` is a public fork whose parent is `twentyhq/twenty`.
- At bootstrap, `main` (default branch), `develop` and the tag `twenty/v2.76.0` all point to `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`.
- At bootstrap, `main` and `develop` were protected: pull request plus at least one approving review, no force pushes, no deletions. Later on 30 Dec 2026 the owner authorized reducing the required approving reviews on `develop` to zero; see [DECISIONS.md](../DECISIONS.md).
- GitHub Actions is disabled.
- `ENTERPRISE_KEY` is not set by Relvo.

## Consequences and trade-offs

- Upstream history and ancestry are preserved, which keeps `git merge --no-ff` upstream syncs straightforward.
- The fork contains the Enterprise-marked files as upstream publishes them. The Day 1 audit recommended legal sign-off for this approach. No written legal sign-off is recorded in the evidence reviewed for this ADR, so legal review remains an open item (see [../KNOWN-ISSUES.md](../KNOWN-ISSUES.md)).
- The fork inherited 60 upstream workflow files. They do not run while Actions is disabled.
