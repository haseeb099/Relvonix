> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — Data protection

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

This document is the internal data-protection design for Relvo CRM, a hosted CRM for businesses, launching in the UK first and then the EU. It is aligned with [D24](https://app.notion.com/p/444dd43e0a9d816f9ddbe7deeada6437) and the [security acceptance specification](https://app.notion.com/p/444dd43e0a9d81df9903d2f4fa942737). The hosted service is not yet deployed. Controls below are proposed unless described otherwise.

Operator: **[LEGAL ENTITY NAME — TO BE CONFIRMED]**, [registered address], United Kingdom ("Relvo", "we"). Privacy contact: **[PRIVACY CONTACT EMAIL — TO BE CONFIRMED]**.

References to "GDPR" mean the UK GDPR and the EU GDPR (Regulation (EU) 2016/679), as applicable, together with the Data Protection Act 2018 as amended by the Data (Use and Access) Act 2025. [EU GDPR text](https://eur-lex.europa.eu/eli/reg/2016/679/oj) · [UK GDPR text](https://www.legislation.gov.uk/eur/2016/679/contents) · [Data (Use and Access) Act 2025](https://www.legislation.gov.uk/ukpga/2025/18/contents)

## 1. Roles

| Processing | Controller | Processor | Notes |
| --- | --- | --- | --- |
| Customer CRM data: contacts, companies, deals, notes, attachments, synced email and calendars, workflows, and messages handled by apps the customer enables | Customer | Relvo | Relvo follows the customer's documented instructions under the [DPA](legal/DATA-PROCESSING-AGREEMENT.md). If the customer is itself a processor, Relvo is its subprocessor. |
| Account registration, organisation and membership management, invitations, authentication | Relvo | Hosting and email vendors for Relvo | The name and email of a CRM user can exist both as a Relvo account and inside the customer's CRM. Map each copy separately. |
| Billing: subscriptions, VAT details, invoices, payments, disputes | Relvo | Stripe, where it processes for Relvo | Stripe may also act as an independent controller for fraud prevention, legal and other purposes described in the [Stripe Privacy Center](https://stripe.com/legal/privacy-center). Confirm the split. |
| Relvo's own sales enquiries, marketing, website and support tickets | Relvo | Vendors | Support tickets must not contain CRM content unless needed. |
| Abuse prevention, security monitoring and admin audit logs | Depends on the data | Depends on the data | Customer CRM content and tenant-identifying logs are treated as processor data. Relvo's own account-security logs are controller data. |
| Customer-enabled third-party integrations and webhooks | Customer, to be assessed per integration | Depends on whether Relvo or the customer engages the provider | See [subprocessors](legal/SUBPROCESSORS.md). |
| AI features (future) | Customer for CRM content | Relvo and an approved AI provider | Not enabled. Use of customer data for Relvo's own model training is prohibited by this draft. |

Roles follow the actual decisions made, not only the labels in a contract. Reassess before enabling a feature in which Relvo would decide the purposes of processing customer data. No joint-controller arrangement is proposed. Sources: [ICO controllers and processors](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/controllers-and-processors/), [EDPB Guidelines 07/2020](https://www.edpb.europa.eu/our-work-tools/our-documents/guidelines/guidelines-072020-concepts-controller-and-processor-gdpr_en).

## 2. Data inventory and lawful bases

| Data | Where it is held (design) | Purpose | Proposed lawful basis |
| --- | --- | --- | --- |
| CRM records, files, synced communications, app data | Per-tenant PostgreSQL database, Redis, dedicated R2 bucket, backups | Provide the hosted CRM on the customer's instructions | Determined by the customer as controller. Special category and criminal offence data also need an Article 9 or Article 10 condition. |
| Account and organisation data: name, email, organisation, role, password hash, MFA data, invitations | Control plane; CRM instance for workspace members | Create and administer accounts, verify email, manage seats | Article 6(1)(b), contract, including steps before entering a contract |
| Billing data: billing contact, address, VAT number, Stripe customer and subscription IDs, invoices, usage meters | Control plane and Stripe | Take payment, issue invoices, handle disputes | Article 6(1)(b); Article 6(1)(c) for tax and accounting records; Article 6(1)(f) for disputes |
| Security and technical data: IP address, user agent, session and login events, admin audit logs, service logs | Control plane, host, Cloudflare, proposed monitoring provider | Secure the service, prevent abuse, diagnose faults | Article 6(1)(f), legitimate interests, subject to an assessment; Article 6(1)(c) where a specific legal obligation applies |
| Support, privacy requests and complaints | [SUPPORT TOOL — TO BE CHOSEN], `data_lifecycle_requests` | Respond to requests and demonstrate how they were handled | Article 6(1)(b), Article 6(1)(c), Article 6(1)(f) |
| Relvo prospects and marketing contacts | [MARKETING SYSTEM — TO BE CHOSEN] | Contact prospects and send Relvo marketing | Article 6(1)(f) with a legitimate interests assessment, or Article 6(1)(a) consent, plus PECR or national ePrivacy rules |
| Relvo staff and contractor admin accounts | Control plane admin console | Administer the platform | Article 6(1)(b), Article 6(1)(f) |

Customers are expected to be businesses and their users adults (18+). The service is not directed at children. Relvo does not propose solely automated decisions about its own account holders that produce legal or similarly significant effects; review this if automated fraud or abuse decisions gain that effect. Relvo does not intend the pilot for special category or criminal offence data.

Sources: [ICO lawful basis](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/lawful-basis/a-guide-to-lawful-basis/), [ICO legitimate interests](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/lawful-basis/legitimate-interests/).

## 3. Retention schedule

Proposed periods. None of these is automated end to end. The owner and accountant must approve them before the pilot.

| Data | Proposed retention | Basis and notes |
| --- | --- | --- |
| Active customer CRM data and files | For the life of the subscription, or until the customer deletes it or instructs deletion | [TENANCY.md §4](TENANCY.md). Align Twenty's inactivity cleaner settings so they do not delete data early or conflict with Relvo's policy. |
| CRM data after cancellation or suspension | 30 days, then deletion | [TENANCY.md §4.2](TENANCY.md), [BILLING.md §4](BILLING.md). Confirm when the 30 days start for a suspended but not cancelled tenant. Disputes are reviewed manually; never auto-delete an organisation with an open dispute without review ([BILLING.md §3.3](BILLING.md)). |
| Backups | 30-day rolling backups | [TENANCY.md §4.3](TENANCY.md). The current backup script keeps a minimum number of sets (default 3) and keeps the set just written ([BACKUP-RESTORE.md](BACKUP-RESTORE.md)). Full tenant erasure needs a separate procedure that removes those remaining sets, or destroys a per-tenant key. Include local staging copies and restore copies. This retention is not yet implemented for every copy: the local script prunes only when another backup is run, off-host database sets are copied to R2, and the proposed file backup does not propagate deletions and has no expiry rule ([BACKUP-RESTORE.md §4 and §6](BACKUP-RESTORE.md)). Before the pilot, add expiry for off-host database and file backups and include all of them in tenant erasure. |
| Exports | Download URL valid for 72 hours; delete the export file after 72 hours (proposed) | [TENANCY.md §4.4](TENANCY.md) defines the URL lifetime only. Add an R2 lifecycle rule for the file itself. |
| Redis, queues, secrets and local copies | On normal job expiry; delete or revoke during tenant erasure | Include secret versions, failed-job payloads and restore-test databases. |
| Accounts of users and expired invitations | Account data: delete or anonymise within 30 days after the account is closed, unless the user belongs to another organisation. Invitations: 30 days after expiry or acceptance (proposed) | Keep only what is needed for retained billing or audit records. |
| Invoices, tax and accounting records | 6 years, calculated with accountant advice, then delete | HMRC generally requires VAT records for at least 6 years, or 10 years if the VAT One Stop Shop is used (check the equivalent EU rules before using OSS); company accounting records are generally kept for 6 years from the end of the last financial year they relate to. Remove CRM personal data. [HMRC VAT records](https://www.gov.uk/hmrc-internal-manuals/compliance-handbook/ch15100), [GOV.UK company records](https://www.gov.uk/running-a-limited-company/company-and-accounting-records). |
| Admin audit logs | Minimum 12 months online; 6 years archived for billing/compliance events | From [AUTHORIZATION.md §4](AUTHORIZATION.md). These are append-only. Design a controlled, audited purge or pseudonymisation process at expiry; six years for non-billing events needs justification. |
| Application, host and monitoring logs | 30 days (proposed); preserve longer only for an active incident | Log retention is undecided in [MONITORING.md §4](MONITORING.md). Redact personal data and secrets. |
| Support tickets | 12 months after closure (proposed) | Remove duplicated CRM content earlier where possible. |
| Privacy request, erasure and complaint records | 2 years after closure (proposed); longer if a dispute exists | Keep minimal evidence, such as the erasure certificate in `data_lifecycle_requests`. |
| Breach records | 3 years after closure (proposed), or until any investigation ends | Keep all personal data breach records, including those not notified. |
| Relvo marketing contacts | Until opt-out, or review after 24 months without engagement (proposed) | Keep a minimal suppression record after opt-out so the person is not contacted again. |
| Development and staging | Synthetic data only (proposed) | Do not copy production personal data into development. |

A legal hold pauses deletion only for the specific records required by law or a dispute. Record who imposed it, why, and when it will be reviewed.

## 4. Data subject rights

### 4.1 Common intake

1. Accept requests sent to the privacy contact or any other Relvo channel. Log the date received; the clock starts when Relvo receives the request.
2. Determine whether the request concerns CRM data (Relvo as processor) or account, billing or marketing data (Relvo as controller), or both.
3. For CRM data, forward the request to the relevant customer without undue delay (proposed: within 2 working days), tell the requester to contact that customer where appropriate, and do not disclose or change CRM data without the customer's instruction, unless law requires it. If one person appears in several customers' CRMs, handle each customer separately.
4. For controller data, verify identity proportionately. Ask only for information needed to confirm identity. Record any pause for identity verification or clarification.
5. Respond without undue delay and within one month. If an extension is allowed for a complex or numerous request, extend by up to two further months and tell the person within the first month. For UK requests, UK GDPR Article 12A, inserted by [section 76 of the Data (Use and Access) Act 2025](https://www.legislation.gov.uk/ukpga/2025/18/section/76), sets the applicable time period and when it can be paused, for example while waiting for identity information or clarification; apply the EU GDPR separately to EU requests. Provide the response free of charge unless the request is manifestly unfounded or excessive. Sources: [ICO time limits](https://ico.org.uk/for-the-public/time-limits-for-responding-to-data-protection-rights-requests/), GDPR Article 12.
6. Check for third-party data before releasing anything, redact it where required, deliver securely, and record the outcome.

### 4.2 Workflows

| Right | Who acts | Workflow and mapping |
| --- | --- | --- |
| Access (Art. 15) | Relvo for its own data; customer, assisted by Relvo, for CRM data | Extract the requester's control-plane account, membership, billing and relevant support records. For CRM data, the customer searches through its CRM. If assistance is needed, use a customer-approved support grant ([AUTHORIZATION.md §3](AUTHORIZATION.md)) and a manual process. |
| Organisation-wide export and portability (Art. 20) | `org_owner`; [AUTHORIZATION.md §2.1](AUTHORIZATION.md) also allows `org_admin` to export | The owner requests export through `app.relvonix.com`. The control plane uses the tenant's published REST/GraphQL APIs, waking a suspended server on an internal-only interface if needed, and produces JSON/CSV plus attachments, encrypted in R2, with a 72-hour signed URL. Log in `data_lifecycle_requests` ([TENANCY.md §4.4](TENANCY.md)). Export remains available while suspended or cancelled, before deletion ([BILLING.md §4](BILLING.md)). A full organisation export must not be given directly to an individual CRM contact. |
| Portability of an individual's data | Customer for CRM data; Relvo for account data | Provide only data the individual provided, where Article 20 applies (contract or consent, automated processing), in a structured, commonly used, machine-readable format. |
| Rectification (Art. 16) | User or customer; Relvo where assistance is needed | Users edit their own account details; customers edit CRM records. Correct other data manually and notify recipients where required. |
| Individual erasure, restriction or objection (Arts. 17, 18, 21) | Customer for CRM data; Relvo for its own data | Customer deletes or restricts the specific record, or instructs Relvo to do so. Restrict processing first if the customer disputes the request. Stop direct marketing immediately on objection. Relvo records the instruction and the records affected. |
| Whole-tenant erasure (Art. 17 / end of contract) | Verified `org_owner`, or expiry of the retention window | Follow the five steps below. |
| Complaint | Relvo | See section 4.4. |

The organisation-wide export and erasure workflows in TENANCY.md are proposed designs. TENANCY.md §4.4 requires a verified manual process for individual requests before the pilot. Note a difference between the design documents: TENANCY.md §4.4 names the Org Owner for export, while AUTHORIZATION.md §2.1 also allows `org_admin` to export. Confirm which applies before implementation.

### 4.3 Whole-tenant erasure, mapped to TENANCY.md §4.4

**Before starting:** verify the requester's authority, confirm the organisation and tenant IDs, offer an export, check legal holds and disputes, and revoke connected OAuth tokens and webhooks. Record the request in `data_lifecycle_requests`.

1. Remove the reverse-proxy route and stop and destroy the tenant's containers ([TENANCY.md §4.4](TENANCY.md), erasure step 1).
2. Drop the tenant PostgreSQL database `relvo_t_<id>` and role `role_t_<id>` (step 2).
3. Delete all objects in the tenant's dedicated R2 bucket and all export artefacts (step 3). Include object versions and incomplete uploads if applicable.
4. Delete Redis data and remove backup access (step 4). If backups use a per-tenant encryption key, delete that tenant's backups immediately and destroy the key. If backups share a regional key, keep only the encrypted backups until the 30-day window ends, exclude the tenant from normal restores, and reapply the erasure after any restore. Delete local backup staging copies and restore copies. Delete or expire the tenant's copies in the separate backup bucket, including file backups under `files/current` and `files/changed` ([BACKUP-RESTORE.md §6](BACKUP-RESTORE.md)); file backups do not currently use a client-side per-tenant key.
5. Delete or anonymise control-plane personal data that is no longer needed; retain legally required invoicing and tax records with CRM personal data removed; record an erasure certificate (step 5).

**After:** request deletion from subprocessors where their copies remain, handle enabled apps and embeddings or vectors if AI is later enabled, and send the customer confirmation. If a restore is performed, check the erasure log first and reapply deletions before reopening access. Verify with the tests in [TENANCY.md §6](TENANCY.md), item 5. None of these production erasure tests has been recorded as run.

### 4.4 Complaints

Relvo must give people a way to make a data-protection complaint. Under section 164A of the Data Protection Act 2018, acknowledge a UK complaint within 30 days, investigate appropriately, keep the person informed and communicate the outcome. Source: [ICO complaint information](https://ico.org.uk/for-the-public/how-to-make-a-data-protection-complaint/). The Information Commission took over from the Information Commissioner's Office on 30 September 2026; the regulator continues to be known as the ICO ([ICO notice](https://ico.org.uk/about-the-ico/media-centre/news-and-blogs/2026/09/ico-governance-changes-confirmed-for-30-september-2026/)). People may also complain to the [ICO](https://ico.org.uk/make-a-complaint/) or to an EU supervisory authority ([EDPB list of members](https://www.edpb.europa.eu/about-edpb/our-members_en)).

## 5. Personal data breaches

This section adds detail to the [incident response runbook](runbooks/INCIDENT-RESPONSE.md). A personal data breach includes loss of confidentiality, integrity or availability.

1. **Record and contain.** Record the time Relvo became aware, in UTC. Assign an incident lead (not yet named). Contain the incident and preserve evidence.
2. **Assess.** Identify affected tenants, categories and approximate numbers of people and records, likely consequences, and mitigation. Record the decision whether or not notification is required.
3. **Relvo as processor.** Notify each affected customer without undue delay after becoming aware (Article 33(2)). Proposed contractual target: within 24 hours of becoming aware, with further information as it becomes available. Help the customer meet its own deadlines. The customer, as controller, decides whether to notify a regulator and individuals.
4. **Relvo as controller — UK.** Notify the ICO without undue delay and, where feasible, within 72 hours of becoming aware, unless the breach is unlikely to result in a risk to individuals. Explain any delay. Provide information in phases if necessary (Article 33). Source: [ICO — 72 hours](https://ico.org.uk/for-organisations/advice-for-small-organisations/72-hours-how-to-respond-to-a-personal-data-breach/).
5. **Relvo as controller — EU.** If the EU GDPR applies, notify the lead supervisory authority within 72 hours under the same risk test, **if Relvo has a main establishment in the EU and the one-stop-shop mechanism applies** (Articles 4(16) and 56). A UK-only operator with no EU establishment does not get a lead authority merely by appointing an EU representative. In that case, assess notification to the authority in each affected Member State. If both regimes apply, parallel notifications to the ICO and EU authorities may be needed. Source: [EDPB Guidelines 9/2022](https://www.edpb.europa.eu/documents/guidelines/guidelines-92022-on-personal-data-breach-notification-under-gdpr_en).
6. **Individuals.** If the breach is likely to result in a high risk, tell affected individuals without undue delay in clear language, unless an Article 34 exception applies.
7. **Close.** Keep the breach record, review causes and update controls.

## 6. International transfers

- **UK to EEA:** UK adequacy regulations cover the EEA. Confirm they remain in force. [ICO adequacy regulations](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/international-transfers/adequacy-regulations).
- **EEA to UK:** The European Commission renewed the UK adequacy decisions on 19 December 2025; they run until 27 December 2031 unless changed. Monitor their status. [European Commission adequacy decisions](https://commission.europa.eu/law/law-topic/data-protection/international-dimension-data-protection/adequacy-decisions_en).
- **UK to other countries without adequacy:** use the ICO's **International Data Transfer Agreement (IDTA)**, or the **UK Addendum** to the EU SCCs, and complete the applicable transfer risk assessment. [ICO IDTA and Addendum](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/international-transfers/appropriate-safeguards/what-are-standard-data-protection-clauses-the-uk-idta-and-the-addendum/).
- **EEA to other countries without adequacy:** use the **EU Standard Contractual Clauses** adopted by Commission Implementing Decision (EU) 2021/914, choosing the module that matches the parties (usually Module 2, controller to processor, or Module 3, processor to processor). Carry out a transfer impact assessment and add supplementary measures where needed. [EU SCCs](https://eur-lex.europa.eu/eli/dec_impl/2021/914/oj), [EDPB recommendations 01/2020](https://www.edpb.europa.eu/documents/recommendation/recommendations-012020-on-measures-that-supplement-transfer-tools-to_en).
- **US recipients:** the EU-US Data Privacy Framework and its UK Extension may be used only for a recipient whose active certification covers the data. Check the [Data Privacy Framework list](https://www.dataprivacyframework.gov/) and keep a fallback.
- Remote access by support staff from another country can be a transfer. Assess access as well as storage.

Planned locations ([TENANCY.md §5](TENANCY.md), [INFRASTRUCTURE.md §4](INFRASTRUCTURE.md)): the pilot control plane and `uk-lon` CRM databases are planned for the UK. Cloudflare R2 has no UK-only jurisdiction; EU-jurisdiction R2 buckets are proposed for files and backups, subject to legal review. Do not promise UK-only storage. An `eu-fra` cell is planned for later; the control plane remains in the UK unless it is moved or replicated, so do not promise EU-only processing before then.

## 7. DPIA triggers

Screen every new or materially changed processing activity before release. Carry out a DPIA under Article 35 before starting if the processing is likely to result in a high risk. Record screening decisions, including negative ones.

Proposed Relvo triggers:

- AI features that read, summarise, score or generate content from CRM data, or any use of customer data to train models.
- Lead finding, enrichment, scraping or combining data from several sources about people who did not provide it directly.
- Automated outreach, profiling, lead scoring, or decisions with significant effects.
- Call recording or transcription (RingDong or other telephony), and bulk email or WhatsApp synchronisation.
- Processing special category or criminal offence data, children's data, or data about vulnerable people.
- Large-scale processing, systematic monitoring, new tracking or analytics.
- A new subprocessor arrangement, region or access model that materially changes risk, including the first pilot with real customer data.

For processing on behalf of customers, Relvo assists the customer with its DPIA and may complete its own assessment of the feature. If high residual risk remains, consult the relevant supervisory authority before starting (Article 36). No DPIA has been completed for this pack.

Sources: [ICO DPIAs](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/accountability-and-governance/data-protection-impact-assessments-dpias/), [EDPB guidance on DPIAs for high-risk processing](https://www.edpb.europa.eu/documents/guideline/data-protection-impact-assessments-high-risk-processing_en).

## 8. Records of processing (Article 30)

Keep a written record, even if a small-organisation exemption might be argued, because most of this processing is regular. Owner of all entries: **[PRIVACY OWNER — TO BE ASSIGNED]**. Transfer safeguards are listed per provider in [SUBPROCESSORS.md](legal/SUBPROCESSORS.md); retention is in section 3. Planned security measures are in Annex 2 of the [DPA](legal/DATA-PROCESSING-AGREEMENT.md).

### 8.1 Relvo as controller (Article 30(1))

| ID | Purpose | Data subjects | Personal data | Recipients |
| --- | --- | --- | --- | --- |
| C1 | Account registration and organisation management | Customer owners, admins, invited users | Names, emails, organisation, roles, authentication data | Hosting provider, Cloudflare, Resend |
| C2 | Billing and accounting | Billing contacts, sole traders | Billing details, VAT numbers, invoices, usage, payment status | Hosting provider, Stripe, accountant |
| C3 | Security, service operation and abuse prevention | Users, website visitors, Relvo admins | IP addresses, device and session data, audit logs | Hosting provider, Cloudflare, Better Stack (proposed) |
| C4 | Support, rights requests and complaints | Users, requesters | Contact details, correspondence, request records | Hosting provider, email provider, support tool |
| C5 | Relvo marketing and sales | Prospects, customers | Business contact details, preferences, suppression list | Email or marketing provider (not chosen) |
| C6 | Administration by Relvo personnel | Staff and contractors | Admin account and activity records | Hosting provider, Cloudflare |

### 8.2 Relvo as processor (Article 30(2))

| ID | Controller | Processing | Categories of data | Recipients and transfers |
| --- | --- | --- | --- | --- |
| P1 | Each customer, listed in the control-plane organisation register | Hosting, storing, retrieving, synchronising, backing up, exporting and deleting CRM data | Identifiers and contact details of the customer's contacts, leads, customers, suppliers and staff; communications; attachments; any other content the customer uploads | Hosting provider, Cloudflare/R2, Resend (for CRM emails sent through it), Better Stack if logs contain such data |
| P2 | Each customer requesting support | Time-limited, customer-approved troubleshooting | Whatever data is within the approved support scope | Authorised Relvo personnel |
| P3 | Each customer enabling an optional app (future) | Outreach, enrichment, messaging, voice or AI processing as configured | CRM records and communications selected by the customer | Only providers added to the subprocessor list before enablement |

Source: [ICO documentation](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/accountability-and-governance/documentation/).

## 9. Open questions for counsel

1. What is the contracting legal entity, and does it need to pay the ICO data protection fee? ([ICO fee](https://ico.org.uk/for-organisations/data-protection-fee/))
2. Before offering the service in the EU, does Relvo need an EU representative under Article 27? With no EU establishment, there is no lead EU supervisory authority.
3. Is a data protection officer required under Article 37, or will Relvo appoint a privacy contact only?
4. Are the proposed role allocations correct, particularly for account users, security logs, support, Stripe, lead enrichment and AI?
5. Are the proposed retention periods appropriate, especially for append-only audit logs and backups?
6. Which transfer terms and assessments are needed for Cloudflare R2 and the other providers, and has each provider DPA actually been accepted?
7. Is a DPIA needed before the first pilot, and which features should remain disabled?
