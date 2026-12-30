> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — Subprocessors

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

Operator: **[LEGAL ENTITY NAME — TO BE CONFIRMED]**. This list is part of the [Data Processing Agreement](DATA-PROCESSING-AGREEMENT.md).

**Status:** all entries are planned. No provider is recorded here as contracted or approved for production. Public pages were checked on 30 Dec 2026. A provider publishing a DPA does not mean Relvo has accepted it. Recheck every page, accept and retain each DPA, and complete transfer assessments before sending personal data.

## 1. Planned providers

| Name | Status | Purpose | Personal data | Location | Transfer mechanism |
| --- | --- | --- | --- | --- | --- |
| Cloudflare | Planned | DNS, edge proxy, TLS and web application firewall; optionally Cloudflare Access for the admin console | IP addresses, request metadata, and any traffic passing through the proxy, which may include account and CRM content | Global network; Cloudflare and its subprocessors may process data outside the UK and EEA, including in the United States | For restricted transfers, Cloudflare's DPA provides for the Data Privacy Framework where applicable, otherwise EU SCCs (Modules 2 and 3) and the UK Addendum. Record which applies and complete a transfer assessment. |
| Cloudflare R2 | Planned | Dedicated per-customer bucket for files and attachments; separate backup and export storage | CRM attachments, database backups, exports | EU-jurisdiction buckets proposed. R2 offers `eu`, `us` and `fedramp` jurisdictions; there is no UK-only jurisdiction. Location hints are best effort. Provider access may still occur from other countries. | UK to EU: UK adequacy regulations for the EEA. Any access outside the UK/EEA: as for Cloudflare above. |
| [VPS / HOSTING PROVIDER — TO BE CHOSEN] | Not chosen | Hosts the control plane, dedicated CRM servers and workers, PostgreSQL and Redis | All account data and CRM data | UK for the pilot (`uk-lon` proposed); later an EU cell (`eu-fra` proposed) | To be determined. If the provider or its support staff are outside the UK/EEA: adequacy, UK IDTA or UK Addendum, and EU SCCs, as applicable. |
| Stripe | Planned; development uses test mode | Checkout, subscriptions, invoices, tax calculation and payment portal | Billing contact name, email, billing address, organisation, VAT number, subscription and invoice data, payment details entered on Stripe's hosted pages | Stripe lists providers and affiliates in multiple countries, including the United States | Stripe's DPA incorporates a Data Transfers Addendum: Data Privacy Framework where applicable, EU SCCs and UK Addendum as fallbacks. |
| Resend | Planned; SMTP is an alternative | Account verification, invitations, billing notices, and CRM emails if sent through Resend | Sender and recipient names and email addresses, message subject and content, delivery events | Primary processing is in the United States; Resend's published subprocessor list places its providers in the USA | Data Privacy Framework and UK Extension as stated by Resend; EU SCCs; UK Addendum. Check certification and complete a transfer assessment. |
| Better Stack | Proposed monitoring; not enabled | Uptime checks, heartbeats, logs, alerts, status page | Tenant hostnames, possibly IP addresses, operational logs and incident data; logs may accidentally contain personal data | United States and other locations; its published list includes global, US and German providers | Data Privacy Framework and UK Extension where applicable; otherwise EU SCCs and UK Addendum under its DPA. |
| [AI PROVIDER(S) — TO BE CHOSEN] | Future; disabled | Optional AI features | Prompts and CRM content needed for the requested feature, and generated output | Unknown until chosen | Unknown. Do not enable until a DPA, transfer mechanism and assessment, data-retention and no-training terms, and DPIA screening are complete. |

## 2. Provider publications

| Provider | DPA and subprocessor pages | Notes from review |
| --- | --- | --- |
| Cloudflare | [Customer DPA](https://www.cloudflare.com/cloudflare-customer-dpa/) · [Sub-processors](https://www.cloudflare.com/gdpr/subprocessors/) · [R2 data location](https://developers.cloudflare.com/r2/reference/data-location/) | DPA version 6.4, effective 3 April 2026. The sub-processor list itself did not render in the retrieved page; review the full list before approval. |
| Stripe | [DPA](https://stripe.com/legal/dpa) · [DPA FAQs](https://stripe.com/legal/dpa/faqs) · [Service providers, sub-processors and affiliates](https://stripe.com/legal/service-providers) · [Privacy Center](https://stripe.com/legal/privacy-center) | Mainly relates to Relvo's own billing data, for which Relvo is controller. Stripe may act as an independent controller for some purposes. Listed for transparency. |
| Resend | [DPA](https://resend.com/legal/dpa) · [Subprocessors](https://resend.com/legal/subprocessors) | Contracting entity named in the DPA: Plus Five Five, Inc. Subprocessor list updated 9 Dec 2026; it includes AI and analytics providers. Ask what data those providers receive and whether any can be disabled. |
| Better Stack | [DPA](https://betterstack.com/dpa) · [DPA schedules, including subprocessors](https://betterstack.com/dpa/schedules) | Schedules updated 28 Dec 2026; they include AI services. Check which optional features are enabled and redact logs. |
| Hosting provider | Not available | Select a provider and obtain its DPA, subprocessor list, data-centre location and support-access locations. |
| AI providers | Not available | No provider selected. |

## 3. Other services to assess before use

These are not authorised subprocessors under this draft.

| Service | Why it needs assessment |
| --- | --- |
| Alternative SMTP provider | Named as an email fallback in [SAAS-ARCHITECTURE.md](../SAAS-ARCHITECTURE.md); not chosen. |
| Sentry | Optional error reporting mentioned in [MONITORING.md](../MONITORING.md); not enabled. |
| Google and Microsoft email and calendar services | Planned optional integrations in the Notion commercial specification. Determine whether each is a Relvo subprocessor or a service the customer connects directly. |
| AI, Exa and other enrichment or verification providers, RingDong, Meta / WhatsApp | Future apps. Keep disabled until assessed. See [outreach and WhatsApp notes](OUTREACH-AND-WHATSAPP.md). |
| Marketplace apps and customer-configured webhooks | See [application inventory](../APPLICATION-INVENTORY.md). Assess each app before making it available. |
| GitHub, development tools and Notion | Used for source code and project management. Customer personal data must not be placed in these tools. If that changes, assess them and add them here where required. |
| Cloud KMS, Vault or Infisical | Future production secrets management options in [SAAS-ARCHITECTURE.md](../SAAS-ARCHITECTURE.md); not chosen. The pilot design uses SOPS and age. Assess access and transfers if a hosted service is selected. |
| Support, accounting and email mailbox providers | Not chosen; may receive account or support data. |

## 4. Changes

Relvo proposes to give customers at least **30 days'** notice by email to the organisation owner before a new subprocessor processes customer personal data, with a right to object as set out in the [DPA](DATA-PROCESSING-AGREEMENT.md). Record each change below.

| Date | Change |
| --- | --- |
| 30 Dec 2026 | Initial draft. No production providers approved. |
