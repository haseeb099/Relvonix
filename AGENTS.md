# AGENTS.md — Canonical agent instructions for Relvo CRM

> **Status:** Draft, reconciled from the Day 1 (D01) audit on 30 Dec 2026. Pending review in the governance docs PR.
>
> **Upstream note:** In upstream Twenty, the root `AGENTS.md` is a symlink to `CLAUDE.md`. Relvo replaces that symlink with this file. Upstream `CLAUDE.md` is kept unchanged and remains the source for Twenty coding conventions. Read it alongside this file.

## 1. Product and repository boundaries

- **Official product name:** **Relvo** (Relvo CRM). The domain is `relvonix.com`. Older notes may say "Relvonix"; that is the same product. Keep existing repository URLs, the domain and Notion links unchanged.
- **This repository:** [`haseeb099/Relvonix`](https://github.com/haseeb099/Relvonix), a public native GitHub fork of [`twentyhq/twenty`](https://github.com/twentyhq/twenty), pinned at `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`). See [docs/UPSTREAM.md](docs/UPSTREAM.md).
- **Proprietary separation:** Never commit proprietary SaaS control-plane code, proprietary application source, infrastructure secrets or customer data to this public core repository. Proprietary apps talk to the core only through published Application Interfaces (REST/GraphQL APIs, webhooks, application manifests, the Twenty SDKs).
- **Upstream conventions:** [CLAUDE.md](CLAUDE.md) covers the monorepo layout, Nx commands and NestJS/React house rules. Where this file and `CLAUDE.md` differ on Relvo process, this file wins. For code style, `CLAUDE.md` wins.

## 2. Read before starting a task

1. This file and [CLAUDE.md](CLAUDE.md)
2. [PLAN.md](PLAN.md) and [CHANGELOG.md](CHANGELOG.md)
3. [docs/README.md](docs/README.md) (documentation index), [docs/UPSTREAM.md](docs/UPSTREAM.md), [docs/LICENSE-AUDIT.md](docs/LICENSE-AUDIT.md), [docs/CUSTOMIZATIONS.md](docs/CUSTOMIZATIONS.md), [docs/DECISIONS.md](docs/DECISIONS.md)
4. The current task in the [Notion development task tracker](https://app.notion.com/p/444dd43e0a9d81449a3dc1937aaf9d74)

Check `git status`, the current branch and the base SHA before editing. Preserve unrelated work.

## 3. Development prerequisites (from `twenty/v2.76.0` metadata)

- **Node.js:** `26.15.1` (`.nvmrc`; `engines.node: ^26.5.1`)
- **Package manager:** `yarn@4.18.1` through `corepack`. Do not use npm or pnpm to install.
- **Services:** PostgreSQL 16 and Redis 8
- **Commands:** see the Commands section of [CLAUDE.md](CLAUDE.md). Common Nx targets are `npx nx lint <pkg>`, `npx nx typecheck <pkg>`, `npx nx test <pkg>` and `npx nx build <pkg>` for `twenty-shared`, `twenty-server` and `twenty-front`.
- Verified setup instructions and baseline results are in [docs/ENVIRONMENT-SETUP.md](docs/ENVIRONMENT-SETUP.md) and [docs/BASELINE-TEST-REPORT.md](docs/BASELINE-TEST-REPORT.md).

## 4. Licensing and legal rules

- Preserve all upstream copyright notices, the root [LICENSE](LICENSE), package `LICENSE` files and [.github/TRADEMARK.md](.github/TRADEMARK.md).
- Keep AGPLv3 section 13 corresponding-source access available for any modified network deployment.
- Never forge or set an `ENTERPRISE_KEY` you are not entitled to, patch `EnterprisePlanService` or `EnterpriseFeaturesEnabledGuard`, or copy `/* @license Enterprise */` code into proprietary repositories.
- Trademark: brand as Relvo. Truthful "built on Twenty" attribution is allowed. Do not use the Twenty logo or imply affiliation or endorsement.
- Material licence decisions need human approval. See [docs/LICENSE-AUDIT.md](docs/LICENSE-AUDIT.md) and [docs/adr/0001-fork-and-pin-twenty-v2.76.0.md](docs/adr/0001-fork-and-pin-twenty-v2.76.0.md).

## 5. Git, security and approval gates

- `main` and `develop` are protected: changes land through pull requests. `main` requires at least one approving review. On `develop`, the owner set the required approving-review count to zero on 30 Dec 2026 so that a separate reviewer agent can review and merge after the owner authorizes it. Every pull request still needs an independent review before merge. Never push directly to `main` or `develop` and never force-push.
- Branch from `develop` using `feature/<slug>` or `fix/<slug>`. Upstream syncs use `sync/twenty-<version>` and `git merge --no-ff` (never squash or rebase a sync merge).
- Agents merge pull requests only with explicit human approval for that merge.
- Human approval is also required for: creating new repositories, production deployment, live DNS changes, paid infrastructure or API credits, destructive database migrations, repository visibility changes, disabling branch protection, enabling GitHub Actions, and material licence decisions.
- GitHub Actions is currently disabled on this fork. Do not enable it without approval.
- Never commit secrets. Never invent test results, commit SHAs or pull request URLs. Mark unverified work as Draft.

## 6. Documentation rules

- Update the Unreleased section of [CHANGELOG.md](CHANGELOG.md) for meaningful changes, and update [docs/CUSTOMIZATIONS.md](docs/CUSTOMIZATIONS.md) when Relvo changes upstream files.
- Record the exact PR URL and commit SHA as evidence in the Notion task. Notion holds task status; GitHub holds code and technical docs.
- Do not create empty placeholder documents and describe them as complete.
