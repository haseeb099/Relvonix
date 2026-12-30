# Release checklist

> **Status:** Draft template, 30 Dec 2026. No release has been made. Items are unchecked until evidence exists at the release SHA.
>
> Related task: [D25 · Pilot release decision & customer onboarding](https://app.notion.com/p/444dd43e0a9d81798d4ef1164ab17e39).

## Before the release candidate

- [ ] All changes merged into the release branch through reviewed PRs.
- [ ] Release SHA recorded: `____________`
- [ ] Image digest recorded: `____________`
- [ ] `CHANGELOG.md` updated.
- [ ] Lint, typecheck and unit tests run at the release SHA; results and skipped tests recorded.
- [ ] Known issues reviewed ([KNOWN-ISSUES.md](KNOWN-ISSUES.md)).

## Security and licence

- [ ] Dependency vulnerability scan run and findings triaged.
- [ ] No secrets in the repository or images.
- [ ] No unauthorised Enterprise code enabled; `ENTERPRISE_KEY` unset.
- [ ] AGPL source offer and "Built on Twenty" attribution present.
- [ ] Legal sign-off on the public fork and Application Exception recorded.

## Deployment

- [ ] Staging deployment of the release digest passed smoke checks.
- [ ] HTTPS and DNS verified (after approval).
- [ ] Monitoring and alerts active.
- [ ] Tenant provisioning (`deploy/tenant/`, pending) verified in staging.

## Recovery

- [ ] Backup of each tenant database and file bucket completed.
- [ ] Restore rehearsed and evidence linked ([BACKUP-RESTORE.md](BACKUP-RESTORE.md)).
- [ ] Rollback plan written and rehearsed ([UPGRADE-AND-ROLLBACK.md](UPGRADE-AND-ROLLBACK.md)).
- [ ] RPO/RTO agreed.

## Compliance

- [ ] [COMPLIANCE-CHECKLIST.md](COMPLIANCE-CHECKLIST.md) reviewed; no blocking item open.

## Decision

- [ ] Independent review verdict recorded.
- [ ] Owner GO/NO-GO recorded with date.
- [ ] Notion tasks updated with PR URL and SHA.
