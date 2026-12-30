> # DRAFT — NOT LEGAL ADVICE — requires review by a qualified UK/EU lawyer before use

# Relvo CRM — Data Processing Agreement

> Version: draft for review, 30 Dec 2026. Not approved for publication or customer use. Bracketed items are unresolved. Nothing in this document is a statement that Relvo complies with any law or holds any certification.

This draft Data Processing Agreement ("DPA") is between **[CUSTOMER LEGAL NAME]** ("Customer") and **[LEGAL ENTITY NAME — TO BE CONFIRMED]**, [registered address], United Kingdom ("Relvo"). It supplements the [Terms of Service](TERMS-OF-SERVICE.md) and any order form (together, the "Agreement").

It is intended to contain the terms required by **Article 28 of the UK GDPR** and **Article 28 of Regulation (EU) 2016/679 (EU GDPR)**. References to "Data Protection Law" include both, as applicable, the Data Protection Act 2018 as amended, and other applicable data protection laws. Terms such as controller, processor, personal data, processing and personal data breach have the meanings given by those laws. [UK GDPR Article 28](https://www.legislation.gov.uk/eur/2016/679/article/28) · [EU GDPR](https://eur-lex.europa.eu/eli/reg/2016/679/oj) · [ICO contracts and liabilities](https://ico.org.uk/for-organisations/uk-gdpr-guidance-and-resources/controllers-and-processors/) · [European Commission standard contractual clauses between controllers and processors](https://commission.europa.eu/publications/standard-contractual-clauses-controllers-and-processors-eueea_en)

## 1. Roles and scope

1.1 The Customer is the controller, or a processor acting for a controller, and Relvo is the processor, or subprocessor, of personal data that Relvo processes to provide the hosted Relvo CRM service ("Customer Personal Data").

1.2 If the Customer is a processor, it confirms that its instructions are authorised by the relevant controller. Relvo's obligations apply for the benefit of that controller as required by Article 28(4).

1.3 Relvo acts as a separate controller for its own account, billing and business-administration data, as described in the [Privacy Notice](PRIVACY-NOTICE.md).

1.4 The subject matter, duration, nature, purpose, types of personal data and categories of data subjects are set out in Annex 1 (Article 28(3)).

1.5 The Customer is responsible for the lawfulness of Customer Personal Data and of its instructions, including lawful basis, notices to individuals, and conditions for special category or criminal offence data.

## 2. Documented instructions — Article 28(3)(a)

2.1 Relvo shall process Customer Personal Data only on the Customer's documented instructions, including for transfers to a third country or international organisation, unless UK law or the law of the Union or a Member State to which Relvo is subject requires otherwise. In that case Relvo shall inform the Customer of that legal requirement before processing, unless the law prohibits such information on important grounds of public interest.

2.2 The Agreement, this DPA, the Customer's configuration of the service, and further written instructions agreed by the parties are the documented instructions.

2.3 Relvo shall immediately inform the Customer if, in its opinion, an instruction infringes the UK GDPR, the EU GDPR or other applicable data protection provisions (Article 28(3), final paragraph). Relvo may suspend the affected processing until the Customer confirms or changes the instruction.

2.4 Relvo shall not use Customer Personal Data for its own purposes, sell it, or use it to train artificial intelligence models for its own purposes.

2.5 If UK or EU law determines that Relvo infringes the applicable GDPR by determining the purposes and means of processing, Article 28(10) applies.

## 3. Confidentiality — Article 28(3)(b)

Relvo shall ensure that persons authorised to process Customer Personal Data have committed themselves to confidentiality or are under an appropriate statutory obligation of confidentiality, and that access is limited to those who need it.

## 4. Security — Article 28(3)(c)

Relvo shall take all measures required by Article 32, taking into account the state of the art, costs, and the nature, scope, context and purposes of processing and the risk to individuals. The planned measures are listed in Annex 2. Relvo may update them provided the update does not materially reduce the overall protection of Customer Personal Data. [Before signing, verify that Annex 2 describes measures actually in place.]

## 5. Subprocessors — Articles 28(2), 28(3)(d) and 28(4)

5.1 The Customer gives general written authorisation for Relvo to engage the subprocessors listed in the [Subprocessor list](SUBPROCESSORS.md). [Alternative for counsel: specific authorisation.]

5.2 Relvo shall inform the Customer by email to its organisation owner at least **30 days** before adding or replacing a subprocessor.

5.3 The Customer may object on reasonable data-protection grounds within that period by writing to Relvo. The parties shall work in good faith to resolve the objection, for example by disabling the optional feature concerned. If they cannot, the Customer may terminate the affected service or the Agreement before the new subprocessor begins processing, by written notice, and receive a pro-rata refund of prepaid fees for the unused period.

5.4 Relvo shall impose on each subprocessor, by contract, the same data protection obligations as those set out in this DPA, in particular sufficient guarantees to implement appropriate technical and organisational measures.

5.5 If a subprocessor fails to fulfil its data protection obligations, Relvo remains fully liable to the Customer for the performance of that subprocessor's obligations.

5.6 A third-party service that the Customer connects under its own contract may be a separate recipient. Annex 1 and the subprocessor list shall identify such services; calling a service an integration does not by itself change either party's legal role.

## 6. Assistance with data subject rights — Article 28(3)(e)

Taking into account the nature of the processing, Relvo shall assist the Customer by appropriate technical and organisational measures, insofar as possible, to respond to requests by individuals to exercise their rights. If Relvo receives such a request directly about Customer Personal Data, it shall forward it to the Customer without undue delay (proposed: within 2 working days) and shall not respond on the merits unless instructed by the Customer or required by law. Export and deletion processes are described in [DATA-PROTECTION.md §4](../DATA-PROTECTION.md).

## 7. Assistance with security, breaches, DPIAs and consultations — Article 28(3)(f)

7.1 Taking into account the nature of processing and the information available to it, Relvo shall assist the Customer in ensuring compliance with the obligations in Articles 32 to 36: security, breach notification, data protection impact assessments and prior consultation.

7.2 Relvo shall notify the Customer without undue delay after becoming aware of a personal data breach affecting Customer Personal Data (Article 33(2)). Proposed time: **within 24 hours** after becoming aware. The notice shall describe, as far as known, the nature of the breach, categories and approximate number of individuals and records affected, likely consequences, measures taken or proposed, and a contact point. Relvo may provide information in phases and shall update it without undue delay.

7.3 A breach notification is not an acknowledgement of fault. Relvo shall take reasonable steps to contain and remediate the breach.

## 8. Deletion and return — Article 28(3)(g)

8.1 At the Customer's choice, Relvo shall delete or return all Customer Personal Data after the end of the provision of services, and delete existing copies, unless UK law or Union or Member State law requires storage.

8.2 During the service and for **30 days** after cancellation or suspension, the Customer can export its data as described in [TENANCY.md §4.4](../TENANCY.md). At the end of that period, or earlier on the Customer's verified written instruction, Relvo shall delete Customer Personal Data from active systems.

8.3 Backups, including local, off-host database and file backups, shall be deleted and their per-tenant key destroyed where one is used, or, where backups share a key, remain encrypted and isolated from normal use until they expire within 30 days. Relvo shall reapply the deletion if it restores a backup. Retained data remains protected by this DPA.

[Before signing, confirm that backup expiry and erasure are implemented for all backup copies; see [DATA-PROTECTION.md §3](../DATA-PROTECTION.md).]

8.4 Relvo shall confirm deletion in writing on request.

## 9. Information and audits — Article 28(3)(h)

9.1 Relvo shall make available to the Customer all information necessary to demonstrate compliance with Article 28 and shall allow for and contribute to audits, including inspections, conducted by the Customer or an auditor mandated by the Customer.

9.2 Proposed procedure: the Customer gives at least **30 days'** written notice; audits normally occur no more than once per year, during business hours, with reasonable confidentiality obligations. This procedure does not limit audits after a personal data breach or at the request of a supervisory authority. Relvo may first provide relevant documentation or independent reports, if any exist; this does not remove the Customer's audit right.

9.3 Each party bears its own costs, unless mandatory law provides otherwise [counsel to confirm].

## 10. International transfers

10.1 Relvo shall not transfer Customer Personal Data outside the UK or the EEA, including by remote access, except as permitted by Chapter V of the applicable GDPR.

10.2 Where no adequacy decision or regulations apply, the transfer shall be covered by: (a) for the EU GDPR, the Standard Contractual Clauses in Commission Implementing Decision (EU) 2021/914, with the appropriate module; and (b) for the UK GDPR, the ICO International Data Transfer Agreement or the UK Addendum to those clauses. Another valid mechanism may be used only if Relvo informs the Customer beforehand.

10.3 If the provision of the service itself involves a restricted transfer from the Customer to Relvo, the parties shall enter into the applicable clauses before that transfer, and those clauses are incorporated by reference [complete annexes before signing].

10.4 Relvo shall carry out and document transfer assessments where required. If a transfer mechanism is invalidated, Relvo shall notify affected Customers and adopt an alternative lawful mechanism or suspend the transfer.

10.5 Planned locations are in Annex 1 and the [Subprocessor list](SUBPROCESSORS.md).

## 11. Liability, precedence and general terms

11.1 Liability under this DPA is subject to the Agreement, except where Data Protection Law does not allow liability to be limited. Nothing limits the rights of individuals or the powers of supervisory authorities.

11.2 If this DPA conflicts with the rest of the Agreement on personal data protection, this DPA prevails. If applicable Standard Contractual Clauses or UK transfer terms conflict with this DPA, those transfer terms prevail.

11.3 This DPA is in writing, including electronic form, as required by Article 28(9). It lasts while Relvo processes Customer Personal Data.

11.4 Governing law: [England and Wales — to be confirmed], without depriving individuals of mandatory protections.

## Annex 1 — Description of processing

| Item | Description |
| --- | --- |
| Subject matter | Provision of the hosted Relvo CRM and optional applications enabled by the Customer |
| Duration | Term of the Agreement, plus the return and deletion period in section 8 |
| Nature and purpose | Hosting, storage, organisation, retrieval, synchronisation, transmission, backup, restoration, support, export and deletion of customer relationship data |
| Types of personal data | Names, contact details, job and organisation details, deal and activity records, notes, attachments, emails and calendar entries synchronised by the Customer, messages, and any other personal data the Customer uploads |
| Special categories | None intended for the pilot. Do not upload special category or criminal offence data unless the parties agree additional terms in writing |
| Categories of data subjects | Customer's personnel and users; Customer's prospects, customers, suppliers and other contacts; other individuals mentioned in Customer communications |
| Locations | Planned: CRM databases and control plane in the United Kingdom; files, backups and exports in EU-jurisdiction Cloudflare R2; a future EU hosting region; other locations as listed for subprocessors |

## Annex 2 — Technical and organisational measures

**These measures are planned.** Verify each one before this DPA is signed. Reference designs: [TENANCY.md](../TENANCY.md), [AUTHORIZATION.md](../AUTHORIZATION.md), [INFRASTRUCTURE.md](../INFRASTRUCTURE.md), [BACKUP-RESTORE.md](../BACKUP-RESTORE.md), [MONITORING.md](../MONITORING.md).

- Separation of customers through a dedicated CRM instance, database and database role, and a dedicated storage bucket per customer.
- TLS for traffic in transit; encrypted backups; encryption at rest [confirm scope for databases and host disks].
- Role-based access, mandatory multi-factor authentication for Relvo administrators, and no standing administrative access to customer CRM content.
- Support access only with customer approval, limited to 4 hours per grant, logged, with a documented emergency procedure.
- Append-only administrative audit logs, restricted database permissions and secret rotation.
- Daily backups and restore testing; incident response and vulnerability management.
- Minimisation and redaction of personal data in logs; synthetic data in development.
- Confidentiality commitments for personnel.

## Annex 3 — Subprocessors

See [SUBPROCESSORS.md](SUBPROCESSORS.md).
