# Changelog

All notable changes to Relvo CRM are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/). Upstream Twenty release history is tracked separately in [docs/UPSTREAM-CHANGELOG.md](docs/UPSTREAM-CHANGELOG.md).

## [Unreleased]

### Added
- Per-tenant deployment template under `deploy/tenant/` (`docker-compose.yml`, `docker-compose.shared-infra.yml`, `.env.template`, `provision-tenant.sh`, `bootstrap-tenant.sh`, `destroy-tenant.sh`) pinned to `twentycrm/twenty:v2.76.0`.
- Verified non-interactive tenant bootstrap via `/metadata` GraphQL API, 2-tenant DB/JWT isolation tests, `docker stats` resource benchmark, and VPS cost estimates in `docs/TENANT-PROVISIONING.md` (with `docs/TENANCY.md` and `docs/KNOWN-ISSUES.md` updated).
- Follow-up independent review of the per-tenant template: applied the script changes that the previous review commit described but did not include (it only added `deploy/tenant/lib-tenant-slug.sh` and this changelog entry). `provision-tenant.sh`, `bootstrap-tenant.sh` and `destroy-tenant.sh` now source the shared slug validation; bootstrap takes the admin password from stdin or `RELVO_BOOTSTRAP_PASSWORD` instead of `--password`; the Redis collision limitation is documented in `docs/TENANT-PROVISIONING.md`.
- Independent review fixes for the per-tenant template: strict shared slug validation in all `deploy/tenant/` scripts (fixes SQL injection/path traversal in `destroy-tenant.sh`), Redis DB index collision checks, bootstrap secrets kept out of process arguments, a post-revocation server-admin check, Shellcheck fixes, and a documented shared-Redis isolation limitation.

- Relvo visual identity (D03–D05): original logo, wordmark and favicon, PWA manifest, and centralized `RELVO_BRAND` configuration for customer-facing screens and transactional emails, with "Built on Twenty" attribution and a corresponding-source link.
- [docs/REBRANDING-PLAN.md](docs/REBRANDING-PLAN.md), the branding inventory.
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
- Remaining user-facing Twenty branding in settings, server messages, API metadata and AI prompts now uses Relvo. Community links point to Relvo, and links to Twenty's Discord, X, partner directory, ChatGPT app and trust center were replaced or removed.

- Default email sender is now `Relvo <noreply@relvonix.com>`.
- Docs, terms and privacy links now point to `relvonix.com`.
- The root `AGENTS.md` symlink to `CLAUDE.md` is replaced by the Relvo `AGENTS.md`. `CLAUDE.md` is unchanged.
- `develop` no longer enforces an approving GitHub review count, following the owner's decision on 30 Dec 2026. An independent review and owner authorization are still required; `main` still requires one approving review.

### Removed

- Twenty's Cal.com "book a call" step from onboarding and getting started, and the `@calcom/embed-react` dependency (Cal.com Commercial License) from twenty-front.
