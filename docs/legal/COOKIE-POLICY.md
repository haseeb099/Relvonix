> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — Cookie policy

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

Operator: **[LEGAL ENTITY NAME — TO BE CONFIRMED]**. Contact: **[PRIVACY CONTACT EMAIL — TO BE CONFIRMED]**.

## 1. What this policy covers

This policy covers cookies and similar technologies, such as local storage, session storage and tracking pixels, on the Relvo website, customer portal and hosted CRM.

## 2. Current position

Relvo has not yet deployed a public service. **No complete scan of cookies or browser storage has been carried out.** The table below describes technologies expected from the design and a limited source search. It must be replaced or completed with the actual names, providers and lifetimes after scanning the release build.

| Name | Provider | Purpose | Category | Duration |
| --- | --- | --- | --- | --- |
| Session cookie(s), exact names to be recorded | Relvo customer portal | Keep users signed in. Designed as HttpOnly, Secure, SameSite=Lax cookies ([AUTHORIZATION.md §5](../AUTHORIZATION.md)) | Strictly necessary (to verify) | To be recorded |
| CSRF token or related storage | Relvo | Protect account actions against forged requests | Strictly necessary (to verify) | To be recorded |
| Admin session cookie(s) | Relvo admin console | Sign in Relvo administrators | Strictly necessary (to verify) | Designed maximum 8 hours; 30-minute idle timeout |
| CRM authentication and local storage | Relvo CRM, built on Twenty | Keep CRM users signed in and store application state. The core source uses browser local storage, including for session and view state | To be classified item by item | Until sign-out or deletion, to be verified |
| Theme, language and display preferences | Relvo CRM | Remember user display choices, if stored | Preferences (to verify) | To be recorded |
| Cloudflare security cookies, actual names to be recorded | Cloudflare | Deliver and protect traffic through the planned edge proxy | Security (to verify) | To be recorded |
| Stripe checkout and customer portal | Stripe | Process payments on Stripe-hosted pages | Determined after scanning | See Stripe's pages; to be recorded |
| Analytics and advertising | None planned | Not applicable | Not applicable | Not applicable |

No Relvo analytics or advertising cookies are planned for the pilot. This has not been verified by a scan. Optional apps, embedded content and email open or click tracking may add technologies and must be assessed before enablement.

## 3. Consent and choices

Strictly necessary technologies are used only to transmit a communication or to provide a service the user explicitly requests, subject to verification.

For any technology that requires consent, Relvo will ask before setting or reading it. Users will be able to refuse as easily as accept, and to change or withdraw their choice through **[COOKIE SETTINGS LINK — TO BE IMPLEMENTED]**. Optional technologies will remain off until the user chooses otherwise.

The UK Data (Use and Access) Act 2025 added some exceptions to PECR, including for certain statistical and appearance purposes, subject to conditions such as providing clear information and a simple way to object. Those UK exceptions do not automatically apply in the EU. This draft takes the simpler approach of asking for consent for non-essential analytics in both the UK and the EU, unless counsel decides otherwise.

Users can also block or delete cookies and site data in their browser settings. Blocking necessary technologies may prevent sign-in.

## 4. Checklist before publication

- [ ] Scan the website, portal, CRM, checkout and status pages in a fresh browser, before and after login, and before and after consent.
- [ ] Record cookies, local storage, session storage, IndexedDB, third-party requests and email tracking.
- [ ] Classify each item and record its duration.
- [ ] Confirm that non-essential items do not run before consent.
- [ ] Repeat after adding integrations or changing the upstream CRM.

## References

- [ICO guidance on storage and access technologies](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guidance-on-the-use-of-storage-and-access-technologies/about-this-guidance/) and [ICO exceptions](https://ico.org.uk/for-organisations/direct-marketing-and-privacy-and-electronic-communications/guidance-on-the-use-of-storage-and-access-technologies/what-are-the-exceptions)
- [PECR regulation 6](https://www.legislation.gov.uk/uksi/2003/2426/regulation/6)
- [ePrivacy Directive 2002/58/EC, Article 5(3)](https://eur-lex.europa.eu/eli/dir/2002/58/oj)
- [EDPB Guidelines 2/2023 on the technical scope of Article 5(3)](https://www.edpb.europa.eu/our-work-tools/our-documents/guidelines/guidelines-22023-technical-scope-art-53-eprivacy-directive_en)
