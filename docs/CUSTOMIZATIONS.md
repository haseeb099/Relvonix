# Relvo customizations

> **Status:** Draft, 30 Dec 2026. Lists the Relvo changes proposed in the governance and documentation pull request. Update this file whenever Relvo changes an upstream file.

Relvo keeps changes to upstream files small so upstream syncs stay manageable. New Relvo files do not conflict with upstream unless upstream later adds a file with the same path.

## Modified upstream files

| Path | Upstream state at `twenty/v2.76.0` | Relvo change | Reason | Conflict risk on upstream sync |
| --- | --- | --- | --- | --- |
| `AGENTS.md` | Symlink to `CLAUDE.md` | Replaced by the Relvo `AGENTS.md`, which points to the unchanged `CLAUDE.md` | Canonical Relvo agent instructions | Low to medium. If upstream changes the symlink or its target, review and keep the Relvo file while carrying over relevant upstream guidance from `CLAUDE.md`. |

## New Relvo files

| Path | Purpose |
| --- | --- |
| `PLAN.md`, `CHANGELOG.md`, `NOTICE.md`, `THIRD-PARTY-NOTICES.md` | Root governance and attribution files |
| `SECURITY.md`, `CONTRIBUTING.md` | Root Relvo sections; upstream versions remain unchanged in `.github/` |
| `docs/README.md` and the other `docs/` files, `docs/adr/` | Relvo documentation, including Day 2 environment setup, baseline test and dependency licence documents |
| `.github/pull_request_template.md` | Relvo PR checklist (upstream has no PR template) |
| `.github/workflows/upstream-sync.yml` | Check-only upstream sync workflow |
| `.cursor/rules/*.mdc` | Scoped Cursor rules that refer to `AGENTS.md` |

## Unchanged upstream files

The root `README.md`, `LICENSE`, `CLAUDE.md`, `.github/SECURITY.md`, `.github/CONTRIBUTING.md`, `.github/TRADEMARK.md` and all 60 inherited upstream workflow files are unchanged.
