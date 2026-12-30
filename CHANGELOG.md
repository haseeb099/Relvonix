# Changelog

All notable changes to Relvo CRM are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Upstream Twenty release history is tracked separately in [docs/UPSTREAM-CHANGELOG.md](docs/UPSTREAM-CHANGELOG.md).

## [Unreleased]

### Added

- Relvo governance and documentation baseline, reconciled from the Day 1 (D01) audit: `AGENTS.md`, `PLAN.md`, `CHANGELOG.md`, `NOTICE.md`, `THIRD-PARTY-NOTICES.md`, `SECURITY.md`, `CONTRIBUTING.md` and the `docs/` index and technical documents.
- ADR 0001 recording the decision to recreate `haseeb099/Relvonix` as a native GitHub fork of `twentyhq/twenty`, pinned at `twenty/v2.76.0`.
- Check-only upstream sync workflow `.github/workflows/upstream-sync.yml` (GitHub Actions is disabled on the fork, so it does not run yet).
- Pull request template and scoped Cursor rules under `.cursor/rules/`.
- Day 2 (D02) documentation: local environment setup, baseline test report, third-party dependency licence scan, and the corresponding known issues.
- Day 6 (D06) independent SaaS control plane design documentation (Draft): `docs/SAAS-ARCHITECTURE.md`, `docs/TENANCY.md`, `docs/BILLING.md`, `docs/AUTHORIZATION.md`, and ADRs 0002–0004 covering control-plane separation, dedicated per-tenant instances, and Stripe billing.
- Production-readiness groundwork for the Day 25 first-customer gate: encrypted tenant database backup and restore scripts `scripts/ops/backup-tenant-db.sh` and `scripts/ops/restore-tenant-db.sh` with local rehearsal evidence, and draft deployment, infrastructure, monitoring, upgrade/rollback, release, compliance and operations runbook documents.
- Relvo CI workflow `.github/workflows/relvo-ci.yml` for pull requests into `develop` and `main` (least-privilege permissions, SHA-pinned actions, concurrency group, affected lint, typecheck and unit tests, and a light docs link check job), plus `scripts/ci/check-doc-links.py`. GitHub Actions remains disabled, so the workflow has not run on GitHub.
- CI/CD, QA report, release notes and pilot customer onboarding documents (Draft): `docs/CI-CD.md`, `docs/QA-REPORT.md`, `docs/RELEASE-NOTES.md` and `docs/CUSTOMER-ONBOARDING.md`.

- Draft UK/EU compliance pack (D24): `docs/DATA-PROTECTION.md`, `docs/ACCESSIBILITY.md`, and `docs/legal/` (privacy notice, terms outline, data processing agreement, subprocessors, cookie policy, acceptable use, outreach and WhatsApp notes, VAT notes), with links from the compliance checklist. All require review; no compliance or certification is claimed.

### Changed

- The root `AGENTS.md` symlink to `CLAUDE.md` is replaced by the Relvo `AGENTS.md`. `CLAUDE.md` is unchanged.
- `develop` no longer enforces an approving GitHub review count, following the owner's decision on 30 Dec 2026. An independent review and owner authorization are still required; `main` still requires one approving review.
