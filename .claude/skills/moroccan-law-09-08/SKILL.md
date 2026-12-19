---
name: moroccan-law-09-08
description: Moroccan Law 09-08 on personal data, in full, and how Ntripi stays within it and the GDPR. Use before any change that collects, shows, shares, keeps, transfers or deletes personal data — a new field, table, email, processor, retention period or privacy-policy text — and when preparing or updating the CNDP declaration.
---

# Law 09-08 (Morocco) — personal data

`references/loi-09-08-fr.md` is the law in full, in French, word for word (Articles
1 to 67, each under its own `#### Article N` heading — search for it). Quote that
text, never this summary. `references/cndp-forms.md` is the structure of the two
forms the CNDP filing uses (F-211, F-118) and the attachments they need.

This skill is not legal advice. What it cannot settle is listed under **Questions for
a Moroccan lawyer**, and stays a lawyer's call.

## When the law applies to Ntripi

- **Today (2026-12):** Ntripi is run from Belgium by Ismail KARROUD, and its servers
  are in the EU (Railway, Amsterdam). The **GDPR** applies. Law 09-08 most likely
  does not: Art. 2.2.b covers a controller abroad only through means located in
  Morocco, and excludes transit (Cloudflare's Moroccan edge).
- **Once Ntripi is run from Morocco:** Art. 2.2.a — a controller established in
  Morocco, whatever the legal form — and the whole law applies. The declaration and
  its receipt must exist before processing starts there (Arts. 12–19). The GDPR
  keeps applying to EU users (GDPR Art. 3(2)), which then calls for an EU
  representative (GDPR Art. 27).

## Where Ntripi's compliance lives

| What | Where |
|---|---|
| The information notice (Art. 5) | Privacy policy: `social_api/app/constants/legal/<lang>.py`, six languages, English authoritative; version in `app/constants/privacy.py` |
| Every table's retention (Art. 3.1.e) | `social_api/test/test_retention_coverage.py`, the sweep (`app/services/sweep_service.py`), Privacy §10 |
| The record of processing — the declaration's content (Art. 15) | `docs/reference/processing-register.md`, held to the schema and to Privacy §5 by `social_api/test/test_processing_register.py` |
| Why things are as they are | `docs/decisions.md`; open work in `docs/backlog.md` (the Morocco entry) |
| The CNDP forms | `references/cndp-forms.md` |

## Before a change that touches personal data

1. **Purpose and minimisation** (Art. 3.1.b–c). Collect only what the feature needs;
   prefer an identifier or a keyed hash to the value; send a processor the content
   and nothing that names the person (the rules in `.claude/rules/moderation.md`
   and `translation.md`).
2. **A basis** (Art. 4). Consent at sign-up covers the Terms and the privacy policy.
   Using data **for another purpose** than the one it was collected for needs the
   CNDP's prior authorisation (Art. 12.1.b) once the law applies — not just a policy
   edit.
3. **The notice** (Art. 5). When what is collected, why, who receives it or how long
   it is kept changes, the privacy policy changes in all six languages with a new
   version, and so does the help centre's privacy article.
4. **Retention** (Art. 3.1.e; keeping data too long is an offence, Art. 55).
   Classify a new table in `test_retention_coverage.py`, purge it in the sweep, and
   state the same period in Privacy §10.
5. **Rights** (Arts. 7–9). Access is free and without delay; a correction is due
   within **ten clear days** (Art. 8). The app corrects the email address and the
   date of birth itself; privacy@ntripi.app handles the rest.
6. **Processors and transfers** (Arts. 23, 43–44). A new processor needs a written
   contract binding it to act on instructions and to the same security (Art.
   23.3–23.4), a line in Privacy §5 and §13, and an entry in the register. Run from
   Morocco, every processor is abroad: an EU one is notified, a US one needs the
   CNDP's authorisation on contractual clauses or the users' express consent (form
   F-118).
7. **Security** (Art. 23; Art. 58). TLS, hashing, access limited to what operating
   the service needs.
8. **Sensitive data** (Arts. 12.1.a, 21, 57) **and data on offences** (Arts. 12.1.d,
   49, 57): do not add any. Ntripi collects neither on purpose; its moderation and
   legal-escalation records are an open question below.
9. **No marketing email** without prior consent (Art. 10). Ntripi sends none.
10. **No decision with legal effect on automated profiling alone** (Art. 11): every
    automated moderation action can be appealed to a person.
11. **After the filing:** any change to what the declaration says (Art. 15) is
    reported to the CNDP without delay, and the receipt's references appear wherever
    data is collected (Arts. 5.1.d, 19).

## The law, article by article

**Chapter I — General provisions**
- **1** Definitions: personal data (any information about an identified or
  identifiable person, sound and image included), processing, sensitive data (racial
  or ethnic origin, political, religious or philosophical opinions, union
  membership, health including genetic data), file, controller (*responsable du
  traitement*), processor (*sous-traitant*), third party, recipient, consent (free,
  specific, informed), communication, interconnection.
- **2** Scope: a controller established in Morocco, or one abroad using means located
  in Morocco (transit excluded), who must then name a representative in Morocco.
  Excluded: purely personal or household processing, national defence and security;
  crime files only under their own founding rules.
- **3** Data quality: lawful and fair; specified, explicit, legitimate purposes;
  adequate, relevant, not excessive; accurate and up to date; kept in identifiable
  form no longer than the purposes need (3.1.e). The CNDP may authorise longer for
  history, statistics or science.
- **4** Consent: the person's unambiguous consent, unless the processing is needed for
  a legal obligation, a contract with the person (or steps before one, at their
  request), vital interests, a public-interest mission, or a legitimate interest
  that does not override the person's rights. Communicating data to a third party
  needs prior consent.

**Chapter II — Rights of the person concerned**
- **5** Information at collection: the controller's identity (and representative),
  the purposes, the recipients, whether an answer is required and what happens
  without it, the rights of access and rectification, and the CNDP receipt's or
  authorisation's references; on the collection documents themselves. Data not
  collected from the person: inform them at recording, or at the first
  communication at the latest. **On open networks, warn that data can travel
  without security guarantees and be read or used by unauthorised third parties
  (5.4).**
- **6** Exceptions to information: defence, security, crime; impossible (tell the
  CNDP why); required by law; journalism, art, literature.
- **7** Access: on proof of identity, free, without delay, at reasonable intervals —
  whether data is processed, its purposes, categories and recipients; a copy in
  intelligible form with its origin; the logic of automated processing. The CNDP may
  grant time; manifestly abusive requests may be refused (the controller proves it).
- **8** Rectification: update, rectify, erase or lock data that does not comply, free,
  **within ten clear days**; on refusal or silence the CNDP acts. Tell third parties
  who received the data.
- **9** Objection: for legitimate reasons; to marketing, free and without reason. Not
  against a legal obligation.
- **10** Direct marketing by automated call, fax or email needs prior consent; email
  to an existing customer about similar products is allowed with a free opt-out each
  time. Never hide the sender.
- **11** No court decision on automated profiling; no other decision with legal effect
  on automated profiling alone, except within a contract where the person could
  present observations, or when it grants their request.

**Chapter III — Obligations of controllers**
- **12** Prior **authorisation** for: sensitive data; use for another purpose; genetic
  data; data on offences, convictions or security measures (except auxiliaries of
  justice); the national ID card number; interconnecting files with different
  purposes. Prior **declaration** for everything else.
- **13–14** The declaration — an undertaking to comply — is filed before processing
  starts; one may cover a set of processing with the same or related purposes.
- **15** Its content: (a) the controller's and representative's name and address;
  (b) the processing's name, characteristics and purposes; (c) the people and data
  concerned; (d) recipients; (e) transfers abroad; (f) retention; (g) where rights
  are exercised and how it is eased; (h) the security measures (Arts. 23–24);
  (i) cross-matching, interconnection, communication or sub-processing. **Every
  change, and the end of the processing, is reported without delay.**
- **16–18** Simplified declarations and exemptions (CNDP lists; public registers).
- **19** The receipt is issued within **24 hours**; processing may start on receipt;
  its references must appear in every collection or transmission of data.
- **20** The CNDP may move a declared processing to authorisation (within 8 days).
- **21–22** Sensitive data: authorised by law or by the CNDP — express consent, a
  legal duty, vital interests, data the person made public, legal claims. Some
  health processing needs only a declaration.
- **23** Security: appropriate technical and organisational measures, network
  transmission included; a processor with sufficient guarantees, bound by a written
  contract to act only on instructions and to the same security.
- **24** Extra controls for sensitive or health data (entry, media, input, use,
  access, transmission, audit trail, transport).
- **25** Anyone working under the controller or processor acts only on the
  controller's instructions.
- **26** Professional secrecy, also after leaving.

**Chapter IV — The CNDP** (*Commission nationale de contrôle de la protection des
données à caractère personnel*)
- **27** Created under the Prime Minister; gives opinions, receives declarations and
  representative notifications, issues receipts.
- **28** Its powers: authorise longer retention; grant time for access requests;
  order rectifications; issue authorisations; list simplified processing; list the
  countries with adequate protection; authorise transfers; keep the national
  register; grant security exemptions; withdraw receipts. It receives complaints and
  can refer to the King's prosecutor.
- **29–31** Public information; investigation (access to data and premises,
  documents), and orders to change, lock, erase, destroy or ban — even for open
  networks served from Moroccan servers — after a contradictory procedure.
- **32–42** Composition (seven members, five-year terms), meetings, members' status,
  administration.

**Chapter V — Transfers abroad**
- **43** Only to a state with sufficient protection; the CNDP lists them (deliberation
  236-2015: European states).
- **44** Otherwise only with the person's **express consent**; or when necessary for
  their life, the public interest, a legal claim, a contract with them (or steps
  before one), a contract in their interest with a third party, judicial
  assistance or medical care; or under an agreement Morocco is party to; or with the
  CNDP's express, reasoned authorisation where contractual clauses or internal rules
  guarantee sufficient protection.

**Chapter VI — The national register; offence data**
- **45–48** The CNDP's public register of declared files and authorisations (Art. 15
  items a–e are public).
- **49** Data on offences, convictions and security measures may be processed only
  by courts, public authorities and public-service bodies within their duties,
  auxiliaries of justice, and the copyright body.
- **50** Central registers of suspected or sanctioned people: competent public
  services only.

**Chapter VII — Penalties** (DH = Moroccan dirham)
- **51** Receipt or authorisation withdrawn at once if the processing threatens
  security, public order or morality.
- **52** Processing without a declaration or authorisation, or after withdrawal:
  10,000–100,000 DH.
- **53** Refusing access, rectification or objection: 20,000–200,000 DH per refusal.
- **54** Unfair or unlawful collection, another purpose: 3 months–1 year and/or
  20,000–200,000 DH.
- **55** Keeping data beyond the legal or declared period, or against 3.1.e: same.
- **56** Processing without an Art. 4 basis: same.
- **57** Sensitive data without express consent, or data on offences: 3 months–1 year
  and/or 50,000–300,000 DH.
- **58** Without the security of Arts. 23–24: 3 months–1 year and/or
  20,000–200,000 DH.
- **59** Despite a legitimate objection, or marketing against Arts. 9–10: same.
- **60** A transfer against Arts. 43–44: same.
- **61** Misuse or disclosure to unauthorised people, even by negligence: same;
  seizure and erasure possible.
- **62** Obstructing the CNDP: 3–6 months and/or 10,000–50,000 DH.
- **63** Refusing the CNDP's decisions: 3 months–1 year and/or 10,000–100,000 DH.
- **64** A legal person: fines doubled, plus confiscation or closure.
- **65** A repeat offence within a year: penalties doubled.
- **66** CNDP agents record offences; reports go to the prosecutor within five days.

**Chapter VIII** — **67** Transitional: two years from the CNDP's installation
(long past).

## Questions for a Moroccan lawyer

- **Data on offences** (Arts. 12.1.d, 49, 57): legal escalations, the records of
  matches against known illegal images, the sign-up block list, and moderation
  records — may a private platform keep them, and how long?
- **The EU side** after the move: an EU representative (GDPR Art. 27) and the
  transfer basis between the EU host and the operator in Morocco.
- **Transfers to US processors** (Art. 44): the CNDP's authorisation on contractual
  clauses, or express consent at sign-up.
- **Governing law** (Terms §16).
- **How long moderation records are kept** once what they concern is gone: Privacy
  §10 promises at most five years (`MODERATION_RECORD_RETENTION_YEARS`).

## Not included

The implementing decree (Décret n° 2-09-165, 2009) and the CNDP's deliberations
(transfers: 236-2015) are not copied here; fetch them from https://www.cndp.ma when a
question needs them.
