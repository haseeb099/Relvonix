# Relvo CRM — Development plan and current status

> **Status:** Draft snapshot as of 30 Dec 2026. Notion is the source of truth for task status.

- **Notion project:** <https://app.notion.com/p/444dd43e0a9d8078be8ecfc9fa27e861>
- **Notion task tracker (canonical roadmap and status):** <https://app.notion.com/p/444dd43e0a9d81449a3dc1937aaf9d74>
- **Core repository:** <https://github.com/haseeb099/Relvonix> (public native GitHub fork of `twentyhq/twenty`)
- **Pinned upstream:** `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`)
- **Roadmap index:** [docs/DEVELOPMENT-ROADMAP.md](docs/DEVELOPMENT-ROADMAP.md)
- **Progress log:** [docs/DEVELOPMENT-PROGRESS.md](docs/DEVELOPMENT-PROGRESS.md)

## Current phase

Phase 1: core setup, licence audit and rebranding (working days 1 to 5).

| Task | State (30 Dec 2026) |
| --- | --- |
| D01: Pin upstream and audit licences | In review. Fork created, branches pinned and protected, governance docs proposed in a PR into `develop`. |
| [D02](https://app.notion.com/p/444dd43e0a9d81cd8eeac2c01355b137): Set up reproducible local environment | Local setup and baseline checks done. Environment setup, baseline test report and dependency licence scan added to PR #1. Pending independent review. |
| Phase 1 rebranding (D03–D05) | Implemented on `feature/relvo-branding`, pending independent review. No demo deployment; see [docs/DEVELOPMENT-PROGRESS.md](docs/DEVELOPMENT-PROGRESS.md). |

## Open items

1. **Legal review of the Enterprise-licensed files.** The fork decision (Option A) was approved by the user on 30 Dec 2026. The Day 1 audit asked for legal sign-off on publishing the 1,011 `/* @license Enterprise */` files, and no written legal sign-off is recorded yet. See [docs/KNOWN-ISSUES.md](docs/KNOWN-ISSUES.md).
2. **Inherited upstream workflows.** The fork carries 60 upstream workflow files. GitHub Actions is disabled. What to keep, replace or remove is a later decision.
3. **Independent review** of D01 and of this documentation PR before merge.
4. **Shell `GH_TOKEN`** is rejected by GitHub. Pushes currently use a separate working token configured by the owner.
5. **Day 2 follow-ups:** two flaky `local.driver.spec.ts` tests, review of the remaining Cal.com dependency in twenty-website, and exclusion of `@recallai/desktop-sdk`. See [docs/KNOWN-ISSUES.md](docs/KNOWN-ISSUES.md).

## Next

Independent review and merge decision on [PR #1](https://github.com/haseeb099/Relvonix/pull/1), then complete the Phase 1 rebranding and continue per the Notion tracker.
