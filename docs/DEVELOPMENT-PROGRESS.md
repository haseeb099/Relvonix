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
| Governance and documentation PR | [PR #1](https://github.com/haseeb099/Relvonix/pull/1), branch `feature/relvo-governance-docs` into `develop`. Open, not merged. |

## D02: Set up reproducible local environment

- **Notion task:** <https://app.notion.com/p/444dd43e0a9d81cd8eeac2c01355b137>
- **Notion status:** In review, pending independent review
- **Pull request:** [PR #1](https://github.com/haseeb099/Relvonix/pull/1)

| Evidence | Result |
| --- | --- |
| [ENVIRONMENT-SETUP.md](ENVIRONMENT-SETUP.md) | Local Linux setup verified on the pinned commit with Node 26.15.1, Yarn 4.18.1, PostgreSQL 16 and Redis 8 |
| [BASELINE-TEST-REPORT.md](BASELINE-TEST-REPORT.md) | Lint and typecheck passed for twenty-shared, twenty-server and twenty-front. Unit tests: 33,000 passed, 2 failed, 15 skipped. The 2 failures are the flaky `local.driver.spec.ts` tests (KI-009 in [KNOWN-ISSUES.md](KNOWN-ISSUES.md)) |
| [THIRD-PARTY-LICENCE-SCAN.md](THIRD-PARTY-LICENCE-SCAN.md) | 3,756 installed third-party packages scanned; findings recorded in [THIRD-PARTY-NOTICES.md](../THIRD-PARTY-NOTICES.md) |

## D03–D05: Relvo visual identity and customer-facing rebrand

- **Branch:** `feature/relvo-branding`, pull request into `develop`
- **D03 (branding):** In review. **D04 (emails and domain settings):** In review.
- **D05 (demo build and smoke tests):** Blocked. No demo deployment has been authorised; hosting, DNS and SMTP are not provisioned, and full core CRM smoke tests have not been run.
- **Implementation:** [REBRANDING-PLAN.md](REBRANDING-PLAN.md). The Cal.com booking step was removed from Relvo onboarding and getting started; see [LICENSE-AUDIT.md](LICENSE-AUDIT.md).
- **Verification:** twenty-front lint, typecheck and production build passed; twenty-server and twenty-emails builds passed; 403 targeted unit tests passed; the local live login page was checked with Playwright. Details are in section 5 of the rebranding plan.

## Next steps

1. Independent review of [PR #1](https://github.com/haseeb099/Relvonix/pull/1), including the Day 2 documents.
2. Owner decision on the open items in [KNOWN-ISSUES.md](KNOWN-ISSUES.md).
3. Independent review of the Phase 1 rebranding pull request.
