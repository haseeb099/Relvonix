# Development progress

> **Status:** Draft, 30 Dec 2026. Notion holds the authoritative task status.

## D01: Pin upstream and audit licences

- **Notion task:** <https://app.notion.com/p/444dd43e0a9d81f7aa79d67dca3565f0>
- **Notion status:** In review
- **Pinned upstream:** `twenty/v2.76.0`, `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`
- **Repository:** [haseeb099/Relvonix](https://github.com/haseeb099/Relvonix), public native GitHub fork of `twentyhq/twenty`
- **Branches:** `main`, `develop` and tag `twenty/v2.76.0` at the pin; `main` and `develop` protected; Actions disabled

| Evidence | Reference |
| --- | --- |
| Licence audit | [LICENSE-AUDIT.md](LICENSE-AUDIT.md) |
| Fork decision | [adr/0001-fork-and-pin-twenty-v2.76.0.md](adr/0001-fork-and-pin-twenty-v2.76.0.md) |
| Governance and documentation PR | Branch `feature/relvo-governance-docs` into `develop`. The PR URL and commit SHA are recorded in the Notion D01 task once the PR is open. |

## Parallel work

- D02 environment setup, dependency licence scan and baseline tests: separate pull request.
- Phase 1 rebranding: separate pull request.

## Next steps

1. Independent review of the governance and documentation PR.
2. Owner decision on the open items in [KNOWN-ISSUES.md](KNOWN-ISSUES.md).
3. Continue D02 and Phase 1 rebranding per the Notion tracker.
