# The CNDP's filing forms (decoded 2026-12-15)

The CNDP publishes its forms as PDFs whose text is stored as glyph codes, so a
plain text extraction returns noise. This file records their structure once, with
the French labels as printed, so no later session has to decode them again.
Fill the forms themselves, not this file. The CNDP's site is
https://www.cndp.ma; check there for a newer version before filing.

## Which form, and what to attach

From *Procédure de notification des traitements de données à caractère personnel
auprès de la CNDP* (2025-07-24,
https://www.cndp.ma/wp-content/uploads/2025/07/CNDP_Procedure-de-Notification-des-traitements_20250724.pdf):

| Case | Form |
|---|---|
| A processing that needs a prior declaration (Art. 12.2 of the law) | **F-211**, *Formulaire de déclaration normale* |
| A processing that needs a prior authorisation (Art. 12.1: sensitive data, another purpose, genetic data, offences, national ID number, interconnection) | **F-112**, *Formulaire d'autorisation préalable* |
| A processing covered by a CNDP decision (customer management, online sales, geolocation, video surveillance …) | **F-214** (declaration) or **F-113** (authorisation) *conformément à une décision* |
| A transfer of data abroad (deliberation 236-2015) | **F-118**, *Formulaire de transfert des données à l'étranger* |

Attachments listed for F-211 (*pièces à fournir*):
- *une copie du document de collecte de consentement* (for Ntripi: the sign-up
  screen's acceptance of the Terms, which include the privacy policy);
- *une copie de la mention d'information* (the privacy policy; the CNDP publishes
  model notices at https://www.cndp.ma/mentions-types/);
- *copie du contrat de sous-traitance avec clauses de confidentialité, le cas
  échéant* (each processor's data-processing contract);
- *document attestant du pouvoir de signature*.

For F-118, a transfer to a country outside deliberation 236-2015's list
(the adequate countries are European states) rests on one of: *le consentement
exprès des personnes concernées*; *des règles contraignantes* (intra-group);
*des clauses contractuelles* (between the controller and a processor).

## F-211 — *Déclaration normale* (CNDP-F211 version 20210318, 11 pages)

**PARTIE A — SYNTHÈSE DE LA DÉCLARATION.** The receipt (*récépissé*) is issued
within 24 hours (Art. 19) from Part A alone; incomplete or inaccurate answers engage
the declarant and void the receipt. The CNDP may switch the processing to
authorisation within 8 days (Art. 20). The receipt records the filing, it does not
validate Part B. A transfer abroad needs a simultaneous request (F-118).
- I. *Responsable du traitement*: *personne physique / personne morale*; *nom /
  raison sociale*, *prénom / sigle*, *adresse*, *commune*, *ville*, *pays*, *code
  postal*, *activité*, *code activité*, *N° RC*, *juridiction*, *e-mail*, *tél.*,
  *GSM*, *fax*.
- II. *Traitement déclaré*: *dénomination du traitement*; *finalité du
  traitement*; *transfert des données à l'étranger* (oui / non).

**PARTIE B — DÉTAILS DE LA DÉCLARATION.**
- I. *Identification du responsable de traitement*: *représentant légal* and
  *contact principal* (*nom*, *prénom*, *qualité*, *pièce d'identité* — CNI,
  passeport or other — and its number, *nationalité*, *e-mail*, *tél.*, *GSM*,
  *fax*).
- II. *Identification du représentant au Maroc* — only when the controller is not
  established in Morocco (Art. 2.3).
- *Service en charge du traitement*.
- III. *Identification du sous-traitant ou du tiers* — *Le responsable de
  traitement assure-t-il lui-même le traitement ?* Yes: part A; no: part B (the
  sub-processor or third party's identity).
- IV. *Caractéristiques du traitement*: 1- *description du traitement*;
  2- *nombre approximatif de personnes concernées*; *traitement automatisé /
  manuel*; 3- *données anonymisées* (oui / non); 4- *outils utilisés pour la
  collecte des données* (*interview direct*, *vidéosurveillance*, *puces
  électroniques*, *formulaires papiers*, *matériel biométrique*, *autres*).
- V. *Catégorie des données traitées* — a grid. Rows (*catégories
  d'informations*):
  - *Identification des personnes concernées*: *nom et prénom*, *adresse*, *date
    et lieu de naissance*, *e-mail*, *N° tél.*, *photo*, *N° CNI*;
  - *Comportement*: *habitudes de consommation*, *localisation géographique*,
    *mode de vie*, *loisirs*;
  - *Données professionnelles*: *formation – diplômes*, *expérience*;
  - *Situation financière*: *informations bancaires*, *revenus*, *dettes*, *N°
    carte bancaire*;
  - *Données sensibles*: *origine raciale ou ethnique*, *opinions politiques*,
    *convictions religieuses ou philosophiques*, *appartenance syndicale*,
    *données de santé*, *données génétiques*, *données relatives aux infractions
    et aux condamnations*, *données relatives aux mesures de sûreté*, *données
    biométriques*.

  Columns for each row: *catégories des personnes concernées* (*clients*,
  *prospects*, *fournisseurs*, *patients*, *étudiants*, *abonnés*, *employés*,
  *autres*); *origine des données* (*la personne concernée*, *autre*);
  *destinataires des données* (*sous-traitant*, *administration*, *succursales*,
  *établissements financiers*, *service de santé*, *autres*); *personnes qui
  accèdent aux données* (*TIC*, *commercial*, *DAF*, *achat*, *RH*, *autre*);
  *durée de conservation*.
- VI. *Consentement des personnes concernées*: have they consented, and by which
  method.
- VII. *Droits des personnes concernées*: are they informed of the Art. 5
  characteristics and of their rights of access, rectification and objection, and
  how; are there measures that ease access, and is the contact clearly shown; *le
  service auquel doivent s'adresser les personnes concernées pour faire valoir
  leurs droits* and its main contact.
- VIII. *Interconnexion et recoupement avec d'autres fichiers*: with other services
  of the declarant or outside bodies — *nom du fichier*, *finalités*, *organisme
  responsable*, *raisons d'interconnexion*, *N° de récépissé ou d'autorisation de
  la CNDP*.
- IX. *Mesures de sécurité* — for each row, yes / no and how: *accès physique aux
  locaux*; *accès physique aux équipements*; *accès aux supports de données*; *la
  transmission des données*; *postes clients*; *réseau LAN*; *réseau WLAN*;
  *gestion des droits d'accès*; *journalisation*; *gestion de la continuité*;
  *clauses contractuelles (employés, sous-traitants, tiers…)*; *autres* (with the
  legal basis where there is one).
- X. *Signature du représentant légal* — attests the answers are complete and
  exact. The form's footer: *toute modification aux informations ci-dessus et toute
  suppression de traitement doivent être portées, sans délais, à la connaissance de
  la CNDP* (Art. 15).

## F-118 — *Transfert des données à l'étranger* (9 pages)

- I. *Identification du responsable de traitement* (as F-211, plus *personne
  communiquant les données* and *contact principal*).
- II. *Identification du destinataire des données*: *personne physique / morale*,
  name, address, country, activity, *type identifiant de l'entreprise* (RC, SIREN,
  other) and its number, *représentant légal*.
- III. *Description du fichier transféré*: 1- *nom du fichier*; 2- *description*;
  3- *nombre approximatif de personnes concernées*; 4- *le mode de transfert*;
  5- *finalité du transfert*; 6- *fréquence de transfert*; 7- *date du premier
  transfert*; 8- *caractéristiques des traitements effectués au Maroc*
  (*dénomination du traitement*, *N° récépissé*, *N° autorisation*).
- IV. *Consentement des personnes concernées* to the transfer, and the method.
- V. *Caractéristiques du traitement effectué par le destinataire* — the same data
  grid as F-211 V, with *finalités du traitement* and *durée de traitement*.
- VI. *Transfert vers un pays n'assurant pas une protection suffisante de la vie
  privée* — name the exact derogation (Art. 44): 1. the transfer is necessary to
  safeguard the person's life; the public interest; establishing, exercising or
  defending a legal claim; performing a contract between the controller and the
  person, or pre-contractual steps at their request; concluding or performing a
  contract in the person's interest with a third party; international judicial
  assistance; medical care. 2. A bilateral or multilateral agreement Morocco is
  party to. 3. The processing guarantees sufficient protection, notably through
  contractual clauses or internal rules, and *nous sollicitons une autorisation
  expresse et motivée de la Commission nationale* (attach the clauses or rules).
- VII. *Sécurité des transferts* — yes / no and how: *authentification des
  destinataires*; *intégrité des données*; *clauses contractuelles*; *destruction
  des données non utilisées*; *confidentialité des données*; *contrôle d'accès*;
  *chiffrement de la communication*; *cryptage ou codage des données*.
- VIII. *Signature du représentant légal*.

Sources:
- https://www.cndp.ma/wp-content/uploads/2023/06/CNDP-Declaration-Normale_F211_20210318_Fr.pdf
- https://www.cndp.ma/wp-content/uploads/2023/12/CNDP-Transfert-Etranger.pdf
