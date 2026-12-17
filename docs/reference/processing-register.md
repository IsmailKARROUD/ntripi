# Record of processing activities (registre des traitements)

The GDPR Art. 30 record of what Ntripi does with personal data, and — once
Ntripi is run from Morocco — the content of its CNDP declaration (Law 09-08
Art. 15, form F-211). One file serves both: the sections follow the F-211 form,
with its French labels in brackets. The forms themselves, section by section,
are in `.claude/skills/moroccan-law-09-08/references/cndp-forms.md`.

**Kept true by `social_api/test/test_processing_register.py`:** every database
table, and every processor the privacy policy's §5 names, must appear here. A
new table or processor fails the suite until this file says what it holds and
who receives it. A new data category, purpose or retention period is added here
in the same change (`docs/README.md`, "finishing a change").

Last reviewed: 2026-12-15 (Privacy 2.10). This is the operator's record, not
legal advice; what only a lawyer can settle is listed in the Moroccan law skill.

---

## The controller (*responsable du traitement*)

- **Who:** Ismail KARROUD, a natural person (*personne physique*), who runs
  Ntripi and decides what its data is for (Privacy §1).
- **Contact:** privacy@ntripi.app, the only published contact. No postal address
  is published (the owner's choice, 2026-12-13); the CNDP filing needs one, and
  it goes into F-211 Part A §I only.
- **Establishment:** Belgium today; Morocco once Ntripi is run from there, which
  is when Law 09-08 applies in full (Art. 2.2.a).
- **Representative:** none in Morocco is needed once established there (F-211
  Part B §II is for a controller abroad). After the move, the GDPR asks for a
  representative in the EU (GDPR Art. 27) — a lawyer's question.
- **Who accesses the data** (*personnes qui accèdent aux données*): the
  controller alone, as the only operator — the database, the photo storage and
  the admin dashboard. There are no employees.
- **Where rights are exercised** (*service auprès duquel s'exercent les droits*):
  - in the app: the profile is editable; Security, Email address (the email
    change) and Date of birth (a correction a person checks); Danger zone,
    Delete account;
  - on the web: ntripi.app/delete-account (an emailed single-use link);
  - privacy@ntripi.app for everything else — a copy of the data, a username
    correction, restriction, objection — free, answered within one month
    (Privacy §11). Under Law 09-08, access is due without delay (Art. 7) and a
    correction within ten clear days (Art. 8).

---

## Processing activities (*traitements*)

Each activity lists: purpose (*finalité*), legal basis, people concerned
(*catégories des personnes concernées*), data (*catégories de données*, named
with F-211's rows), origin (*origine des données*), recipients (*destinataires*),
tables, retention (*durée de conservation*, details under **Retention** below)
and transfers. Processing is automated (*traitement automatisé*); data is
collected through the app and the website (*outils de collecte*: online forms).
No data is anonymised; some is pseudonymised (keyed hashes).

### 1. Accounts and sign-in

- **Purpose:** create and run an account, sign in, keep it secure, and keep
  people under 16 off Ntripi.
- **Legal basis:** the contract — the Terms accepted at sign-up (GDPR Art.
  6(1)(b); Law 09-08 Art. 4(b)). The security log: a legitimate interest in
  keeping accounts safe (Art. 6(1)(f); Art. 4(e)).
- **People:** users (*abonnés*).
- **Data:** *identification* — email address, username, display name, date of
  birth and where it came from, a bcrypt hash of the password and the five
  previous ones, Google's account ID, the name and photo Google supplies (the
  photo copied into our storage), the Terms version accepted. *Connection data*
  — the browser or app each session started from; the security log's IP address
  and browser for each password event and email change.
- **Origin:** the person; Google, when they sign in with it (the account ID, name
  and photo; the birthday through the People API, only with the person's
  permission).
- **Recipients:** Railway (hosting), Resend (sign-in emails), Google (sign-in,
  People API), Have I Been Pwned (a five-character hash prefix of a new
  password — no personal data).
- **Tables:** `users`, `refresh_tokens`, `email_tokens`,
  `email_change_requests`, `dob_correction_requests`, `password_history`,
  `security_audit_log`, `signup_blocks`.

### 2. Profiles, follows and blocks

- **Purpose:** show a profile to the audience its owner chose; follow people;
  block someone in both directions.
- **Legal basis:** the contract.
- **People:** users.
- **Data:** *identification* — profile photo and cover photo; *mode de vie,
  loisirs* — bio, languages spoken, where they live, whom they follow.
- **Origin:** the person.
- **Recipients:** other users, as the profile's privacy allows; a signed-out
  reader of a shared profile link sees only the display name, username and photo;
  Railway and Cloudflare (storage).
- **Tables:** `users`, `follows`, `user_blocks`.

### 3. Trips and their content

- **Purpose:** write, share and edit travel itineraries together; rate and save
  them.
- **Legal basis:** the contract.
- **People:** users; people a trip shares with (editors, allowed viewers).
- **Data:** *localisation géographique* — the places a person chose for their
  stops (coordinates they searched, picked or typed; Google's place ID and the
  search words kept with it); *loisirs* — the trips themselves: titles, notes,
  annotations, transport, prices; photos (EXIF stripped); ratings and reviews.
- **Origin:** the person.
- **Recipients:** other users, by each trip's visibility; signed-out readers and
  search engines see a public trip's teaser only (title, cover, rating,
  description); Railway, Cloudflare (photos on R2), the translation engines when
  a reader asks (activity 7), Google Maps for a stop's map (activity 8).
- **Tables:** `itineraries`, `tracks`, `stops`, `annotations`,
  `itinerary_annotations`, `transport_legs`, `transit_segments`,
  `itinerary_ratings`, `saved_itineraries`, `itinerary_editors`,
  `itinerary_allowed_users`, `itinerary_edit_locks`, `content_translations`.

### 4. Notifications and push

- **Purpose:** tell a person what happened — a follow, a rating, an editor grant,
  a moderation decision.
- **Legal basis:** the contract; push only after the phone's own permission
  prompt, which the person can refuse.
- **People:** users.
- **Data:** who did what to which trip (a structured reference, never stored
  text); a push registration token per installed app, with its language.
- **Origin:** the app.
- **Recipients:** Google (Firebase Cloud Messaging), and Apple's push service
  for iPhones through it.
- **Tables:** `notifications`, `device_tokens`.

### 5. Emails

- **Purpose:** the account's emails — verification, password reset or first
  password, email change, account deletion, moderation and date-of-birth
  decisions. No marketing (Law 09-08 Art. 10).
- **Legal basis:** the contract.
- **People:** users.
- **Data:** *identification* — the email address; the message.
- **Recipients:** Resend (sending); Google (Google Workspace) for replies and
  mail people send us.
- **Tables:** none of its own (`email_tokens`, `email_change_requests` under 1).

### 6. Moderation and safety

- **Purpose:** keep Ntripi free of illegal and abusive content: automated checks
  of text and photos, reports, appeals, moderators' decisions, and the response
  to illegal-image matches.
- **Legal basis:** a legitimate interest in a safe service and the Community
  Guidelines the Terms include (GDPR Art. 6(1)(f), (b)); legal obligations on
  illegal content (Art. 6(1)(c); Law 09-08 Art. 4(a)).
- **People:** users; reporters, signed in or not; people whose content is
  reported.
- **Data:** content; *identification* (a moderator's copy of an account's email
  and username); *connection data* (an anonymous reporter's IP, kept only as a
  keyed hash for a day); **data on possible offences** — legal escalations and
  illegal-image match records: *données relatives aux infractions*, which Law
  09-08 reserves to authorities (Arts. 12.1.d, 49, 57) — a lawyer's question.
- **Origin:** the person; other users (reports); the automated checks.
- **Recipients:** OpenAI (text moderation: the text only, no identifier); Google
  (Cloud Vision) in production, or Amazon Web Services if switched (the image
  only); Cloudflare (illegal-image scanning when a photo is served). No automated
  reporting to authorities.
- **Tables:** `content_reports`, `appeals`, `moderation_log`,
  `legal_escalations`, `signup_blocks`, `text_moderation_cache`,
  `text_moderation_decisions`, `image_moderation_logs`.

### 7. Translation

- **Purpose:** "See translation" — read a trip, a stop's notes or a review in
  the app's language; public trip titles in advance.
- **Legal basis:** the contract (a reader's request).
- **People:** the authors of the text.
- **Data:** the text only, with the target language — no identifier, no email.
- **Recipients:** OpenAI (with `store: false`; may keep requests up to 30 days to
  detect abuse), Microsoft (Azure AI Translator) when OpenAI cannot answer.
- **Tables:** `content_translations` (with the trip),
  `translation_user_usage`, `translation_provider_usage` (counters).

### 8. Place search and maps

- **Purpose:** find a place for a stop; show stops and routes on a map.
- **Legal basis:** the contract.
- **People:** users.
- **Data:** search words; an approximate location to rank results (a stop's
  coordinates, or the device's rounded to about 10 km); the device's IP when it
  loads a map.
- **Recipients:** Google (Google Maps Platform) — the server sends the search
  without any account identifier, and the device loads Google's map frames;
  OpenStreetMap / Nominatim — the device sends address searches and fetches map
  tiles.
- **Tables:** `place_search_usage` (counters).

### 9. Bug reports

- **Purpose:** reproduce and fix a problem a person reports (shake or Settings).
- **Legal basis:** a legitimate interest in a working app; the report is the
  person's own initiative.
- **People:** users and signed-out visitors who report.
- **Data:** a screenshot (it can show anything that was on screen, third parties
  included), the description, device and app details, the account if signed in.
- **Recipients:** Atlassian (Jira), when the operator forwards it — without the
  email address.
- **Tables:** `bug_reports`.

### 10. Mail to Ntripi's addresses

- **Purpose:** answer people who write to privacy@, support@, abuse@ or
  contact@; operator alerts to ops@.
- **Legal basis:** the person's request; legal obligations (rights requests).
- **Data:** what they write, their address.
- **Recipients:** Google (Google Workspace).
- **Retention:** no rule yet — OPEN QUESTIONS.

### 11. Hosting, backups and operations

- **Purpose:** run the service and restore it after a failure.
- **Legal basis:** the contract; a legitimate interest in continuity and
  security.
- **Data:** everything above, at rest.
- **Recipients:** Railway (the app, the PostgreSQL database in EU West,
  Amsterdam, and its scheduled backups); Cloudflare (DNS, the proxy every request
  passes through, R2 photo storage).
- **Copies outside Railway:** the monthly backup in `~/ntripi-backups` on the
  operator's Mac (`social_api/scripts/backup_database.sh`, the newest three
  kept). After the move, that Mac is in Morocco.
- **Logs:** Railway keeps only WARNING lines; a slow request logs its route
  template, never a path, an id or an address.
- **Staging** (`staging.ntripi.app`) has its own database and storage, and no
  real users' data.

### 12. The admin dashboard

- **Purpose:** moderate: queues, decisions, appeals, date-of-birth corrections,
  legal escalations.
- **Who:** the operator alone (HTTP Basic plus a session cookie tied to the
  account's `session_version`).

---

## Processors and transfers (*sous-traitants, transferts*)

Today the policy relies on each provider's transfer safeguards, such as the
European Commission's standard contractual clauses (Privacy §13). Run from
Morocco, every one of them is abroad: an EU destination is notified to the
CNDP, a US one needs the CNDP's authorisation on contractual clauses or the
users' express consent (Law 09-08 Arts. 43–44; form F-118). Whether each data
processing agreement (DPA) is signed is for the operator to collect.

| Processor (Privacy §5) | Role | Personal data it receives | Where | DPA |
|---|---|---|---|---|
| Railway | hosting, database, backups | all stored data | EU West (Amsterdam); a US company | to collect |
| Cloudflare | DNS, proxy, R2 photo storage, illegal-image scanning | every request (IP), photos | global edge; R2 region in OPEN QUESTIONS | to collect |
| OpenAI | text moderation, translation | text only | United States | to collect |
| Microsoft (Azure AI Translator) | translation fallback | text only | OPEN QUESTIONS | to collect |
| Amazon Web Services | image moderation, only if switched to Rekognition | the image only | `MODERATION_AWS_REGION` | to collect if used |
| Google (Cloud Vision) | image moderation (production) | the image only | the EU (`eu-vision.googleapis.com`) | to collect |
| Google | sign-in, People API birthday | the sign-in exchange | United States / global | to collect |
| Google (Google Maps Platform) | place search, map frames | search words, rounded location; the device's IP | United States / global | to collect |
| OpenStreetMap / Nominatim | address search, map tiles, from the device | search words, an area, the device's IP | United Kingdom (OSM Foundation) | none — an independent service under its usage policy |
| Have I Been Pwned | breached-password check | a hash prefix, not personal data | — | none needed |
| Atlassian (Jira) | bug-report tracking | description, screenshot, technical details | OPEN QUESTIONS | to collect if used |
| Google (Firebase Cloud Messaging) | push (and Apple's push service for iPhones) | device token, notification text | United States / global | to collect |
| Resend | sending email | email address, message | United States | to collect |
| Google (Google Workspace) | Ntripi's mailboxes | mail received | OPEN QUESTIONS | to collect |

Interconnection (*interconnexion*): none. Ntripi matches no file of another
organisation; the sign-up block compares keyed hashes of addresses within
Ntripi only.

---

## Retention (*durée de conservation*)

Every table, as `social_api/test/test_retention_coverage.py` classifies it.
"With the account" means a database cascade from `users`: the data goes when the
account is deleted (`account_service.erase_account`).

| Table | Kept |
|---|---|
| `users` | until the account is deleted |
| `refresh_tokens` | 30 days after the session expires |
| `email_tokens` | 30 days after the link expires |
| `email_change_requests` | 30 days after the change completes, is cancelled or expires |
| `dob_correction_requests` | with the account |
| `password_history` | with the account; only the newest five |
| `security_audit_log` | 365 days (`SECURITY_LOG_RETENTION_DAYS`) |
| `signup_blocks` | a keyed hash of a suspended, erased account's address, until an operator lifts the block |
| `follows`, `user_blocks` | with the account |
| `itineraries`, `tracks`, `stops`, `annotations`, `itinerary_annotations`, `transport_legs`, `transit_segments` | until deleted, or with the account |
| `itinerary_ratings` | a review outlives its author anonymised; it goes with the trip |
| `saved_itineraries`, `itinerary_editors`, `itinerary_allowed_users` | with the account |
| `itinerary_edit_locks` | 2 hours after its last heartbeat (300 s × 24) |
| `content_translations` | with the trip, and when its source text changes |
| `notifications` | 90 days after being read, 365 days at most |
| `device_tokens` | 180 days without a check-in, or at sign-out |
| `content_reports` | with the moderation records about the same target; an anonymous reporter's IP hash for a day |
| `moderation_log` | while what it concerns exists, then 5 years after the newest decision or report (`MODERATION_RECORD_RETENTION_YEARS`) |
| `appeals` | with the account |
| `legal_escalations` | kept as evidence of a possible offence — a lawyer's question |
| `text_moderation_cache` | 30 days; holds no text and no person |
| `text_moderation_decisions` | 90 days after the check, once reviewed; an unreviewed one is the moderator's queue |
| `image_moderation_logs` | 90 days after the check; one waiting for review stays until reviewed; a known-illegal-image match is kept (a legal duty) |
| `bug_reports` | 180 days after the report is closed |
| `translation_user_usage`, `translation_provider_usage`, `place_search_usage` | counters, deleted once no limit reads them |

Outside the database:
- **Photos** (R2): deleted with what they belong to; a taken-down trip's cover,
  and every photo of an account under legal review, are kept as evidence and go
  with the moderation records above.
- **Backups:** Railway's daily, weekly and monthly backups, kept 6, 27 and 89
  days; the monthly copy on the operator's Mac, the newest three kept.
- **Processors' own copies:** OpenAI keeps translation requests up to 30 days to
  detect abuse; Google Cloud Vision checks images in memory without writing them
  to disk, and Microsoft's translator does not store the text (Privacy §4).
  Resend's and Cloudflare's logs: OPEN QUESTIONS.

---

## Security measures (*mesures de sécurité*, F-211 §IX)

| F-211 row | Yes / no | How |
|---|---|---|
| *Accès physique aux locaux* | yes | the providers' data centres (Railway, Cloudflare, Google); no premises of Ntripi's own |
| *Accès physique aux équipements* | yes | the operator's Mac (backups, admin) — see OPEN QUESTIONS (disk encryption) |
| *Accès aux supports de données* | yes | the database is reached only through Railway with credentials; the backup script reads the production URL from the macOS Keychain |
| *La transmission des données* | yes | TLS everywhere, HSTS; photos served only through Cloudflare's proxied domain |
| *Postes clients* | yes | one workstation, the operator's Mac |
| *Réseau LAN / WLAN* | n/a | cloud hosting; no office network |
| *Gestion des droits d'accès* | yes | one operator; the admin dashboard needs HTTP Basic and a session cookie bound to `session_version`; app sessions are signed tokens carrying `session_version`, refresh tokens are stored hashed; per-IP and per-account rate limits |
| *Journalisation* | yes | the security log (365 days); the moderation log; slow-request lines without paths or ids |
| *Gestion de la continuité* | yes | Railway's scheduled backups and a monthly copy whose restore is tested; a separate staging environment |
| *Clauses contractuelles* | partly | the processors' DPAs — to collect |
| *Autres* | yes | bcrypt password hashes; keyed hashes for report IPs and blocked addresses; EXIF stripped from photos; providers receive content only, never an identifier; no analytics, no advertising |

---

## Filing with the CNDP — the kit (step 6)

The CNDP's procedure (2025-07-24) and forms are summarised in
`.claude/skills/moroccan-law-09-08/references/cndp-forms.md`.

1. **The declaration — form F-211** (*déclaration normale*), filed so that its
   receipt exists before Ntripi is run from Morocco (Art. 19: issued within 24
   hours; Art. 52: processing without it is an offence). Part A takes the
   controller and one line per processing (*dénomination*, *finalité*, *transfert
   à l'étranger*: yes); Part B takes the sections of this file, in its order.
   Whether one declaration can cover all twelve activities (Art. 14 allows one
   for processing with related purposes) is a question for the CNDP or the
   lawyer.
2. **The transfers — form F-118**, one per recipient abroad, filed with the
   declaration (F-211 Part A asks for it simultaneously): EU recipients are
   notified (deliberation 236-2015); US recipients need the CNDP's authorisation
   on contractual clauses (attach them) or the users' express consent (F-118
   §VI). Authorisations take longer than the receipt — start them first.
3. **Attachments:** the information notice (the privacy policy, at its version
   that day); the consent document (the sign-up screen's acceptance of the Terms
   and the policy); each processor's contract with its confidentiality clauses;
   proof of signing authority.
4. **Numbers to fill in** — people concerned (*nombre approximatif de personnes
   concernées*), from production's database (`railway connect Postgres -e
   production`):
   ```sql
   SELECT count(*) FROM users;
   ```
5. **Before filing, ask the Moroccan lawyer** (the list in the skill): data on
   offences (Arts. 12.1.d, 49, 57), the EU representative and the EU-to-Morocco
   transfer basis, the transfers to US processors, the governing-law clause
   (Terms §16), and whether five years is the right period for moderation
   records.
6. **After the receipt** (Claude's part): Privacy §1 gains the Moroccan operator
   and the receipt numbers, which also go under the sign-up form (Arts. 5.1.d,
   19); §11 the ten-day correction deadline and the CNDP in place of the Belgian
   authority; §13 the transfer basis; §14 the warning that data sent over open
   networks can travel without security guarantees (Art. 5.4). From then on, any
   change to what the declaration says is reported to the CNDP without delay
   (Art. 15).

---

## OPEN QUESTIONS

Only the operator can answer these; each answer belongs in this file.

- Which region holds the R2 bucket?
- Is Jira configured in production (`JIRA_*`)?
- Is Rekognition unused in production (Cloud Vision live since 2026-10-26), and
  is text moderation on OpenAI (`TEXT_MODERATION_PROVIDER=openai`) as Privacy §4
  says?
- Which region does Azure AI Translator run in, and where does Google Workspace
  keep the mailboxes?
- How long do Resend and Cloudflare keep their logs?
- How long is mail to privacy@, support@, abuse@ and contact@ kept?
- Is two-factor sign-in on for Railway, Cloudflare, GitHub, Google and Resend?
- Is the Mac that holds the backups encrypted (FileVault)?
- Which processors' DPAs are signed, and where are they kept?
