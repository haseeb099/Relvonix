> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — Accessibility

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

## 1. Target

Relvo CRM aims to meet the **Web Content Accessibility Guidelines (WCAG) 2.2, Level AA**, including all Level A and Level AA success criteria. This is a target only. **Relvo has not been audited and does not claim conformance.** Source: [W3C WCAG 2.2](https://www.w3.org/TR/WCAG22/).

Scope: the public website, signup and customer portal, billing and cancellation flows, the hosted CRM, transactional emails, documentation, and first-party apps. Third-party components, such as Stripe-hosted checkout, should be included in end-to-end journeys and any issues recorded separately.

## 2. Legal context

- **UK:** the Equality Act 2010 requires reasonable adjustments for disabled people by service providers. Counsel should confirm how it applies to Relvo's customers and users. [Equality Act 2010](https://www.legislation.gov.uk/ukpga/2010/15/contents), [GOV.UK accessibility requirements](https://www.gov.uk/guidance/accessibility-requirements-for-public-sector-websites-and-apps) (the public-sector regulations are a useful reference but do not generally apply to private businesses).
- **EU:** the European Accessibility Act, Directive (EU) 2019/882, has applied since 28 June 2025 to specified products and services, including e-commerce services. Microenterprises providing services are exempt from its service requirements; a microenterprise has fewer than 10 staff and an annual turnover or balance sheet total not exceeding €2 million. Counsel should confirm whether Relvo's online signup and payment flow is covered and whether the exemption applies. [Directive (EU) 2019/882](https://eur-lex.europa.eu/eli/dir/2019/882/oj).
- EN 301 549 is the European standard commonly referenced for ICT accessibility. Check which version and which WCAG version apply at the time of assessment.

## 3. Current unknowns

| Area | Unknown |
| --- | --- |
| Baseline | No accessibility audit or manual accessibility test has been recorded for Relvo. The number and severity of existing barriers are unknown. |
| CRM core | Twenty provides tables, Kanban boards, drag-and-drop pipeline moves, rich-text editing, dashboards and workflows. Their keyboard and screen-reader behaviour has not been assessed. |
| Rebranding | Contrast of the Relvo colours in light and dark themes, focus indicators, and alternative text for the logo have not been measured for this document. |
| Customer portal and control plane | The customer-facing signup, billing, export and deletion interfaces are still being built. |
| Apps and emails | Future apps, integrations and transactional emails have not been assessed. |
| Localisation | Supported languages, translated content and date or number formats are not decided. |
| Users and environments | Supported browser and assistive-technology combinations, and availability of testers with disabilities, are not decided. |
| Ownership | No accessibility owner or feedback contact has been assigned. |

## 4. Test plan

Status of every test: **Not started.** Use synthetic data only. Record the commit SHA, environment, browser, assistive technology, steps, results and defects.

### 4.1 Journeys

1. Visit the public site, read legal pages, sign up, verify email and sign in, including password reset and MFA.
2. Complete onboarding and invite a team member.
3. Create, edit, search, filter, import and export companies, contacts and deals.
4. Use table and Kanban views, including moving a deal between pipeline stages without dragging.
5. Open and edit notes, add attachments, send email, create a workflow and view a dashboard.
6. Install and remove an app.
7. Choose a plan, complete Stripe test-mode checkout, change payment details and cancel.
8. Request a data export, approve a support grant and request deletion.
9. Read transactional emails and use the service on a narrow mobile screen.

### 4.2 Methods

| Method | What to check |
| --- | --- |
| Automated scanning | Run axe DevTools or axe-core, and optionally Lighthouse or WAVE, on each journey and key states such as dialogs and error messages. Automated tools find only part of the issues. Consider adding axe checks to CI once CI is enabled. |
| Keyboard | Complete every journey without a mouse. Check logical focus order, visible focus that is not obscured, no keyboard traps, usable dialogs and menus, and skip links. |
| Screen readers | Test NVDA with Firefox or Chrome, JAWS with Chrome if available, VoiceOver with Safari on macOS and iOS, and TalkBack on Android if mobile use is supported. Check names, roles, labels, headings, landmarks, live announcements and table navigation. |
| Zoom and reflow | Check 200% zoom, 400% zoom / 320 CSS pixel reflow, text spacing overrides, and orientation. |
| Visual | Measure text contrast (normally 4.5:1, or 3:1 for large text) and 3:1 for relevant controls and graphics, in light and dark themes. Check that colour is not the only way information is conveyed, and check reduced-motion settings. |
| Forms and errors | Check labels, instructions, error identification and suggestions, consistent help, and avoidance of redundant entry. |
| WCAG 2.2 additions | Include focus not obscured (2.4.11), dragging movements (2.5.7), target size minimum (2.5.8), consistent help (3.2.6), redundant entry (3.3.7) and accessible authentication (3.3.8). |
| User testing | Where possible, involve disabled users, or commission an independent accessibility specialist before wider release. |

Reference: [W3C WCAG-EM evaluation methodology](https://www.w3.org/WAI/test-evaluate/conformance/wcag-em/).

### 4.3 Timing and acceptance

- Before the pilot: run automated and keyboard smoke tests on signup, sign-in, core CRM and billing journeys.
- Before wider UK or EU release: complete the full manual test plan.
- Repeat affected tests when the UI, branding or upstream core changes materially.

Proposed release rule: fix issues that prevent a user from completing a core journey or paying, cancelling or exporting data, and record any remaining issues with a workaround. The owner decides whether remaining defects block release.

### 4.4 Findings log

| Date | Commit SHA | Page / journey | WCAG criterion | Finding | Severity | Status |
| --- | --- | --- | --- | --- | --- | --- |
| — | — | — | — | No tests recorded | — | Not started |

## 5. Feedback

Before publishing an accessibility statement, assign an owner and create a contact route: **[ACCESSIBILITY CONTACT EMAIL — TO BE CONFIRMED]**. Do not publish a statement claiming conformance based on this draft.
