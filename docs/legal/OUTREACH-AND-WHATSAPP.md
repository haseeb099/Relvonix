> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — Outreach and WhatsApp: PECR and EU ePrivacy notes

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

These notes apply to the planned Relvo Sales Outreach, Lead Finder, Marketing and WhatsApp Business apps, the upstream WhatsApp app, and any future voice app. They also apply to Relvo's own marketing. These apps are not approved for release. The customer will usually be the controller for messages it sends to its contacts, and Relvo its processor. If Relvo supplies lead data or decides who receives messages, reassess those roles.

## 1. UK: PECR and UK GDPR

The Privacy and Electronic Communications Regulations 2003 apply alongside the UK GDPR. Having a lawful basis under the UK GDPR does not replace a PECR requirement, and vice versa.

| Channel | UK position | Proposed product control |
| --- | --- | --- |
| Marketing email, SMS and similar electronic messages to **individual subscribers** | Prior consent is required, or a valid soft opt-in. Individual subscribers include sole traders and some partnerships. | Block sending unless consent or soft opt-in evidence is recorded. |
| Marketing email to **corporate subscribers** | PECR's consent rule for electronic mail does not apply to corporate subscribers, such as companies, LLPs and Scottish partnerships. UK GDPR still applies to personal data, such as a named employee's work email. | Record the basis (usually a legitimate interests assessment), provide privacy information, and allow opt-out. |
| Unknown recipient type | Do not assume the recipient is a corporate subscriber. | Treat unknown recipients as individual subscribers. |
| Live marketing calls | Screen against TPS and CTPS and respect objections, unless the specific consent exception applies. Identify the caller. | If voice outreach is added, require screening before dialling. |
| Automated marketing calls | Require prior consent. | Disable automated marketing calls unless separately reviewed. |

**Soft opt-in.** The existing-customer soft opt-in is limited. Broadly, the sender must have obtained the details during a sale or negotiations for a sale of its own products or services, market its own similar products or services, and have offered a simple free opt-out when collecting the details and in every message. A purchased or scraped list does not qualify. The charitable soft opt-in added by the Data (Use and Access) Act 2025 is not relevant to ordinary commercial outreach.

**Every marketing message.** Identify the sender, do not conceal or disguise identity, and provide a valid address for opt-out requests. Honour opt-outs promptly; an objection to direct marketing is absolute under GDPR Article 21.

**Indirect collection.** For enriched or purchased leads, the customer needs to provide Article 14 privacy information, generally within one month or at the first communication if earlier, unless an exception applies.

Sources:
- [ICO: business-to-business marketing](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/business-to-business-marketing/)
- [ICO: direct marketing using electronic mail](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guidance-on-direct-marketing-using-electronic-mail/)
- [ICO: live direct marketing calls](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guidance-on-direct-marketing-using-live-calls/what-are-the-rules-on-live-direct-marketing-calls)
- [PECR 2003](https://www.legislation.gov.uk/uksi/2003/2426/contents)
- [ICO: right to be informed](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/individual-rights/individual-rights/right-to-be-informed/)

## 2. EU: ePrivacy Directive and national law

- **Article 13 of Directive 2002/58/EC** requires prior consent for direct marketing by email or equivalent electronic messages, with a limited existing-customer exception similar to the UK soft opt-in. The sender's identity must not be disguised, and a valid address for ending communications must be provided.
- The Directive is implemented by each Member State. Protection for legal persons differs: some countries allow certain B2B electronic marketing, while others require consent for businesses as well. UK rules for corporate subscribers must not be applied automatically to EU recipients.
- **Article 5(3)** covers storing information on, or accessing information from, a user's device. Email tracking pixels and similar tracking need assessment. Consent must meet the GDPR standard: freely given, specific, informed and unambiguous.
- The GDPR applies in parallel, including transparency, legitimate interests, objections and rules on profiling.

Proposed default: require recorded prior consent for marketing email, SMS and WhatsApp to recipients in every EU country. Relax this only for a specific country after local legal advice. Before EU launch, create a country table covering at least the countries where customers operate.

Counsel should also check the status of any EU reforms, including proposals affecting the ePrivacy rules, at the time of launch. Do not assume a proposal is in force.

Sources:
- [Directive 2002/58/EC](https://eur-lex.europa.eu/eli/dir/2002/58/oj)
- [EDPB Guidelines 05/2020 on consent](https://www.edpb.europa.eu/documents/guideline/guidelines-052020-on-consent-under-regulation-2016679_en)
- [EDPB Guidelines 2/2023 on Article 5(3)](https://www.edpb.europa.eu/our-work-tools/our-documents/guidelines/guidelines-22023-technical-scope-art-53-eprivacy-directive_en)
- [EDPB list of supervisory authorities](https://www.edpb.europa.eu/about-edpb/our-members_en)

## 3. WhatsApp

WhatsApp is a future integration. Meta is not yet a Relvo subprocessor; first determine whether Relvo engages Meta on the customer's behalf or the customer connects its own WhatsApp Business account.

- WhatsApp's Business Messaging Policy requires that the person has provided their phone number or username and has given opt-in permission to receive subsequent messages or calls from the business. The business must respect requests to stop.
- Outside the 24-hour customer service window, which resets when the user sends a message, a business may send only approved message templates, used for their designated purpose.
- Having a phone number in the CRM, or receiving a message once, is not by itself permission to send marketing.
- WhatsApp approval of an opt-in or template does not establish that PECR, national ePrivacy law or the GDPR is satisfied. Treat WhatsApp marketing as electronic direct marketing under those laws.
- The official WhatsApp Business Platform is the planned route. Do not support unofficial WhatsApp clients.
- Messages and media synchronised into Relvo are personal data. Include them in export, retention and deletion, and assess international transfers before enabling the app.

Sources:
- [WhatsApp Business Messaging Policy](https://whatsappbusiness.com/policy/)
- [Meta: get opt-in for WhatsApp](https://developers.facebook.com/documentation/business-messaging/whatsapp/getting-opt-in/)

## 4. Proposed controls and release checks

All checks below are **not started**.

- [ ] Store, per contact and channel, the source of the data, country, subscriber type, lawful basis, and consent or soft opt-in evidence (wording, date, source).
- [ ] Check suppression lists immediately before each send, across sequences and retries.
- [ ] Include sender identity and an easy unsubscribe method in every marketing email; support STOP-style opt-outs for WhatsApp.
- [ ] Keep suppression data minimal and prevent imports from reactivating suppressed contacts.
- [ ] Separate service messages from marketing; do not mix marketing into transactional messages.
- [ ] Disable email open and click tracking by default pending review.
- [ ] Require customer administrators to approve campaigns and imports; apply sending limits.
- [ ] Complete DPIA screening for lead finding, enrichment, automated sequencing and WhatsApp.
- [ ] Add each provider to the [subprocessor list](SUBPROCESSORS.md) or document why it is a customer-directed recipient.
- [ ] Test the above with synthetic data before release.
