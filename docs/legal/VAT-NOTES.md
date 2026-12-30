> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — VAT notes for UK and EU B2B SaaS

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

> **NEEDS REVIEW BY AN ACCOUNTANT OR VAT ADVISER before any live billing.** These are preliminary notes, not tax advice. No VAT treatment has been approved or configured.

Assumptions: a UK business, **[LEGAL ENTITY NAME — TO BE CONFIRMED]**, sells hosted CRM subscriptions mainly to businesses. Proposed prices are in GBP excluding VAT ([BILLING.md](../BILLING.md)). EUR pricing is planned later. Relvo's VAT registration status is unknown.

## 1. Summary scenarios to review

| Customer | Likely starting point | Questions for the accountant |
| --- | --- | --- |
| UK business | If Relvo is VAT-registered, charge UK VAT, normally at the standard rate of 20%. If Relvo is not registered, it cannot charge VAT. | When must or should Relvo register? Are trial, setup and usage charges treated the same way? |
| EU business with a valid VAT number | Under the general B2B rule, the place of supply is where the business customer belongs. The customer normally accounts for VAT under the **reverse charge**, and Relvo does not charge UK VAT. | What evidence and invoice wording are required? Does any Relvo presence create a fixed establishment? |
| EU business without a VAT number, for example a small business below its local threshold | B2B treatment may still apply if the customer is a taxable person and acts as a business. | What alternative evidence is sufficient? Should Relvo block these sales at launch or route them to manual review? |
| EU consumer, or a buyer whose business status cannot be shown | Electronically supplied services are generally taxed where the consumer belongs, at that country's rate. | The service is intended for businesses. Decide whether to refuse consumer sales entirely. |
| Non-EU customer outside the UK | General B2B rule usually places the supply where the business customer belongs. | Review before accepting such customers. |
| Overseas suppliers charging Relvo (hosting, software, AI) | Relvo may need to account for UK reverse-charge VAT on services received from abroad. | Account for incoming services as well. HMRC announced that, from 1 April 2027, this reform is due to limit the reverse charge to UK VAT-registered customers, subject to legislation; otherwise the overseas supplier would account for any UK VAT due. Check its timing and effect. |

## 2. UK registration and records

- GOV.UK states that a business must register for VAT if its VAT taxable turnover is more than **£90,000**, and may register voluntarily below that. Confirm the threshold and which overseas sales count towards it. [GOV.UK when to register for VAT](https://www.gov.uk/register-for-vat). The requirement also applies if the business expects its taxable turnover to go over £90,000 in the next 30 days.
- VAT-registered businesses generally must keep digital records and use Making Tax Digital. VAT records must generally be kept for at least 6 years, or 10 years when using the VAT One Stop Shop (OSS). [GOV.UK keeping VAT records](https://www.gov.uk/charge-reclaim-record-vat/keeping-vat-records), [HMRC record retention](https://www.gov.uk/hmrc-internal-manuals/compliance-handbook/ch15100).
- Place of supply: [GOV.UK place of supply of services](https://www.gov.uk/guidance/vat-how-to-work-out-your-place-of-supply-of-services) and [VAT Notice 741A](https://www.gov.uk/guidance/vat-place-of-supply-of-services-notice-741a).
- Invoice requirements: [GOV.UK VAT invoices](https://www.gov.uk/invoicing-and-taking-payment-from-customers/invoices-what-they-must-include). Confirm whether reverse-charge invoices should say "Reverse charge" or another phrase.
- Services received from abroad: [GOV.UK VAT on services from abroad](https://www.gov.uk/vat-on-services-from-abroad), [HMRC reform of the reverse charge on services received from abroad](https://www.gov.uk/government/publications/reverse-charge-on-supplies-received-from-abroad/reform-of-the-business-to-business-reverse-charge-for-supplies-of-services-from-overseas), [Revenue and Customs Brief 17 (2026)](https://www.gov.uk/government/publications/revenue-and-customs-brief-17-2026-vat-reverse-charge-on-services-received-from-abroad/vat-reverse-charge-on-services-received-from-abroad).

## 3. EU reverse charge

- Under Articles 44 and 196 of the EU VAT Directive, a service supplied by a non-established supplier to a taxable business is generally taxed where the customer is established, and the customer accounts for the VAT. [Council Directive 2006/112/EC](https://eur-lex.europa.eu/eli/dir/2006/112/oj).
- Collect the customer's legal name, country, billing address and VAT number. Validate EU VAT numbers through [VIES](https://ec.europa.eu/taxation_customs/vies/) at signup and periodically, and store the validation result and date.
- If validation fails, do not silently apply reverse charge. Hold the transaction or follow an agreed fallback.
- Stripe Tax can help calculate tax, but confirm its configuration, product tax codes and registrations with the accountant. Stripe does not remove Relvo's responsibility for correct returns.

## 4. OSS

- The EU **One Stop Shop (OSS)** lets a supplier register in one Member State and declare VAT on certain cross-border sales to **non-taxable customers** (mainly consumers).
- A UK supplier without an EU establishment would generally use the **non-Union OSS** for electronically supplied services to EU consumers, as an alternative to registering in each relevant country.
- OSS is generally **not** the mechanism for B2B supplies that the customer accounts for under reverse charge. The EU-wide €10,000 threshold for cross-border consumer sales is intended for suppliers established in only one EU Member State; do not assume it helps a UK supplier.
- Determine whether any EU sale creates a local registration obligation, and confirm return frequency and record-keeping periods.

Sources: [European Commission One Stop Shop](https://vat-one-stop-shop.ec.europa.eu/one-stop-shop_en), [register for OSS](https://vat-one-stop-shop.ec.europa.eu/one-stop-shop/register-oss_en), [GOV.UK digital services to consumers](https://www.gov.uk/guidance/the-vat-rules-if-you-supply-digital-services-to-private-consumers).

## 5. Other points for the accountant

1. Currency conversion for EUR invoices and UK VAT returns.
2. Credit notes, refunds, proration, disputes and bad-debt relief.
3. Tax point for subscriptions, trials and annual prepayments.
4. Marketplace apps, bundled usage charges and whether Relvo sells as principal or agent.
5. Northern Ireland, and any difference between EU Member States.
6. EU electronic invoicing and digital reporting changes that may affect B2B invoices.
7. Whether prices shown to small businesses must be described differently.

Keep Stripe in test mode until this review is complete.
