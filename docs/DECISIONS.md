# Decisions

> **Status:** Draft index, 30 Dec 2026.

| ID | Decision | Status | Date | Record |
| --- | --- | --- | --- | --- |
| ADR 0001 | Recreate `haseeb099/Relvonix` as a native GitHub fork of `twentyhq/twenty`, pinned at `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`) | Accepted by the user | 30 Dec 2026 | [adr/0001-fork-and-pin-twenty-v2.76.0.md](adr/0001-fork-and-pin-twenty-v2.76.0.md) |
| D-0002 | Recreate `main` at the pinned SHA, so `main`, `develop` and the tag all point to the pin | Accepted by the user | 30 Dec 2026 | [adr/0001-fork-and-pin-twenty-v2.76.0.md](adr/0001-fork-and-pin-twenty-v2.76.0.md) |
| D-0003 | Disable GitHub Actions on the fork until Relvo workflows are reviewed | Accepted by the user | 30 Dec 2026 | [KNOWN-ISSUES.md](KNOWN-ISSUES.md) |
| D-0004 | Keep, replace or remove the 60 inherited upstream workflows | Proposed, later decision | Not decided | [KNOWN-ISSUES.md](KNOWN-ISSUES.md) |
| D-0005 | Legal review of publishing the `/* @license Enterprise */` files in the public fork | Open | Not decided | [LICENSE-AUDIT.md](LICENSE-AUDIT.md) |
| D-0006 | Allow a separate reviewer agent to review and merge into `develop` with owner authorization; `develop` requires zero approving GitHub reviews, and `main` still requires one | Accepted by the user | 30 Dec 2026 | [../AGENTS.md](../AGENTS.md) |
