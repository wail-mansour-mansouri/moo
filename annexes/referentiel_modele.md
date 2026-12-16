# RÉFÉRENTIEL COMMUN — Projet 7 Téléservices Simpl-DGI (v1, M1)

Rédigé par M1 (branche fonctionnelle) à partir de 2B (§3 rétro-ingénierie, §4 processus, §5 périmètre, modules,
acteurs, RG1..RG22, §7 décisions par défaut) et de 1A/1B (noms de classes). **Source unique de vérité** pour les noms :
tout chapitre du rapport utilise exactement ces noms et identifiants.

Règles d'usage :
- Lire avant d'écrire. Ajouter ce que l'on crée dans **sa** section (§11). Ne jamais renommer ni renuméroter un élément
  existant sans l'écrire dans « Changements » (§10) avec la raison.
- Les éléments marqués **(hyp.)** sont des hypothèses : dans le rapport, les écrire « nous supposons » ou avec `\hyp`.
- Orthographe LaTeX des noms de classes : avec accents, sans espace (`Déclaration`, `CompteAdhérent`, `Echéance` sans
  accent sur le E initial, comme dans 1B). Attributs en camelCase avec accents (`dateDépôt`).
- Attention : les **modules** s'appellent MOD1..MOD6 dans ce fichier pour ne pas les confondre avec les membres M1..M4 ;
  dans le rapport ils sont nommés (« module Télédéclaration ») ; le tableau 1.1 les numérote 1 à 6.

---

## 1. Périmètre (décision 2B §5.1)

| Dans le périmètre | Hors périmètre (cité en introduction) |
|---|---|
| Adhésion d'une entreprise (variante en ligne + activation DGI), utilisateurs, profils, mandats, modes de paiement | Adhésion des particuliers (Daribati), IF par CNIE, plateforme ICE |
| Télédéclaration IS/TVA en EFI, envoi EDI, validation, dépôt, rectificative | IR des particuliers, télé-enregistrement, taxes territoriales, vignette, timbre, services numériques |
| Télépaiement d'un versement (prélèvement, carte) et quittance | Traitement interne banque/TGR, avis d'imposition |
| Demande, instruction, délivrance et vérification publique d'une attestation | Réclamations, remises gracieuses, Recherche Entreprise |
| Consultation (vue simplifiée du compte fiscal) ; référentiel fiscal minimal | Calcul de l'impôt (CGI), pénalités, contrôle fiscal, back-office DGI complet |

Justification : déclarer, payer, attester = près de 88 % des opérations 2024 (presse) et parties les mieux documentées.

## 2. Glossaire (termes du rapport)

| Terme | Définition courte | Rôle dans le modèle |
|---|---|---|
| Simpl-DGI / SIMPL | « Services des IMPôts en Ligne » de la DGI, portail tax.gov.ma | le système étudié |
| Téléservice | service en ligne d'une famille d'obligations (SIMPL-Adhésion, -IS, -TVA…) | regroupé en modules |
| Contribuable | personne physique ou morale soumise à l'impôt, identifiée par son IF | classe abstraite `Contribuable` |
| Identifiant fiscal (IF) | numéro attribué par la DGI ; identifie le contribuable dans Simpl-DGI | attribut `identifiantFiscal {unique}` |
| ICE | identifiant commun de l'entreprise, 15 chiffres | attribut `ice [0..1] {unique}` de `PersonneMorale` |
| Adhésion / adhérent | inscription d'un contribuable aux téléservices, effective après activation DGI | classe `CompteAdhérent`, CU01/CU02 |
| Représentant légal | personne qui engage l'entreprise, adhère et administre les utilisateurs | acteur |
| Utilisateur | personne physique qui se connecte au nom d'un adhérent | classe `Utilisateur`, acteur abstrait « Utilisateur adhérent » |
| Profil | ensemble de droits : rédacteur, responsableDéclaration, responsablePaiement, consultation | énumération `Profil` |
| Habilitation | fait qu'un utilisateur détienne des profils pour un contribuable donné | classe d'association `Habilitation` |
| Adhérent délégué | expert-comptable, fiduciaire, maison mère habilité à déclarer pour un client | acteur ; classe `Mandat` |
| Mandat | autorisation donnée par un contribuable à un adhérent délégué (formulaire ADC950F) | classe `Mandat` |
| Workflow allégé | option : un même utilisateur saisit et dépose sans validation | attribut `workflowAllégé : Booléen` de `CompteAdhérent` |
| Déclaration | document déclarant les éléments d'imposition d'une période | classe centrale `Déclaration` |
| Brouillon / En attente de validation / Déposée | états d'une déclaration : modifiable / soumise au responsable / transmise avec valeur légale | états de `Déclaration` |
| Déclaration rectificative | nouvelle déclaration qui corrige une déclaration déposée | association réflexive `rectifie` |
| EFI | saisie dans un formulaire web identique au papier, calcul automatique | valeur `EFI` de `ModeDépôt` |
| EDI | envoi d'un fichier XML (schéma XSD, ≤ 1 Mo) produit par le logiciel comptable | valeur `EDI` ; classe `FichierEDI` |
| Accusé de prise en compte | preuve de dépôt numérotée et horodatée | classe `AccuséRéception` (nom 1A/1B conservé) |
| Versement | ordre de paiement SIMPL : type, période, montant | classe `Paiement` (nom 1A/1B conservé) |
| Prélèvement / carte | modes de paiement (banque conventionnée / plateforme monétique CMI) | énumération `ModePaiement` |
| RIB | relevé d'identité bancaire du compte à débiter | classe `CompteBancaire` |
| Quittance | preuve que le paiement est encaissé | classe `Quittance` |
| Attestation | document officiel délivré par la DGI (régularité fiscale, CA, revenu…) | classes `DemandeAttestation`, `Attestation`, `TypeAttestation` |
| Code de vérification | code imprimé sur l'attestation pour en vérifier l'authenticité | attribut `codeVérification {unique}` |
| Tiers vérificateur | banque, administration, client qui vérifie une attestation sans compte | acteur |
| Compte fiscal | vue de synthèse : déclarations, versements, accusés, quittances | CU16 (consultation, pas de classe) |
| Échéance | date limite de dépôt ou de paiement d'un type de déclaration pour une période | classe `Echéance` |

## 3. Acteurs

| Acteur | Type | Nature | Rôle | CU principaux |
|---|---|---|---|---|
| Représentant légal | principal | humain | adhère, administre utilisateurs, mandats, modes de paiement ; **spécialise Utilisateur adhérent** | CU01, CU03, CU04, CU05 |
| Utilisateur adhérent *(abstrait)* | principal | humain | tout utilisateur actif d'un compte adhérent : s'authentifie, consulte, demande une attestation (hyp.) | CU06, CU13, CU16 |
| Rédacteur | principal | humain | saisit déclarations et versements, envoie les fichiers EDI, soumet à validation, prépare les rectificatives | CU07, CU08, CU10, CU11 |
| Responsable déclaration | principal | humain | valide/invalide, signe et dépose une déclaration **sans** paiement | CU09 |
| Responsable paiement | principal | humain | valide et dépose une déclaration **avec** paiement et les versements ; choisit le mode, donne l'accord de prélèvement | CU09, CU12 |
| Consultation | principal | humain | consulte seulement | CU16 (hérité) |
| Adhérent délégué | principal | humain | déclare pour ses mandants : **spécialise Rédacteur** (hyp., 2B incertitude 8) | CU07, CU08 (hérités) |
| Agent DGI | principal | humain (back-office) | active les adhésions et ajouts, instruit les demandes d'attestation, gère le référentiel | CU02, CU14, CU17 |
| Tiers vérificateur | principal | humain, non authentifié | vérifie l'authenticité d'une attestation | CU15 |
| Banque | secondaire | système | exécute le prélèvement, confirme ou rejette | CU12 |
| Plateforme de paiement par carte (CMI) | secondaire | système | autorise le paiement par carte | CU12 |
| Messagerie électronique | secondaire | système | codes de connexion, confirmations, alertes, notifications (RG5, RG22) | diagramme de contexte et ch.3 seulement (absente des DCU) |

Généralisations d'acteurs : Rédacteur, Responsable déclaration, Responsable paiement, Consultation, Représentant légal
—|> Utilisateur adhérent ; Adhérent délégué —|> Rédacteur.
Écartés : « Visiteur » (2B) fusionné dans Représentant légal (seul visiteur qui agit dans le périmètre) ; logiciel comptable
(outil du rédacteur, pas acteur) ; TGR, Bank Al-Maghrib (rôle non documenté, couvert par « Banque »).

## 4. Modules préliminaires (= paquetages de cas d'utilisation)

| Id | Module | Téléservices couverts | CU | Catégorie d'analyse proposée (1B) |
|---|---|---|---|---|
| MOD1 | Adhésion et habilitations | SIMPL-Adhésion | CU01–CU06 | Comptes et habilitations ; Contribuables |
| MOD2 | Télédéclaration | SIMPL-IS, SIMPL-TVA (EFI, EDI) | CU07–CU10 | Déclarations |
| MOD3 | Télépaiement | versements SIMPL, prélèvement, carte | CU11–CU12 | Paiements |
| MOD4 | Attestations | Vos attestations, vérification publique | CU13–CU15 | Attestations |
| MOD5 | Consultation | Votre compte fiscal (vue simplifiée), suivi EDI | CU16 | — (vues sur MOD2, MOD3) |
| MOD6 | Référentiel fiscal | (back-office DGI, déduit) | CU17 | Référentiel fiscal |

## 5. Cas d'utilisation (17 CU)

| Id | Nom | Acteur principal | Acteurs secondaires | Module | Relations | RG |
|---|---|---|---|---|---|---|
| CU01 | Adhérer aux téléservices | Représentant légal | — | MOD1 | — | RG1, RG3, RG16 |
| CU02 | Activer une adhésion | Agent DGI | — | MOD1 | — | RG3 |
| CU03 | Gérer les utilisateurs | Représentant légal | — | MOD1 | include CU06 | RG3, RG4, RG6 |
| CU04 | Gérer les mandats | Représentant légal | — | MOD1 | include CU06 | RG6, RG15 |
| CU05 | Gérer les modes de paiement | Représentant légal | — | MOD1 | include CU06 | RG16 |
| CU06 | S'authentifier | Utilisateur adhérent | — | MOD1 | inclus par CU03–05, CU07–13, CU16 ; aussi cas technique au ch.3 (M2) | RG2, RG5, RG6 |
| CU07 | Saisir une déclaration | Rédacteur | — | MOD2 | include CU06 ; se termine par la soumission à validation | RG7, RG8, RG10, RG18 |
| CU08 | Envoyer un fichier EDI | Rédacteur | — | MOD2 | include CU06 | RG7, RG13, RG14, RG15 |
| CU09 | Déposer une déclaration | Responsable déclaration (sans paiement) ; Responsable paiement (avec paiement) | — | MOD2 | include CU06 ; **étendu par CU12** (point d'extension « paiement », condition {déclaration avec paiement}) | RG8, RG9, RG11, RG12 |
| CU10 | Rectifier une déclaration | Rédacteur | — | MOD2 | include CU06 | RG12 |
| CU11 | Saisir un versement | Rédacteur | — | MOD3 | include CU06 | RG7 |
| CU12 | Télépayer un versement | Responsable paiement | Banque, Plateforme de paiement (CMI) | MOD3 | include CU06 ; **étend CU09** | RG9, RG16, RG17 |
| CU13 | Demander une attestation | Utilisateur adhérent (hyp.) | — | MOD4 | include CU06 | RG2, RG20 |
| CU14 | Instruire une demande d'attestation | Agent DGI | — | MOD4 | — | RG19, RG20 |
| CU15 | Vérifier une attestation | Tiers vérificateur | — | MOD4 | (sans authentification) | RG19 |
| CU16 | Consulter le compte fiscal | Utilisateur adhérent | — | MOD5 | include CU06 ; inclut télécharger accusés, quittances, attestations, suivi EDI | RG2 |
| CU17 | Gérer le référentiel fiscal | Agent DGI | — | MOD6 | — | — |

Fiches détaillées rédigées au ch.2 : **CU09 Déposer une déclaration** et **CU12 Télépayer un versement**.
Scénarios conseillés pour les DS du ch.4 (M3) : CU09 (nominal + invalidation) et CU12 (prélèvement confirmé / rejeté).

## 6. Classes candidates et attributs clés

Proposition de M1 (ch.2) ; M3 fixe les multiplicités définitives au ch.4 (noter tout écart en §10).

### 6.1 Classes

| Classe | Catégorie (1B) | Attributs clés | Responsabilités |
|---|---|---|---|
| `Contribuable` {abstraite} | Contribuables | identifiantFiscal {unique}, adresse | être identifié ; détenir déclarations, versements, demandes ; savoir s'il est en règle (`estEnRègle()`, RG20) |
| `PersonneMorale` | Contribuables | raisonSociale, formeJuridique, ice [0..1] {unique}, numéroRC [0..1] | — |
| `PersonnePhysique` | Contribuables | nom, prénom, cnie | — |
| `CompteAdhérent` | Comptes et habilitations | numéroAdhésion {unique}, dateAdhésion, emailNotification, workflowAllégé : Booléen, état : EtatCompte | porter l'adhésion, ses options et ses utilisateurs ; être activé/désactivé |
| `Utilisateur` | Comptes et habilitations | identifiant {unique}, nom, email, état : EtatCompte | se connecter ; porter ses habilitations |
| `Habilitation` (classe d'association Utilisateur–Contribuable) | Comptes et habilitations | profils : Profil [1..*], dateDébut, dateFin [0..1] | dire quel utilisateur peut faire quoi pour quel contribuable (RG4, RG7, RG9) |
| `Mandat` | Comptes et habilitations | référence, dateDébut, dateFin [0..1], état : EtatMandat | autoriser un adhérent délégué à déclarer pour un mandant (RG15) |
| `CompteBancaire` | Comptes et habilitations | rib {unique}, banque, autorisationPrélèvement : Booléen | être débité par prélèvement (RG16) |
| `Déclaration` | Déclarations | référence {unique}, périodeDébut, périodeFin, modeDépôt : ModeDépôt, avecPaiement : Booléen, dateDépôt [0..1], /montantDû, état : EtatDéclaration | être saisie, soumise, validée, déposée, rectifiée |
| `LigneDéclaration` | Déclarations | rubrique, montant | porter une valeur de rubrique (composition) |
| `FichierEDI` | Déclarations | nomFichier, dateEnvoi, taille, état : EtatFichierEDI, motifRejet [0..1] | être contrôlé (niveaux 1 et 2) et alimenter une déclaration (RG13, RG14) |
| `AccuséRéception` | Déclarations | numéro {unique}, dateHeure | prouver le dépôt (RG11) |
| `Paiement` (= versement) | Paiements | référence {unique}, typeVersement : TypeVersement, période, montant, mode : ModePaiement [0..1], dateDépôt [0..1], état : EtatPaiement | être saisi, validé, transmis, confirmé ou rejeté |
| `Quittance` | Paiements | numéro {unique}, dateEncaissement, montant | prouver l'encaissement |
| `DemandeAttestation` | Attestations | numéro {unique}, dateDemande, annéeConcernée, état : EtatDemande, motifRefus [0..1] | être instruite, acceptée ou refusée |
| `Attestation` | Attestations | numéroRegistre, identifiant, année, codeVérification {unique}, dateDélivrance | être vérifiée par un tiers (RG19) |
| `TypeImpôt` | Référentiel fiscal | code {unique}, libellé | IS, TVA, IR… |
| `TypeDéclaration` | Référentiel fiscal | code {unique}, libellé, périodicité, versionSchéma | modèle de déclaration (liasse IS, TVA mensuelle…) et son schéma XSD |
| `Echéance` | Référentiel fiscal | période, dateLimite | date limite de dépôt/paiement |
| `TypeAttestation` | Référentiel fiscal | code {unique}, libellé, délivranceAutomatique : Booléen | distinguer attestations immédiates / instruites (hyp., 2B incertitude 4) |

Écartées : compte fiscal (vue calculée), récapitulatif, liste des déclarations, écran (IHM), logiciel comptable (hors
système), agent DGI (pas d'information à mémoriser en analyse ; traçabilité = journal technique, ch.3).

### 6.2 Associations proposées

- `PersonnePhysique`, `PersonneMorale` —|> `Contribuable` {complet, disjoint}
- `Contribuable` 1 — 0..1 `CompteAdhérent` (possède)
- `CompteAdhérent` 1 ◆— 1..* `Utilisateur` (composition ; RG4 : un utilisateur appartient à un seul compte)
- `Utilisateur` * — 1..* `Contribuable` (agit pour), classe d'association `Habilitation`
- `Contribuable` 1 « mandant » — 0..* `Mandat` 0..* — 1 « délégué » `Contribuable`
- `CompteAdhérent` 1 — 0..* `CompteBancaire`
- `Contribuable` 1 « déclarant » — 0..* `Déclaration`
- `Déclaration` * → 1 `TypeDéclaration` ; `TypeDéclaration` * → 1 `TypeImpôt` ; `TypeDéclaration` 1 — 0..* `Echéance`
- `Déclaration` 1 ◆— 1..* `LigneDéclaration`
- `Déclaration` 0..1 « initiale » — 0..* « rectificatives » `Déclaration` (rectifie)
- `Déclaration` 1 — 0..1 `AccuséRéception`
- `FichierEDI` 0..1 — 0..1 `Déclaration` (alimente) ; `FichierEDI` * — 1 `Utilisateur` (envoyé par)
- `Déclaration` * — 1 `Utilisateur` « rédacteur » ; `Déclaration` * — 0..1 `Utilisateur` « déposant »
- `Contribuable` 1 — 0..* `Paiement` ; `Paiement` 0..* — 0..1 `Déclaration` (règle) — un versement (acompte) peut exister sans déclaration
- `Paiement` * — 0..1 `CompteBancaire` (débite) ; `Paiement` 1 — 0..1 `Quittance`
- `Contribuable` 1 — 0..* `DemandeAttestation` ; `DemandeAttestation` * → 1 `TypeAttestation` ; `DemandeAttestation` 1 — 0..1 `Attestation`

### 6.3 Énumérations

- `Profil` = {rédacteur, responsableDéclaration, responsablePaiement, consultation} (décision 2B, remplace {déclarant, payeur, consultation} de 1B)
- `ModeDépôt` = {EFI, EDI}
- `ModePaiement` = {prélèvement, carte}
- `TypeVersement` = {acompteIS, reliquatIS, TVA, retenueSource, autre} (liste ouverte, hyp.)

### 6.4 États (pour les DET du ch.4 et le patron État du ch.7)

| Classe | Énumération | États | Transitions principales |
|---|---|---|---|
| `Déclaration` | EtatDéclaration | **Brouillon**, **En attente de validation**, **Déposée**, Remplacée | soumettre (Brouillon→EnAttente) ; invalider (EnAttente→Brouillon) ; signerEtDéposer [habilité] (EnAttente→Déposée) ; en workflow allégé déposer depuis Brouillon (RG10) ; rectificative déposée (Déposée→Remplacée). Sous-états de paiement de « Déposée » (1B) : facultatifs, au choix de M3 |
| `Paiement` | EtatPaiement | Brouillon, En attente de validation, Transmis, Payé, Rejeté | soumettre ; invalider ; signerEtDéposer (→Transmis = ordre envoyé) ; confirmation banque (→Payé, quittance) ; refus (→Rejeté, hyp. 2B incertitude 5) |
| `CompteAdhérent`, `Utilisateur` | EtatCompte | En attente d'activation, Actif, Désactivé | activer (agent DGI, RG3) ; désactiver (RG6) |
| `FichierEDI` | EtatFichierEDI | En instance, Accepté, Rejeté | contrôle niveau 1 réussi (création en instance ; échec = rien n'est enregistré) ; contrôle niveau 2 par lot → Accepté / Rejeté (RG13, RG14) |
| `DemandeAttestation` | EtatDemande | Soumise, En instruction, Délivrée, Refusée | [délivranceAutomatique] → Délivrée ; sinon → En instruction → Délivrée / Refusée (RG20) |
| `Mandat` | EtatMandat | Actif, Révoqué, Expiré | révoquer ; dateFin atteinte |

## 7. Règles de gestion (reprises de 2B §5.4, numéros inchangés)

- **RG1** Un contribuable est identifié de façon unique par son IF ; une entreprise possède en plus un ICE unique de 15 chiffres.
- **RG2** Seul un contribuable adhérent, par un utilisateur actif, accède aux téléservices authentifiés (déclarer, payer, demander une attestation).
- **RG3** Une adhésion, un utilisateur et tout ajout ultérieur ne deviennent actifs qu'après activation par la DGI.
- **RG4** Un utilisateur est rattaché à un seul compte adhérent et détient un ou plusieurs profils parmi Rédacteur, Responsable déclaration, Responsable paiement, Consultation. (« un seul compte » : hyp.)
- **RG5** La connexion exige identifiant, mot de passe et un code à usage unique envoyé à l'e-mail du compte.
- **RG6** L'adhérent désactive les utilisateurs, mandataires et délégués qui ne doivent plus agir ; un utilisateur désactivé ne peut plus se connecter.
- **RG7** Seul le Rédacteur saisit une déclaration ou un versement et envoie un fichier EDI.
- **RG8** Une déclaration soumise passe « en attente de validation » ; le Responsable déclaration la valide puis la dépose, ou l'invalide (retour au brouillon).
- **RG9** Une déclaration sans paiement est déposée par un Responsable déclaration ; une déclaration avec paiement et un versement, par un Responsable paiement.
- **RG10** Si l'adhérent a activé le workflow allégé, un même utilisateur saisit et dépose sans étape de validation.
- **RG11** Tout dépôt donne lieu à un accusé de prise en compte unique, numéroté et horodaté.
- **RG12** Une déclaration déposée n'est plus modifiable ; une correction se fait par une déclaration rectificative liée à l'originale (même type, même période). (« non modifiable » : hyp.)
- **RG13** Un fichier EDI n'est enregistré que s'il est un XML non vide, conforme au XSD, d'au plus 1 Mo, et porte l'IF du déclarant ou du délégataire.
- **RG14** Un fichier EDI est rejeté si une déclaration du même contribuable et du même exercice est en attente de validation.
- **RG15** Un adhérent délégué ne peut déclarer pour un contribuable que s'il dispose d'un mandat en cours de validité. (validité : hyp.)
- **RG16** Le paiement par carte est activé par défaut ; le prélèvement exige une autorisation certifiée par la banque et au moins un RIB enregistré.
- **RG17** Un paiement par prélèvement exige l'accord explicite du Responsable paiement au moment du dépôt.
- **RG18** Un relevé des déductions de TVA doit indiquer l'ICE de chaque fournisseur, sinon il est rejeté.
- **RG19** Une attestation porte un type, l'IF, un n° de registre d'entrée, un identifiant, une année et un code de vérification ; toute personne peut en vérifier l'authenticité sans compte.
- **RG20** Une attestation de régularité fiscale n'est délivrée que si le contribuable est à jour ; sinon un refus ou un état des irrégularités est produit. (hyp.)
- **RG21** Le défaut de télédéclaration ou de télépaiement entraîne une majoration de 1 %, au minimum 1 000 DH. (hors périmètre de calcul : citée seulement)
- **RG22** Les notifications sont envoyées à l'e-mail déclaré à l'adhésion ; les délais courent dès l'envoi.

## 8. Décisions et hypothèses retenues (2B §7)

1. Quatre profils (avec Consultation) ; pas de profil administrateur : le représentant légal administre le compte.
2. Signature du dépôt : opération `signerEtDéposer()` sans préciser la technique (certificat ou code) — à traiter au ch.3/ch.5.
3. Adhésion : variante en ligne avec activation par un agent DGI (RG3) ; la variante papier (ADC920F…) est citée.
4. Attestations : deux familles (délivrance automatique / instruction), état « En instruction », refus motivé.
5. Prélèvement rejeté : état « Rejeté » du versement, montant restant dû, nouvel essai possible.
6. Un seul acteur secondaire « Banque » pour le prélèvement ; « Plateforme de paiement (CMI) » pour la carte.
7. Un utilisateur ordinaire appartient à un seul compte adhérent ; le délégué agit via des mandats.
8. L'adhérent délégué joue le rôle de Rédacteur pour ses mandants.
9. L'IF reste l'identifiant du contribuable ; l'ICE est un attribut supplémentaire.
10. Le paiement est un CU séparé (CU12) qui **étend** le dépôt d'une déclaration avec paiement et peut aussi être lancé seul pour un versement.
11. Le fichier EDI est une classe avec son cycle de vie (en instance, accepté, rejeté).

## 9. Repères LaTeX du rapport (pour les \ref)

| Élément | Label |
|---|---|
| Chapitre 1 / 2 | `chap:prelim` / `chap:besoins` |
| Tableau des modules / des acteurs / des CU | `tab:modules` / `tab:acteurs` / `tab:cu` |
| Diagramme de contexte | `fig:ch1_contexte` |
| Généralisation des acteurs | `fig:ch1_acteurs` |
| DA télédéclaration + télépaiement | `fig:ch1_da_declaration` |
| DCU Adhésion et référentiel / Déclaration et paiement / Attestations et consultation | `fig:ch2_dcu_adhesion` / `fig:ch2_dcu_declaration` / `fig:ch2_dcu_attestation` |
| Fiches CU09 / CU12 | `tab:fiche_cu09` / `tab:fiche_cu12` |
| Tableau des classes candidates | `tab:classes` |

## 10. Changements

| Date | Auteur | Changement | Raison |
|---|---|---|---|
| v1 | M1 | `Profil` = {rédacteur, responsableDéclaration, responsablePaiement, consultation} au lieu de {déclarant, payeur, consultation} (1B) | décision 2B §3.3 (aide SIMPL-IR) |
| v1 | M1 | `Déclaration` : ajout de l'état « En attente de validation » entre Brouillon et Déposée | décision 2B §4.2, RG8 |
| v1 | M1 | `Habilitation` : classe d'association entre `Utilisateur` et `Contribuable` (et non plus `CompteAdhérent`–`Contribuable` comme dans 1B) ; attribut `profils [1..*]` | 2B : les profils sont portés par chaque utilisateur, pas par le compte ; un utilisateur peut cumuler des profils |
| v1 | M1 | Acteurs 1A « Contribuable » → Utilisateur adhérent et ses profils ; « Intermédiaire » → Adhérent délégué ; « Visiteur » (2B) fusionné dans Représentant légal | 2B §5.3 ; un seul visiteur agit dans le périmètre |
| v1 | M1 | `Paiement` — `Déclaration` : multiplicité 0..1 côté Déclaration (1B : 1) | un versement (acompte, retenue) peut exister sans déclaration (2B §4.2 B) |
| v1 | M1 | Modules notés MOD1..MOD6 dans ce fichier (M1..M6 dans 2B) | éviter la confusion avec les membres M1..M4 |
| v2 | M3 | `Mandat` : le rôle « délégué » est relié à `CompteAdhérent` (1) et non plus à `Contribuable` | ce sont le compte du délégué et ses utilisateurs qui agissent pour le mandant (RG15) ; allège les associations vers `Contribuable` |
| v2 | M3 | Responsabilité RG20 « être en règle » : `Contribuable.estEnRègle()` remplacée par `DemandeAttestation.vérifierSituation()` | une `Déclaration` connaît son contribuable, pas l'inverse : sinon cycle Contribuables ↔ Déclarations |
| v2 | M3 | Opérations métier ajoutées (issues des DS et DET) : `Déclaration` soumettre, invalider, signerEtDéposer, rectifier, remplacer ; `Paiement` soumettre, invalider, signerEtDéposer, confirmer, rejeter ; `Habilitation.autorise` ; `FichierEDI.contrôler` ; `Attestation.vérifier` (de classe) | confrontation DS ↔ DC ↔ DET (ch. 4) |
| v2 | M3 | Sous-états de paiement de « Déposée » (1B) non retenus ; le cycle de paiement est porté par `Paiement` | un versement existe aussi sans déclaration ; évite la redondance |
| v2 | M3 | `Paiement` : transition Rejeté → En attente de validation (`soumettre`, nouvel essai) (hyp.) | décision 2B n° 5 « nouvel essai possible » |
| v3 | M4 | (conception, ch. 7) `EtatDéclaration` : énumération d'analyse → classe abstraite «état» de même nom + 4 singletons `Brouillon`, `EnAttenteValidation`, `Déposée`, `Remplacée` ; idem `EtatPaiement` (5 états, non dessinés) | patron État (2A G7, squelette du ch. 5) ; aucun nom d'analyse changé |
| v3 | M4 | (conception) `périodeDébut` + `périodeFin` → attribut `période : Période` («datatype» début, fin : Date), aussi pour `Paiement.période` ; `/montantDû` → `montantDû()` | 1B §3.2 ; en base, `Période` redonne 2 colonnes |
| v3 | M4 | (conception) signatures complétées : `Déclaration.rectifier(u : Utilisateur) : Déclaration`, `signerEtDéposer(u) : AccuséRéception`, `Paiement.confirmer() : Quittance` ; ajouts `modifierLigne`, `changerEtat`, `EtatDéclaration.estModifiable()`, `Paiement.référenceTransaction` | DS ch. 4 (création de l'accusé, de la quittance) ; RG12 ; rapprocher la réponse de la banque |

## 11. Sections des membres

### M1 (ch. Intro, 1, 2) — produit
- Fichiers : `rapport/chap/00_intro.tex` (p. 3), `01_etude_preliminaire.tex` (p. 4-6, la p. 6 remplie aux 3/4),
  `02_besoins_fonctionnels.tex` (p. 7-9). Compilé avec rapport.tex : 9 pages au total à ce stade.
- Figures : `fig/ch1_contexte` (contexte dynamique), `fig/ch1_acteurs` (généralisation des acteurs),
  `fig/ch1_da_declaration` (DA à couloirs télédéclaration + télépaiement), `fig/ch2_dcu_adhesion`,
  `fig/ch2_dcu_declaration`, `fig/ch2_dcu_attestation`. Police imprimée ≥ 6,7 pt partout.
- Dans les DCU, l'inclusion de CU06 n'est dessinée que sur `ch2_dcu_attestation` (phrase explicative dans le texte).
- Le tableau des CU du rapport (tab:cu) n'a pas de colonne « acteurs secondaires » (seul CU12 en a : Banque, CMI).
- Le DA du ch.1 suit le cas « déclaration avec paiement » : couloirs Rédacteur, Simpl-DGI, Responsable paiement, Banque.
- Besoins opérationnels relevés au §1.1 du ch.1 (à reprendre par M2 au ch.3) : disponibilité 24 h/24 7 j/7 ; identifiant,
  mot de passe et code par e-mail ; chiffrement 256 bits ; fichiers EDI XML ≤ 1 Mo validés par XSD et contrôlés par lots ;
  pics de charge aux échéances ; volumes à estimer.

### M2 (ch. 3, 5) — produit
- Fichiers : `rapport/chap/03_besoins_techniques.tex` (2 pages), `05_conception_generique.tex` (2 pages). Chaque fichier
  commence par une garde qui passe à la page suivante s'il reste moins de 8 lignes (évite un titre de chapitre orphelin).
- Figures : `fig/ch3_deploiement.puml` (déploiement 3-tiers), `fig/ch3_cas_techniques.puml` (DCU technique),
  `fig/ch3_couches.tex` (TikZ **standalone**, compilé à part en `fig/ch3_couches.pdf` : voir l'en-tête du fichier ; pas de
  tikz dans rapport.tex), `fig/ch5_frameworks.puml` (squelette générique). Police imprimée ≥ 6,6 pt.
- Labels : `chap:techniques`, `chap:generique`, `tab:exigences`, `tab:frameworks`, `fig:ch3_deploiement`,
  `fig:ch3_cas_techniques`, `fig:ch3_couches`, `fig:ch5_frameworks`.
- Convention O / P : **O** = observé (site, charte, aides, cahier des charges EDI, presse) ; **P** = proposé par l'équipe.

**Exigences techniques (tab:exigences)** : ET01 Disponibilité 24/7 et pics (→CT09) ; ET02 Authentification mot de passe +
captcha + code e-mail, blocage (→CT01) ; ET03 Habilitations par profil, contribuable, mandat (→CT02) ; ET04 Confidentialité
TLS, loi 09-08, empreintes (→CT01, CT03) ; ET05 Signature et non-répudiation, accusé horodaté (→CT04) ; ET06 Traçabilité
(→CT08) ; ET07 Fichiers EDI XML/XSD ≤ 1 Mo, niveaux 1 et 2 (→CT05, CT09) ; ET08 Systèmes externes banques, CMI, e-mail
(→CT06) ; ET09 Documents PDF, code de vérification (→CT05) ; ET10 Poste client, ergonomie, fr/ar (→CT07) ; ET11 Intégrité :
brouillon, tout-ou-rien, pas de modification simultanée (→CT03, P) ; ET12 Volumétrie : 131 212 adhésions et > 24,5 M
d'opérations en 2024 ≈ 67 000/jour, pics supposés (→CT09).

**Architecture** : web 3-tiers ; nœuds : poste de l'usager, DMZ (pare-feu applicatif + répartiteur [seul élément observé],
serveurs web {number > 1}), zone interne DGI (serveurs d'application {number > 1}, poste de l'agent DGI, serveur de lots
EDI, SGBDR {réplication}), externes « Banques, CMI » (HTTPS) et « Messagerie » (SMTP).

**Exploitants** : *Utilisateur* (tous les acteurs humains du ch. 2 vus sous l'angle technique) ; *Ingénieur d'exploitation*
(DGI, hyp.).

**Cas d'utilisation techniques** (exploitant ; couche) :

| Id | Nom | Exploitant | Couche / partition |
|---|---|---|---|
| CT01 | S'authentifier (= face technique de CU06) | Utilisateur | Application |
| CT02 | Contrôler les habilitations | Utilisateur | Application |
| CT03 | Manipuler des objets métier | Utilisateur | Accès aux données |
| CT04 | Signer et horodater un dépôt | Utilisateur | Métier |
| CT05 | Échanger des fichiers (EDI, PDF) | Utilisateur | partition Intégration |
| CT06 | Communiquer avec les systèmes externes | Utilisateur | partition Intégration |
| CT07 | Naviguer et obtenir de l'aide | Utilisateur | Présentation |
| CT08 | Journaliser et auditer | Ingénieur d'exploitation | partition Exploitation |
| CT09 | Superviser, sauvegarder, lancer les lots | Ingénieur d'exploitation | partition Exploitation (+ Stockage) |

Délégations citées : CT02 → CT01 ; CT04 → CT08 ; CT05 → CT03.

**Couches** (noms du livre) : Présentation, Application, Métier, Accès aux données, Stockage ; partitions **Intégration**
(EDI, PDF, paiement, e-mail) et **Exploitation** (journal, audit, supervision, lots).

**Frameworks techniques (tab:frameworks) — propositions, pas les choix de la DGI** : Noyau présentation (Thymeleaf) ;
Noyau applicatif (Spring MVC, Bean Validation) ; Sécurité (Spring Security, 2e facteur par code e-mail, BCrypt, profils =
rôles) ; Noyau métier (Spring Boot, services transactionnels, une façade par catégorie) ; Signature et horodatage
(interface de signature : code à usage unique ou certificat) ; Accès aux données (JPA/Hibernate, Spring Data JPA,
PostgreSQL, verrou optimiste) ; Intégration : fichiers (JAXB + XSD, Spring Batch, OpenPDF, QR code) ; Intégration :
paiement, e-mail (passerelle + adaptateurs, Spring Mail asynchrone) ; Journalisation et audit (SLF4J/Logback, aspect AOP,
table d'audit) ; Exploitation (Actuator, Prometheus/Grafana, Nginx, sauvegardes). Justification Java : indices
`/wps/portal` (WebSphere Portal) et `login.do?method=` (style Struts) — déduction.

**Mécanismes (valeurs étiquetées)** : `{transactionnel}` (tout ou rien, ET11), `{audité}` (trace qui/quoi/quand, ET06),
`{habilitation = profil}` (profil vérifié avant l'appel, ET03), `{asynch}` (envoi d'e-mail).

**Squelette générique (fig:ch5_frameworks)** — classes génériques et noms à reprendre par M4 (ch. 6-7) :
- `ContrôleurCas` «controller» → concrètement `Ctrl<Cas>` (ex. `CtrlDéposerDéclaration`) ; n'appelle que la façade.
- `FaçadeCatégorie` «façade» (interface) → `I<Catégorie>` (ex. `IDéclarations`) ; réalisée par `ServiceCatégorie` →
  `Service<Catégorie>` (ex. `ServiceDéclarations`) {transactionnel, audité}.
- `Repository<T>` (interface : trouverParId, enregistrer) → `<Classe>Repository` (ex. `DéclarationRepository`).
- `ObjetMétier` {abstraite} (version : Entier pour le verrou optimiste ; déclencher(évt)) — `EtatObjet` «état»
  {abstraite} (traiter(o, évt)) : **patron État préparé**, appliqué au ch. 7 à `Déclaration` / `EtatDéclaration`
  (Brouillon, En attente de validation, Déposée, Remplacée).
- `PasserellePaiement` (interface : initier(p : Paiement) : Réf, consulterStatut(r)) réalisée par `AdaptateurPrélèvement`
  (→ Banque) et `AdaptateurCarte` (→ CMI) : **patron Adaptateur** ; la fabrique de passerelles est citée dans le tableau.
- `JournalAudit` «singleton» (tracer(qui, quoi, quand)).

**Composants d'exploitation** : «application» Portail des téléservices ; «application» Back-office DGI ; «batch»
Traitements EDI et échéances ; «DB instance» Base des téléservices (PostgreSQL répliqué) ; relais de messagerie.
Prototype proposé : « saisir puis déposer une déclaration de TVA » (2 facteurs, petit fichier EDI, paiement simulé, audit).

Décision 2 (§8) traitée : la technique de signature reste ouverte ; CT04 + patron Stratégie (code à usage unique ou
certificat) ; l'opération `signerEtDéposer()` du modèle n'a pas à changer.

### M3 (ch. 4) — produit
- Fichier : `rapport/chap/04_analyse.tex` (**4 pages**, p. 12-15 dans la compilation du 13/12). En tête : garde « saut de
  page s'il reste moins de 7 cm » (même idée que M2 ; supprimer les 3 premières lignes si l'équipe préfère gagner la place) ;
  `\intextsep` réduit localement (groupe `\begingroup ... \endgroup` interne au fichier, sans effet sur les autres chapitres).
  Les 5 grandes figures sont des flottants `[!htbp]` (évite les trous de bas de page) ; les deux DET sont côte à côte.
- Figures (PlantUML, `scale=0.44` → police imprimée 6,6 pt ; 6,55 pt pour `ch4_dc_comptes`) : `fig/ch4_categories`
  (paquetages), `fig/ch4_dc_comptes`, `fig/ch4_dc_declarations`, `fig/ch4_dc_attestations` (DC d'analyse par paires de
  catégories), `fig/ch4_ds_deposer` (DS CU09), `fig/ch4_ds_telepayer` (DS CU12), `fig/ch4_det_declaration`,
  `fig/ch4_det_paiement`.
- Labels : `chap:analyse`, `sec:ch4_categories`, `sec:ch4_statique`, `sec:ch4_dynamique`, `fig:ch4_categories`,
  `fig:ch4_dc_comptes`, `fig:ch4_dc_declarations`, `fig:ch4_dc_attestations`, `fig:ch4_ds_deposer`,
  `fig:ch4_ds_telepayer`, `fig:ch4_det_declaration`, `fig:ch4_det_paiement`, `tab:ch4_coherence`.

**Catégories d'analyse** (paquetages «category», graphe sans cycle ; ordre d'analyse = ordre des lignes) :

| Catégorie | Module | Classes | Dépend de (navigabilité dans ce sens) |
|---|---|---|---|
| Référentiel fiscal | MOD6 | TypeImpôt, TypeDéclaration, Echéance, TypeAttestation | — |
| Contribuables | MOD1 | Contribuable {abstraite}, PersonnePhysique, PersonneMorale | — |
| Comptes et habilitations | MOD1 | CompteAdhérent, Utilisateur, Habilitation, Mandat, CompteBancaire | Contribuables |
| Déclarations | MOD2 | Déclaration, LigneDéclaration, FichierEDI, AccuséRéception | Contribuables, Comptes et habilitations, Référentiel fiscal |
| Paiements | MOD3 | Paiement, Quittance | Déclarations, Contribuables, Comptes et habilitations |
| Attestations | MOD4 | DemandeAttestation, Attestation | Contribuables, Référentiel fiscal, Déclarations et Paiements («consulte», RG20) |

MOD5 Consultation : aucune catégorie (vues sur Déclarations, Paiements, Attestations). Pour M4 : une façade par catégorie
(`IDéclarations`, `IPaiements`…) ; aucune classe d'une catégorie « basse » ne référence une catégorie « haute ».

**Classes d'analyse finales** (attributs sans type technique ; seuls types = énumérations ; opérations métier) :

| Classe | Attributs | Opérations (origine) |
|---|---|---|
| `Contribuable` {abstraite} | identifiantFiscal {unique}, adresse | — (`estEnRègle()` retirée, voir §10) |
| `PersonnePhysique` | nom, prénom, cnie | — |
| `PersonneMorale` | raisonSociale, formeJuridique, ice [0..1] {unique}, numéroRC [0..1] | — |
| `CompteAdhérent` | numéroAdhésion {unique}, dateAdhésion, emailNotification, workflowAllégé, état : EtatCompte | activer(), désactiver() (CU02, RG3, RG6) |
| `Utilisateur` | identifiant {unique}, nom, email, état : EtatCompte | activer(), désactiver() |
| `Habilitation` (classe d'association Utilisateur–Contribuable) | profils : Profil [1..*], dateDébut, dateFin [0..1] | autorise(profil) (DS CU09, RG9) |
| `Mandat` | référence, dateDébut, dateFin [0..1], état : EtatMandat | estValide(), révoquer() (RG15, CU04) |
| `CompteBancaire` | rib {unique}, banque, autorisationPrélèvement | — |
| `Déclaration` | référence {unique}, périodeDébut, périodeFin, modeDépôt : ModeDépôt, avecPaiement, dateDépôt [0..1], /montantDû, état : EtatDéclaration | soumettre(), invalider(motif), signerEtDéposer(déposant), rectifier(), remplacer() (DS CU09, DET) |
| `LigneDéclaration` | rubrique, montant | — |
| `FichierEDI` | nomFichier, dateEnvoi, taille, état : EtatFichierEDI, motifRejet [0..1] | contrôler() (contrôle niveau 2, RG13, RG14) |
| `AccuséRéception` | numéro {unique}, dateHeure | (créé par `Déclaration.signerEtDéposer`) |
| `Paiement` | référence {unique}, typeVersement : TypeVersement, période, montant, mode : ModePaiement [0..1], dateDépôt [0..1], état : EtatPaiement | soumettre(), invalider(motif), signerEtDéposer(mode, compte), confirmer(), rejeter(motif) (DS CU12, DET) |
| `Quittance` | numéro {unique}, dateEncaissement, montant | (créée par `Paiement.confirmer`) |
| `DemandeAttestation` | numéro {unique}, dateDemande, annéeConcernée, état : EtatDemande, motifRefus [0..1] | instruire(), vérifierSituation() (RG20), délivrer(), refuser(motif) (CU13, CU14) |
| `Attestation` | numéroRegistre, identifiant, année, codeVérification {unique}, dateDélivrance | <u>vérifier(champs)</u> opération **de classe** (CU15, RG19) |
| `TypeImpôt` | code {unique}, libellé | — |
| `TypeDéclaration` (métaclasse) | code {unique}, libellé, périodicité, versionSchéma | — |
| `Echéance` | période, dateLimite | — |
| `TypeAttestation` (métaclasse) | code {unique}, libellé, délivranceAutomatique | — |

**Associations finales** (`A m1 → m2 B` = navigable de A vers B seulement ; `—` = bidirectionnelle, même catégorie) :
- `PersonnePhysique`, `PersonneMorale` —|> `Contribuable` {complet, disjoint}
- `CompteAdhérent` 0..1 → 1 « titulaire » `Contribuable`
- `CompteAdhérent` 1 ◆— 1..* `Utilisateur` (composition, RG4)
- `Utilisateur` * → 1..* `Contribuable` « agit pour », classe d'association `Habilitation` (une seule par couple)
- `Mandat` 0..* → 1 « mandant » `Contribuable` ; `Mandat` 0..* — 1 « délégué » `CompteAdhérent` (**changé**, §10)
- `CompteAdhérent` 1 — 0..* `CompteBancaire`
- `Déclaration` * → 1 « déclarant » `Contribuable` ; `Déclaration` * → 1 `TypeDéclaration`
- `Déclaration` * → 1 `Utilisateur` « rédigée par » ; `Déclaration` * → 0..1 `Utilisateur` « déposée par »
- `Déclaration` 1 ◆— 1..* `LigneDéclaration` ; `Déclaration` 1 — 0..1 `AccuséRéception`
- `Déclaration` 0..1 « initiale » — 0..* « rectificatives » `Déclaration` (rectifie)
- `FichierEDI` 0..1 — 0..1 `Déclaration` (alimente) ; `FichierEDI` * → 1 `Utilisateur` « envoyé par »
- `Paiement` 0..* → 0..1 `Déclaration` (règle) ; `Paiement` * → 1 `Contribuable` ; `Paiement` * → 0..1 `CompteBancaire` (débite) ; `Paiement` 1 — 0..1 `Quittance`
- `DemandeAttestation` * → 1 « demandeur » `Contribuable` ; `DemandeAttestation` * → 1 `TypeAttestation` ; `DemandeAttestation` 1 — 0..1 `Attestation` (produit) ; `DemandeAttestation` ..> `Déclaration`, `Paiement` «consulte»
- `TypeDéclaration` * → 1 `TypeImpôt` ; `TypeDéclaration` 1 — 0..* `Echéance`

**Énumérations** : `Profil` {rédacteur, responsableDéclaration, responsablePaiement, consultation} ; `ModeDépôt` {EFI, EDI} ;
`ModePaiement` {prélèvement, carte} ; `TypeVersement` {acompteIS, reliquatIS, TVA, retenueSource, autre} ;
`EtatDéclaration` {brouillon, enAttenteValidation, déposée, remplacée} ; `EtatPaiement` {brouillon, enAttenteValidation,
transmis, payé, rejeté} ; `EtatFichierEDI` {enInstance, accepté, rejeté} ; `EtatDemande` {soumise, enInstruction, délivrée,
refusée} ; `EtatCompte` {enAttenteActivation, actif, désactivé} ; `EtatMandat` {actif, révoqué, expiré}.

**Contraintes / règles rattachées** : RG1, RG19 → {unique} ; RG4 → composition ; RG9 → `Habilitation.autorise(profilRequis)`
avec profilRequis = responsablePaiement si `avecPaiement`, sinon responsableDéclaration ; RG10 → garde [workflowAllégé]
(lue via rédacteur → CompteAdhérent) ; RG11 → 1 — 0..1 AccuséRéception + numéro {unique} ; RG12 → déposée ⇒ non
modifiable, rectificative même type et même période ; RG13, RG14 → `FichierEDI.contrôler()` ; RG15 → habilitation d'un
utilisateur du délégué sur un mandant ⇒ `Mandat.estValide()` ; RG16 → `autorisationPrélèvement` ; RG17 → paramètre
`accord` du dépôt ; RG20 → `DemandeAttestation.vérifierSituation()` ; /montantDû = somme des montants des lignes.

**Opérations identifiées par les DS** (`:Simpl-DGI` joue le rôle de contrôle → `CtrlDéposerDéclaration`,
`CtrlTélépayerVersement` selon la convention `Ctrl<Cas>` de M2) :
- DS CU09 (nominal, A1, E1) : acteur → contrôle : `choisir(d)`, `signerEtDéposer(d)`, `invalider(d, motif)` ; contrôle →
  `h : Habilitation` : `ok := autorise(profilRequis)` ; contrôle → `d : Déclaration` : `signerEtDéposer(u)`,
  `invalider(motif)` ; `d` crée `AccuséRéception` ; `opt [d.avecPaiement]` + `ref CU12` ; `ref CU06` au début.
  `h` = habilitation (u, d.déclarant), atteinte depuis l'utilisateur connecté `u`.
- DS CU12 (nominal, A1, E2) : acteur → contrôle : `signerEtDéposer(p, mode, cb, accord)` ; contrôle → `p : Paiement` :
  `signerEtDéposer(prélèvement, cb)` ou `signerEtDéposer(carte)`, puis `confirmer()` (crée `Quittance`) ou
  `rejeter(motif)` ; **messages asynchrones** vers les acteurs : `ordrePrélèvement(réf, rib, montant)` → Banque,
  `résultat(réf, débitOk)` ← Banque ; `demanderAutorisation(réf, montant)` → CMI, `autorisation` ← CMI.
  Correspondance ch. 5 (M2) : `PasserellePaiement.initier(p)` réalisée par `AdaptateurPrélèvement` (ordrePrélèvement) et
  `AdaptateurCarte` (demanderAutorisation) ; le retour de la banque appelle le service, qui appelle `p.confirmer()` ou
  `p.rejeter(motif)`.
- Retours vers l'acteur (→ vues d'IHM du ch. 6) : contenu et /montantDû de la déclaration ; accusé de prise en compte ;
  confirmation d'invalidation (rédacteur averti) ; quittance disponible ; avis de rejet (montant dû).

**États (DET)** — événements = opérations ci-dessus :
- `Déclaration` : [*] → Brouillon (saisir, ou FichierEDI accepté) ; Brouillon : `modifier / recalculer montantDû` (interne) ;
  Brouillon → En attente de validation : `soumettre` ; En attente → Brouillon : `invalider(motif)` ; En attente → Déposée :
  `signerEtDéposer(u) [profil requis]` ; Brouillon → Déposée : `signerEtDéposer(u) [workflowAllégé]` ; En attente :
  `entry / avertir le responsable` ; Déposée : `entry / créer l'accusé`, `rectifier / créer une rectificative` (interne) ;
  Déposée → Remplacée : `remplacer` ; Brouillon → [*] : `supprimer` (hyp.).
- `Paiement` : [*] → Brouillon (saisir) ; Brouillon → En attente : `soumettre` ; En attente → Brouillon : `invalider(motif)` ;
  En attente → Transmis : `signerEtDéposer(mode, compte) [profil requis] / envoyer l'ordre` ; Transmis → Payé :
  `confirmer / créer la quittance` ; Transmis → Rejeté : `rejeter(motif)` ; Rejeté → En attente : `soumettre` (nouvel
  essai, hyp.). Carte : `signerEtDéposer(carte)` puis `confirmer` aussitôt (autorisation CMI obtenue avant le dépôt).
- Autres classes à état (pas de DET, < 4 états) : `FichierEDI`, `DemandeAttestation`, `CompteAdhérent`/`Utilisateur`,
  `Mandat` : voir §6.4 et les énumérations ci-dessus.

**Scénarios retenus** (ids des fiches du ch. 2) : CU09 nominal, A1, A2, E1, E2 + aux limites (après dépôt d'une période, seule
une rectificative est possible) ; CU12 nominal, A1, E2, E3. DS : CU09 nominal+A1+E1 ; CU12 nominal+A1+E2 ; les autres sont
des gardes ou transitions des DET.

**Hypothèses ajoutées par M3 (marquées \hyp ou « nous supposons » dans le ch. 4)** : brouillon supprimable ; versement
rejeté soumis de nouveau ; carte refusée = rien n'est enregistré ; `LigneDéclaration` 1..* conservé (le formulaire EFI crée
toutes les rubriques du modèle dès la création).

**Pour M4 (ch. 7)** : patron État sur `Déclaration` et `Paiement` (événements ci-dessus) ; navigabilités = sens des
dépendances (ex. `Paiement.déclaration`, pas de collection de paiements dans `Déclaration`) ; `/montantDû` → `montantDû()` ;
`Attestation.vérifier(champs)` → opération de classe (recherche par code) ; `Habilitation` → classe ordinaire
`HABILITATION(#idUtilisateur, #idContribuable, dateDébut, dateFin)` + profils multivalués (table `HABILITATION_PROFIL` ou
ensemble) ; héritage `Contribuable` → stratégie au choix (une table par classe conseillée par 1B).

### M4 (ch. 6, 7, conclusion) — produit
- Fichiers : `rapport/chap/06_conception_preliminaire.tex` (fin p. 17 + p. 18), `07_conception_detaillee.tex` (p. 18-20),
  `08_conclusion.tex` (p. 20). Rapport complet : **20 pages** (compilation du 13/12, deux passes, marge ≈ 3 lignes en
  p. 20). Le ch. 6 garde la « garde » de M2 avec un seuil réduit à 6 lignes ; le ch. 7 règle localement (groupe)
  `\intextsep`, `\textfloatsep`, `\topfraction`, `\textfraction`, `\floatpagefraction` pour que les deux figures
  tiennent en haut de la même page ; `\pk` (clé soulignée) et `\regle` (règle à droite) définies dans le fichier.
- Figures : `fig/ch7_dc_detaille` (DC détaillé Déclarations + Paiements + patron État, échelle 0,44 → 6,6 pt),
  `fig/ch7_dc_technique` (façades, services, repository, passerelle et adaptateurs, échelle 0,445 → 6,7 pt).
  `fig/ch7_dc_technique_complet` = même figure **avec les deux contrôleurs**, non incluse (place) : pour la vidéo.
  Pas de figure ch6 (schéma de navigation abandonné faute de place ; l'enchaînement est donné en une phrase).
- Labels : `chap:preliminaire`, `tab:ihm`, `chap:detaillee`, `fig:ch7_dc_detaille`, `fig:ch7_dc_technique`. Le schéma
  relationnel est une liste (pas de tableau numéroté).

**Applications (postes de travail en client léger)** : espace public (sans connexion) ; espace adhérent du Portail des
téléservices (menu selon le profil) ; Back-office DGI (hyp.). Une vue = une page servie par `Ctrl<Cas>`.

**Vues (tab:ihm)** — id, cas :
IHM01 Adhésion en ligne (CU01) · IHM02 Connexion (CU06) · IHM03 Vérification d'attestation (CU15, public) ·
IHM04 Accueil de l'espace (CU06, CU09 : contribuables, éléments en attente) · IHM05 Gestion du compte (CU03–05) ·
IHM06 Choix de la déclaration (CU07, CU10) · IHM07 Formulaire en ligne EFI (CU07, CU10) · IHM08 Envoi et suivi EDI
(CU08) · IHM09 Récapitulatif à signer (CU09) · IHM10 Accusé de prise en compte (CU09) · IHM11 Saisie d'un versement
(CU11) · IHM12 Paiement (CU12) · IHM13 Résultat du paiement (CU12) · IHM14 Vos attestations (CU13) · IHM15 Votre
compte fiscal (CU16) · IHM16 Demandes d'activation (CU02) · IHM17 Instruction d'attestation (CU14) · IHM18 Référentiel
fiscal (CU17). Dépôt avec paiement : IHM04 → IHM09 → IHM12 → IHM10 ; résultat d'un prélèvement (IHM13) plus tard.

**Classes conçues (fig:ch7_dc_detaille)** — types : `Chaîne`, `Entier`, `Booléen`, `Décimal`, `Date`, `DateHeure`,
`Liste<T>` (Java : String, long, boolean, BigDecimal, LocalDate, LocalDateTime, List) ; attributs privés, `{gelé}` =
fixé par le constructeur.
- `Déclaration` : - référence, période, modeDépôt {gelé} ; - avecPaiement ; - dateDépôt [0..1] ; - déclarant :
  Contribuable, type : TypeDéclaration, rédacteur : Utilisateur {gelé} ; - déposant [0..1] ; - initiale : Déclaration
  [0..1] ; + modifierLigne(r : Chaîne, m : Décimal), montantDû() : Décimal, soumettre(), invalider(motif : Chaîne),
  signerEtDéposer(u : Utilisateur) : AccuséRéception, rectifier(u : Utilisateur) : Déclaration, remplacer() ;
  ~ changerEtat(e : EtatDéclaration). Associations : *→1 `état` ; 1 ◆→ 1..* `lignes` ; 1 → 0..1 `accusé`.
- `EtatDéclaration` {abstraite} «état» : soumettre(d), invalider(d, motif), signerEtDéposer(d, u), rectifier(d, u) :
  Déclaration, remplacer(d), estModifiable() : Booléen ; défaut = exception « transition interdite ». Singletons :
  `Brouillon` (soumettre, signerEtDéposer [workflowAllégé], estModifiable = vrai), `EnAttenteValidation` (invalider,
  signerEtDéposer), `Déposée` (rectifier, remplacer), `Remplacée` (aucun).
- `Paiement` : - référence {gelé}, typeVersement, période, montant, mode [0..1], dateDépôt [0..1],
  référenceTransaction [0..1], état : EtatPaiement, contribuable {gelé}, compteDébité : CompteBancaire [0..1] ;
  + soumettre(), invalider(motif), signerEtDéposer(m : ModePaiement, cb : CompteBancaire), confirmer() : Quittance,
  rejeter(motif). Associations : 0..* → 0..1 `déclaration` ; 1 → 0..1 `quittance`.
- `LigneDéclaration` (rubrique {gelé}, montant), `AccuséRéception` (numéro, dateHeure {gelé}), `Quittance` (numéro,
  dateEncaissement, montant {gelé}). `FichierEDI` (non dessinée) : garde l'énumération `EtatFichierEDI`, navigable
  vers `Déclaration` (0..1), ajoute `chemin`.
- Navigabilités : sens des dépendances entre catégories ; inverses = requêtes paginées des repositories.

**Classes techniques (fig:ch7_dc_technique)** : `CtrlDéposerDéclaration` «controller» (choisir(idD), signerEtDéposer(idD),
invalider(idD, motif) : Vue) ; `CtrlTélépayerVersement` (signerEtDéposer(idP, m, idCb, accord) : Vue) — redirige si
avecPaiement ; `IDéclarations` «façade» (listerEnAttente(u, page), signerEtDéposer(idD, u) : AccuséRéception,
invalider(idD, motif, u)) ← `ServiceDéclarations` {transactionnel, audité} → `DéclarationRepository`
(trouverEnAttente(c, page)) ; `IPaiements` (signerEtDéposer(idP, m, idCb, accord, u), suivreTransmis()) ←
`ServicePaiements` → `IDéclarations` (dépôt joint, même transaction ; sens Paiements → Déclarations) et →
`PasserellePaiement` (initier(p) : Chaîne, consulterStatut(réf) : Statut) ← `AdaptateurPrélèvement`, `AdaptateurCarte`.
`PaiementRepository` cité seulement. Le message asynchrone `résultat(réf, débitOk)` du DS CU12 est réalisé par
`suivreTransmis()` (ordonnanceur, interroge `consulterStatut`) : la partition Intégration n'appelle pas le métier.

**Schéma relationnel (§7.2)** : PostgreSQL + JPA ; `Contribuable` = **une table par classe** (JOINED) ; `Habilitation` =
table de liens `HABILITATION(#idUtilisateur, #idContribuable, dateDébut, dateFin)` + `HABILITATION_PROFIL(#idUtilisateur,
#idContribuable, profil)` avec CHECK ; tables : CONTRIBUABLE, PERSONNE_PHYSIQUE, PERSONNE_MORALE, COMPTE_ADHERENT
(#idTitulaire unique), UTILISATEUR (#idCompte, cascade), HABILITATION, HABILITATION_PROFIL, MANDAT (#idMandant,
#idDélégué → COMPTE_ADHERENT), COMPTE_BANCAIRE, TYPE_IMPOT, TYPE_DECLARATION, DECLARATION (périodeDébut, périodeFin,
état = code, version, #idDéclarant, #codeType, #idRédacteur, #idDéposant, #idInitiale), LIGNE_DECLARATION
(#idDéclaration, numLigne), ACCUSE_RECEPTION et QUITTANCE (clé étrangère unique non nulle), FICHIER_EDI (#idEnvoyéPar,
#idDéclaration unique nullable), PAIEMENT (#idContribuable, #idDéclaration, #idCompteBancaire nullables). Classes d'état :
pas de table. Fichiers EDI et PDF : fichiers + métadonnées (hyp.).
