# Known issues

> **Status:** Draft, 30 Dec 2026.

| ID | Issue | Severity | Impact | Workaround or next step | Status |
| --- | --- | --- | --- | --- | --- |
| KI-001 | Legal review of the 1,011 `/* @license Enterprise */` files in the public fork is not recorded as complete. | High | Licence compliance for publication and commercial use | Owner to obtain or record legal review. `ENTERPRISE_KEY` stays unset and Enterprise checks stay unmodified. | Open |
| KI-002 | The fork inherited 60 upstream GitHub Actions workflow files in `.github/workflows/`. | Medium | If Actions were enabled, upstream workflows (deployments, publishing, bots, scheduled jobs) could run in the Relvo fork | Actions is disabled. Decide later which workflows to keep, replace or remove. None were modified or deleted in this change. | Open, later decision |
| KI-003 | GitHub Actions is disabled, so the check-only `upstream-sync.yml` workflow and any CI cannot run. | Medium | No automated checks on pull requests; no required status checks in branch protection | Review Relvo workflows, then decide on enabling Actions. | Open |
| KI-004 | The transitive third-party dependency licence scan is not yet in `THIRD-PARTY-NOTICES.md`. | Medium | Third-party notices are incomplete | Day 2 environment work produces the scan, to be added in a separate PR. | Open |
| KI-005 | Runtime verification of free features without an Enterprise key has not been recorded here. | Low | Feature inventory is based on static review | Record Day 2 runtime results when available. | Open |
| KI-006 | No dedicated Relvo security contact address is published. | Low | Vulnerability reporters have no clear private channel | Owner to choose a contact route and update `SECURITY.md`. | Open |
| KI-007 | The shell `GH_TOKEN` is rejected by GitHub (bad credentials). | Low | Command-line pushes need another token | A separate owner-configured token works. Replace `GH_TOKEN`. | Open |
| KI-008 | Baseline test results are not part of this documentation set. | Low | Test status is unknown from these docs | Day 2 baseline test report arrives in a separate PR. | Open |
