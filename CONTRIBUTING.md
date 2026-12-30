# Contributing to Relvo CRM

> **Relvo section added 30 Dec 2026 (Draft).** The upstream Twenty contributing guide is kept unchanged at [.github/CONTRIBUTING.md](.github/CONTRIBUTING.md). It describes contributing to upstream Twenty, not to Relvo.

## Relvo workflow

1. Read [AGENTS.md](AGENTS.md) and [CLAUDE.md](CLAUDE.md) before changing anything.
2. Pick up a task from the [Notion development task tracker](https://app.notion.com/p/444dd43e0a9d81449a3dc1937aaf9d74). Notion holds task status.
3. Branch from `develop`:
   - `feature/<slug>` for features and documentation
   - `fix/<slug>` for bug fixes
   - `sync/twenty-<version>` for upstream Twenty integrations
4. Make focused changes. Follow the code style in `CLAUDE.md`. Do not commit secrets, customer data or proprietary application source to this public repository.
5. Run the relevant checks (lint, typecheck, tests) and record the real results in the pull request.
6. Update documentation that the change affects, including the Unreleased section of [CHANGELOG.md](CHANGELOG.md) and [docs/CUSTOMIZATIONS.md](docs/CUSTOMIZATIONS.md) when upstream files change.
7. Open a pull request into `develop` using the [pull request template](.github/pull_request_template.md). Link the Notion task.
8. `main` and `develop` are protected. A pull request needs an independent review and resolved conversations before merge. `main` requires at least one approving GitHub review; `develop` does not enforce an approving-review count (owner decision, 30 Dec 2026). Agents merge only with explicit owner authorization. Never force-push.

## Upstream synchronization

Upstream updates follow [docs/UPSTREAM.md](docs/UPSTREAM.md): stable published releases only, merged with `git merge --no-ff` so upstream ancestry is preserved, with licence and conflict review before merge.

## Database migrations

Upstream upgrade-command rules in `CLAUDE.md` apply. Any new migration needs a rollback note and must not be destructive without human approval.

## Licensing

Contributions must respect the licences described in [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md). Do not copy `/* @license Enterprise */` code into other repositories.
