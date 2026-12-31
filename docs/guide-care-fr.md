# Guide CARE : déploiement et parcours de démonstration

> **État : guide en cours de validation.** Les parcours de laboratoire et de
> pharmacie ne sont pas démontrés de bout en bout avec les rôles métier.
> Les actions non vérifiées sont signalées ci-dessous et ne doivent pas être
> considérées comme opérationnelles.

Ce guide accompagne le déploiement CARE de ce dépôt. Les personnes, la clinique
et les données cliniques illustrées sont fictives. Elles ne constituent ni des
consignes médicales ni des données à utiliser pour des soins.

Les captures sont des extraits de l'interface en français. Dans l'installation
examinée, le français a été chargé temporairement dans le navigateur pour les
réaliser : la traduction de certains écrans et de certains libellés de
référentiels reste incomplète. Les écrans peuvent varier selon la version,
les droits et les formulaires configurés.

**Périmètre restant à compléter :** ce document ne constitue pas encore une
documentation exhaustive de CARE. Les captures ne couvrent pas chaque action
visuelle, notamment l'intégralité de l'éditeur de questionnaire. Les parcours
avec les rôles métier, la mise en
service d'un questionnaire de constantes et les codages CIM-10 et LOINC de
la demande restent à valider avant d'être enseignés comme opérationnels.

<div class="saut-de-page"></div>

## Table des matières

- [0. Comprendre les notions avant de commencer](#notions)
    - [Vue d'ensemble du parcours patient](#parcours-patient)
    - [Les acteurs et les objets du parcours](#acteurs-et-objets)
    - [Standards et terminologies](#standards-et-terminologies)
- [1. Déployer l'application](#deploiement)
    - [Prérequis](#prerequis)
    - [Configuration et démarrage](#configuration-demarrage)
    - [Vérification](#verification)
- [2. Administration initiale](#administration-initiale)
    - [Établissement](#etablissement)
    - [Choisir la langue de l'interface](#langue-interface)
    - [Créer l'établissement](#creer-etablissement)
    - [Services et personnel](#services-personnel)
    - [Lieux, laboratoire et pharmacie](#lieux-laboratoire-pharmacie)
    - [Ordre de préparation avant la première formation](#ordre-preparation)
    - [Dictionnaire de consultation : jeux de valeurs](#dictionnaire-consultation)
    - [Créer et préparer un questionnaire de consultation](#questionnaire-consultation)
    - [Préparer les observations et les examens de laboratoire](#observations-examens)
    - [Préparer la devise de facturation](#devise-facturation)
    - [Préparer le catalogue et les achats de pharmacie](#catalogue-achats)
    - [Administration courante et gestion d'un incident](#administration-incidents)
- [3. Consultation et prescription](#consultation-prescription)
    - [Accueil, rendez-vous et file d'attente](#accueil-rendez-vous)
    - [Patient et prise en charge](#patient-prise-en-charge)
    - [Triage, consultation et ordonnance](#triage-ordonnance)
    - [Trame de formation et contrôle des acquis](#formation-controle)
- [4. Demande et résultats de laboratoire](#demande-resultats-laboratoire)
- [5. Pharmacie et stock](#pharmacie-stock)
    - [Facturation et règlement](#facturation-reglement)
    - [Autres accès de délivrance et limites](#delivrance-limites)
- [6. Générer le PDF](#generer-pdf)

<div class="saut-de-page"></div>

<a id="notions"></a>

## 0. Comprendre les notions avant de commencer

Ce guide est destiné à un administrateur débutant et aux personnes qui
préparent des formations. Il décrit l'installation examinée, pas un protocole
de soins. Faites valider les formulaires, codes, unités, tarifs, droits et
circuits par les responsables compétents avant leur utilisation réelle.
Un parcours marqué « non validé » doit être testé dans votre environnement
avant toute formation qui le présente comme fonctionnel.

<a id="parcours-patient"></a>

### Vue d'ensemble du parcours patient

![Infographie du parcours patient, de l'accueil à la consultation, au laboratoire, à la pharmacie et à la facturation](parcours-patient-fhd-fr.png)

L'illustration est un **parcours indicatif**, pas un protocole médical ni une
preuve que tous les écrans sont opérationnels. Le patient peut ne pas avoir
besoin de laboratoire ou de médicaments ; les résultats peuvent conduire à
une nouvelle consultation. La facturation peut intervenir à différents
moments, notamment **avant la délivrance** : les flèches ne fixent pas son
ordre obligatoire. L'administration d'un médicament reste distincte de sa
délivrance.

Le symbole **$** de cette illustration désigne le dollar américain (**USD**),
devise cible retenue pour ce guide. Il ne prouve pas que l'installation
photographiée est configurée en USD : les captures financières ci-dessous
montrent encore des roupies indiennes (**INR**, ₹).

| Étape du parcours | Où la retrouver dans le guide |
| --- | --- |
| Accueil, rendez-vous et file d'attente | Section 3, « Accueil, rendez-vous et file d'attente » |
| Prise des signes vitaux | Section 3, « Triage, consultation et ordonnance » ; configuration du questionnaire en section 2 |
| Consultation | Section 3, « Triage, consultation et ordonnance » |
| Prescription d'examens | Section 4, création d'une demande de service |
| Laboratoire et examens | Section 4, file du laboratoire et rapport |
| Résultats de laboratoire | Section 4, approbation et consultation du rapport |
| Prescription de médicaments | Section 3, « Triage, consultation et ordonnance » |
| Pharmacie | Section 5, stock et délivrance |
| Facturation | Section 2, « Préparer la devise de facturation », puis section 5, « Facturation et règlement » |

<a id="acteurs-et-objets"></a>

### Les acteurs et les objets du parcours

| Terme | Explication pour débuter |
| --- | --- |
| Établissement | Structure de soins configurée dans CARE. Ses paramètres contiennent notamment les services, lieux et référentiels locaux. |
| Service | Équipe ou unité organisationnelle, par exemple consultation, laboratoire ou pharmacie ; les utilisateurs et lieux peuvent y être rattachés. |
| Emplacement | Lieu physique ou logique, par exemple salle de consultation ou pharmacie centrale. Un lieu de stockage utilisable peut nécessiter une configuration supplémentaire. |
| Patient | Personne dont le dossier est suivi. Rechercher un dossier existant avant d'en créer un autre. |
| Prise en charge | Épisode ou contexte de soins rattaché à un patient : consultation, actes, demandes et résultats peuvent y être associés. |
| Questionnaire | Formulaire composé de questions ; ses réponses ne deviennent pas nécessairement des observations cliniques codées sans configuration et vérification. |
| Observation | Valeur ou constat associé à un patient, par exemple une mesure ou un résultat ; distinguer la définition du type de mesure de la valeur effectivement recueillie. |
| Demande et rapport | La demande sollicite un examen ; le rapport contient les résultats et leur validation. L'une ne remplace pas l'autre. |
| Prescription, délivrance, administration | Prescrire est demander un traitement ; délivrer est remettre un médicament ; administrer est constater son administration. Ces événements sont distincts. |
| Produit, lot, stock | Une fiche décrit le produit ; un lot identifie des unités avec notamment une péremption ; le stock représente les quantités disponibles. |

<a id="standards-et-terminologies"></a>

### Standards et terminologies : à quoi servent-ils ?

- **FHIR R5** est une version de la norme HL7 de représentation et d'échange
  d'informations de santé. Elle définit des ressources comme `Patient`,
  `Encounter` (prise en charge), `Observation`, `ServiceRequest` (demande),
  `DiagnosticReport`, `MedicationRequest`, `MedicationDispense` et
  `MedicationAdministration`. Elles représentent des objets différents. Le
  vocabulaire FHIR présent dans CARE ne prouve pas que toutes ses interfaces
  ou API soient entièrement conformes à FHIR R5. Voir la
  [présentation officielle FHIR R5](https://hl7.org/fhir/R5/overview.html).
- Un **système de codes** (*CodeSystem*) définit des concepts et leurs codes ;
  un **jeu de valeurs** (*ValueSet*) sélectionne des codes provenant d'un ou
  plusieurs systèmes. Un codage comporte notamment le système et le code,
  éventuellement une version et un libellé. Deux libellés proches ne rendent
  pas deux codes équivalents. Créer un jeu de valeurs n'installe pas la
  terminologie qu'il référence. Voir les
  [terminologies FHIR R5](https://hl7.org/fhir/R5/terminologies.html).
- **SNOMED CT** est une terminologie clinique contenant notamment des
  concepts de symptômes et de diagnostics. Dans l'essai, `49727002` désigne
  « Cough » dans le référentiel utilisé ; vérifier le concept, sa version et
  son contexte avant de l'employer. [Présentation SNOMED CT](https://www.snomed.org/what-is-snomed-ct).
- **LOINC** identifie notamment des observations et examens. Dans cet essai,
  `718-7` désigne une observation d'hémoglobine. Son usage pour un résultat
  ne signifie pas que la demande d'examen elle-même est codée en LOINC.
  [Informations et licence LOINC](https://loinc.org/license/).
- **CIM-10** (*ICD-10* en anglais) est une classification internationale des
  maladies, notamment utilisée pour le classement et les statistiques ;
  elle n'est pas interchangeable automatiquement avec SNOMED CT.
  [Classification des maladies de l'OMS](https://www.who.int/standards/classifications/classification-of-diseases).
- **UCUM** est un système de codes d'unités de mesure. Le code de l'unité
  doit correspondre à la grandeur et à la méthode retenues : ne pas se fier
  uniquement au texte affiché. [Documentation UCUM](https://ucum.org/ucum).

Vérifiez les droits d'utilisation, licences, versions, traductions et règles
locales applicables à chaque terminologie ; un libellé peut rester en anglais.
Les correspondances entre systèmes et les interprétations médicales exigent
une validation spécialisée.

<a id="deploiement"></a>

## 1. Déployer l'application

<a id="prerequis"></a>

### Prérequis

- Serveur Linux 64 bits, Docker Engine et son plugin Compose, Make, Git,
  OpenSSL et curl. Prévoir au minimum 2 processeurs, 4 Go de mémoire et
  40 Go de stockage ; dimensionner davantage pour la production.
- Pour la production, DNS pointant vers le serveur, ports TCP 80 et 443
  accessibles, et sortie HTTPS autorisée.
- Stockage persistant pour PostgreSQL et MinIO ; sauvegardes testées et
  copiées hors du serveur. Ne pas exposer directement les services internes.

<a id="configuration-demarrage"></a>

### Configuration et démarrage

Depuis la racine du dépôt :

```sh
make init
```

Modifier localement `backend.env.local` et `frontend.env.local`, sans les
committer. Configurer notamment le domaine, l'adresse ACME, les secrets
Django, PostgreSQL et MinIO, les URL publiques, les références du frontal
et du serveur CARE, et le répertoire de sauvegarde. Les mots de passe
PostgreSQL et MinIO doivent être cohérents avec les URL et les variables
correspondantes. Utiliser des secrets uniques et gérer leur transmission
de manière sécurisée.

Pour le français, inclure `fr` dans `REACT_ALLOWED_LOCALES` et renseigner
`REACT_CUSTOM_REMOTE_I18N_URL` avec l'URL de base publique, sans `/fr.json`.
Les variables du frontal sont incorporées à l'image lors de sa construction.

```sh
make config
make build
make up
make ps
make superuser
```

`make config` peut générer une clé Django si la valeur modèle est encore
présente. **Attention : `make build` récupère les références configurées et
force la réinitialisation des clones dans `sources/`** ; sauvegarder d'abord
toute modification locale. `make superuser` est interactif : ne pas publier
le mot de passe créé.

Pour un essai local HTTP, configurer `CARE_LOCAL_DOMAIN` et
`CARE_LOCAL_PUBLIC_URL`, résoudre le nom sur la machine, puis utiliser
`make local`. Cette commande reconstruit les images et démarre les services ;
elle affecte donc l'environnement existant. Ne pas utiliser ce mode ni son
code OTP de développement en production.

<a id="verification"></a>

### Vérification

```sh
make ps
make logs-backend
curl -I "https://care.example.com/"
curl -I "https://care.example.com/health/"
curl -I "https://care.example.com/fr.json"
```

Remplacer le domaine d'exemple. Vérifier les services, les migrations, le
certificat et la connexion de l'administrateur. Pour examiner les journaux
sans les suivre indéfiniment, interrompre `make logs-backend` avec Ctrl+C.
Consulter le [README technique](../README.md) pour les sauvegardes, la
restauration et la rotation des secrets.

**Limite de langue constatée :** `/fr.json` répond en JSON, mais
`/locale/fr.json` renvoie la page HTML du frontal. La version observée charge
d'abord cette dernière URL et peut donc rester en anglais malgré la sélection
du français. La redirection de cette seule requête vers `/fr.json` a été
appliquée temporairement dans le navigateur des captures, sans modification
du serveur. Corriger et tester la distribution de cette ressource avant de
promettre une interface française en exploitation.

<a id="administration-initiale"></a>

## 2. Administration initiale

**Responsable :** administrateur. **Prérequis :** application accessible et
compte administrateur créé. Vérifiez ensuite les référentiels et configurez
ceux qui manquent selon les procédures ci-dessous.

<a id="etablissement"></a>

### Établissement

Ouvrez l'espace de connexion du personnel, saisissez l'identifiant et le mot
de passe du compte administrateur créé, puis sélectionnez **Se connecter**.
Dans la version observée, le choix de l'espace du personnel reste libellé
« Staff sign-in ».

![Champs de connexion du personnel](connexion-fr.png)

<a id="langue-interface"></a>

### Choisir la langue de l'interface

**Responsable :** chaque utilisateur pour son propre navigateur.
**Prérequis :** la langue souhaitée doit être activée dans le déploiement ;
pour le français, voir la configuration de la section 1.

1. Une fois connecté, sélectionnez votre nom en bas du menu latéral, puis
   **Profil**. Si le menu est réduit, sélectionnez d'abord l'icône du profil.

![Accès au profil depuis le menu utilisateur](langue-profil-fr.png)

2. Dans votre propre profil, ouvrez l'onglet **Preferences** (préférences).
   Ce libellé est resté en anglais dans la version examinée. Si l'interface
   est en anglais, le chemin est **Profile > Preferences > Language
   Selection**.
3. Dans **Choix de la langue**, ouvrez la liste et sélectionnez
   **Français**. La sélection s'applique immédiatement, sans bouton
   d'enregistrement supplémentaire.

![Français sélectionné dans les préférences de langue](langue-selection-fr.png)

4. Vérifiez que le sélecteur affiche **Français** et que les menus traduits
   s'affichent en français. Dans l'essai, la sélection était toujours
   présente après navigation vers un autre écran puis retour au profil.

La préférence d'interface observée est conservée dans le stockage local du
navigateur : elle n'est pas une configuration globale de tous les comptes
et sa synchronisation entre appareils n'a pas été démontrée. Un autre profil
de navigateur peut nécessiter un nouveau choix ; l'effacement des données du
site peut le supprimer. Ne confondez pas ce réglage avec les langues de
communication renseignées dans les informations du profil.

Si **Français** n'est pas proposé, demandez à l'administrateur technique
de vérifier les langues activées et l'image du frontal. Si le français est
sélectionné mais que les écrans restent en anglais, vérifiez également la
distribution des traductions décrite en section 1 : dans l'installation
examinée, certaines traductions restent incomplètes même après sélection.

<a id="creer-etablissement"></a>

### Créer l'établissement

Dans l'organisation de gouvernance concernée, ouvrez **Établissements >
Ajouter un établissement**. Renseignez
son nom, son type, son adresse et les champs obligatoires, puis créez-le.
Revenez ensuite à l'accueil et ouvrez sa fiche. Dans la démonstration,
l'établissement se nomme « CARE - Clinique de démonstration ».

![Début du formulaire de création d'établissement](etablissement-creation-fr.png)

![Nom de l'établissement de démonstration](etablissement-fr.png)

<a id="services-personnel"></a>

### Services et personnel

Dans les paramètres de l'établissement, ouvrez **Services**, puis ajoutez
les services de consultation, de laboratoire et de pharmacie.

![Services de démonstration configurés](services-fr.png)

Dans l'organisation, ouvrez **Utilisateurs > Ajouter un utilisateur**.
Renseignez les informations obligatoires et attribuez les responsabilités
adaptées.

![Champs d'identité du personnel](utilisateur-creation-fr.png)

Choisissez la méthode de création du mot de passe, puis créez le compte.
Ne partagez pas les mots de passe dans le guide.

![Choix de la méthode de création du mot de passe](utilisateur-mot-de-passe-fr.png)

Dans la fiche du compte, onglet **Services**, sélectionnez **Rattacher un
service**, choisissez le service et le rôle de l'établissement, puis
confirmez.

![Rattachement d'un utilisateur à un service](utilisateur-service-fr.png)

Vérifiez les droits effectifs avec chaque compte avant utilisation. Exemple
de compte de démonstration :

![Fiche du pharmacien de démonstration](utilisateur-pharmacien-fr.png)

Les comptes créés sont `docs-admin-demo`, `doc-asha-demo`,
`nurse-kiran-demo`, `lab-tech-demo` et `pharmacien-demo`. Aucun mot de passe
n'est inclus dans ce guide.

<a id="lieux-laboratoire-pharmacie"></a>

### Lieux, laboratoire et pharmacie

Dans **Paramètres > Emplacements**, créez les lieux nécessaires. La
démonstration comprend une salle de consultation, un laboratoire et une
pharmacie centrale. Un emplacement de stockage doit également être configuré
pour l'inventaire ; la présence d'un lieu ne suffit pas à prouver qu'il est
sélectionnable pour la délivrance.

![Emplacements de démonstration](emplacements-fr.png)

Pour chaque lieu, sélectionnez **Modifier > Gérer l'organisation**, choisissez
le service correspondant et sélectionnez **Ajouter une organisation**. Dans
la démonstration, les services de consultation, laboratoire et pharmacie ont
été rattachés à leurs lieux respectifs. Sélectionnez seulement les services
autorisés : ce rattachement participe aux droits d'accès du lieu.

![Service de laboratoire rattaché à son emplacement](service-lieu-laboratoire-fr.png)

Après ce rattachement, les quatre comptes métier de démonstration se
connectent et peuvent lire la prise en charge via l'API. Le compte laboratoire
peut lire la demande et le rapport, et le compte pharmacie peut lire le stock
de la pharmacie centrale. Ces contrôles de lecture ne valident pas leurs
droits d'écriture ni un parcours complet dans l'interface.

Dans **Paramètres > Définitions d'activités**, créez une catégorie de
laboratoire puis une activité de demande de service active, associée à un
examen et au lieu approprié.

![Catégorie d'activités de laboratoire](laboratoire-catalogue-fr.png)

L'activité de démonstration utilise le code SNOMED CT `26604007` :
**ce n'est pas un code LOINC**. Une observation fictive d'hémoglobine,
associée au code LOINC `718-7`, lui a été ajoutée comme observation requise.
Le codage de l'observation ne transforme pas le code de la demande en LOINC.
Dans le code source CARE examiné, le jeu de valeurs système utilisé pour le
code de l'activité référence SNOMED CT. La configuration et la validation d'une
demande directement codée en LOINC restent donc à étudier avant utilisation.
Les échantillons requis doivent être configurés selon le circuit réel ; aucun
échantillon n'était requis pour cet essai.

Dans **Paramètres > Produit**, vérifiez le catalogue utilisable par la
pharmacie. Au premier essai, aucun produit actif n'était présent :

![Catalogue des produits vide](produits-fr.png)

Une catégorie et une fiche de connaissance actives ont ensuite été créées
pour « Paracétamol démonstration 500 mg » dans **Base de connaissances
produit**. Cette fiche ne constitue pas un lot en stock.

![Fiche de connaissance produit de démonstration](fiche-produit-fr.png)

<a id="ordre-preparation"></a>

### Ordre de préparation avant la première formation

1. Définir les responsables de l'établissement, des droits, des terminologies,
   du laboratoire et de la pharmacie. Créer l'établissement, les services,
   les comptes et les emplacements, puis vérifier les rattachements.
2. Inventorier les formulaires et listes de codes déjà présents ; vérifier
   l'accès aux systèmes de codes et leur licence. Préparer les jeux de valeurs
   locaux, puis les questionnaires de consultation.
3. Créer si nécessaire les définitions d'observations et d'échantillons,
   puis les activités qui les référencent. Vérifier leurs services et lieux.
4. Préparer les produits, le fournisseur et les tarifs ; recevoir un lot
   fictif avant le test de délivrance.
5. Tester chaque parcours avec un patient fictif et **chaque rôle réel** :
   lecture, création, modification et validation selon ses autorisations.
   Consigner les versions, résultats, anomalies et responsable de validation.

Ne pas charger aveuglément des données de développement sur un environnement
partagé ou de production. Une liste vide peut résulter de droits, d'un
filtre, du statut, du périmètre d'établissement ou d'un référentiel absent :
vérifier ces points avant de recréer des éléments.

<a id="dictionnaire-consultation"></a>

### Dictionnaire de consultation : jeux de valeurs

**Responsables :** administrateur et référent clinique/terminologique.
**Prérequis :** connaître le formulaire concerné, l'établissement et le
système de codes autorisé. Une modification peut affecter plusieurs écrans.

**Étape 1.** Depuis les paramètres de l'établissement, ouvrez **Formulaires > Jeux de
   valeurs**. Le contenu distingue **This facility** (cet établissement) et
   **Shared catalogue** (catalogue partagé). L'administration générale
   propose également **Valuesets** : elle concerne un périmètre différent.

**Étape 2.** Dans le catalogue partagé, recherchez par exemple `Symptom`, puis ouvrez
   **Aperçu** pour vérifier les codes proposés. Le jeu système observé
   porte le slug `system-symptom-code` et utilise SNOMED CT.

**Étape 3.** Pour préparer une adaptation locale, choisissez **Customize** sur ce jeu.
   Vérifiez le parent, le titre et le slug. **Facility customization**
   conserve le slug du parent ; **Separate value set** crée un jeu distinct
   qui devra être choisi explicitement dans le questionnaire concerné.

![Informations d'un jeu de valeurs fictif en cours de création](jeu-valeurs-creation-fr.png)

**Étape 4.** Examinez les règles héritées et choisissez les inclusions ou exclusions
   nécessaires. **Use parent rules** combine les règles du parent et les
   règles locales ; les exclusions priment. Une inclusion sans concept ni
   filtre peut inclure **tous les codes** du système choisi : ne l'utilisez
   pas si une liste restreinte est attendue.

**Étape 5.** Pour ajouter un concept précis, choisissez le système puis recherchez et
   vérifiez le code et son libellé. Le code SNOMED CT `49727002` a été
   vérifié pendant l'essai ; ce n'est pas une liste de symptômes complète ni
   une recommandation clinique. L'image montre le choix du système.

![Choix du système SNOMED et ajout d'un concept à une règle](jeu-valeurs-concept-fr.png)

**Étape 6.** Contrôlez l'aperçu, les exclusions et les usages concernés avec le
   responsable clinique avant d'enregistrer. Rouvrez ensuite le formulaire
   visé et testez les valeurs proposées avec un utilisateur de formation.

**Attention :** la personnalisation par établissement concerne les sélections
qui utilisent le slug concerné, pas nécessairement celles épinglées à un jeu
précis ; une préférence utilisateur enregistrée peut également prévaloir.
L'exemple d'inclusion ci-dessus a été examiné mais **pas enregistré**. Une
personnalisation effective et son impact de bout en bout restent à valider.
Dans l'installation HTTP de développement, l'éditeur de jeu de valeurs a
nécessité une adaptation temporaire de `crypto.randomUUID()` dans le
navigateur ; elle ne sécurise pas HTTP. Utiliser HTTPS et retester sans cette
adaptation pour l'exploitation.

<a id="questionnaire-consultation"></a>

### Créer et préparer un questionnaire de consultation

**Responsables :** administrateur et référent clinique. **Prérequis :** jeux
de valeurs des réponses et unités disponibles, contenu validé et établissement
sélectionné. Exemple de formation : « Constantes - formation ».

**Étape 1.** Ouvrez **Paramètres > Questionnaires > Créer un questionnaire**.
   Renseignez le titre, le slug et la description. Le slug est un identifiant
   technique : choisissez-en un stable et unique dans son périmètre.

![Informations initiales d'un questionnaire de formation](questionnaire-informations-fr.png)

**Étape 2.** Choisissez **Brouillon** comme statut et **Prise en charge** comme type de
   sujet pour un formulaire rattaché à une consultation. Enregistrez avec
   **Save Questionnaire**. Dans l'essai, le formulaire vide a été enregistré
   en brouillon, sans activation clinique.

![Statut brouillon du questionnaire](questionnaire-statut-fr.png)

![Type de sujet prise en charge](questionnaire-sujet-fr.png)

**Étape 3.** Depuis la fiche, ouvrez **Edit Questions**, puis **Add First Question**.
   Saisissez le titre et, si nécessaire, le texte d'aide ; choisissez le type
   de réponse et les options **Obligatoire**, **Répétable** ou **Lecture
   seule** uniquement si elles correspondent au besoin. L'onglet **Logic**
   permet de préparer la logique ; testez séparément toute condition créée.

**Étape 4.** Pour une mesure numérique, le type **Quantity** demande un jeu d'unités
   dans **Unit Options**. Dans l'éditeur observé, **UCUM Units (Instance)**
   était sélectionnable ; **Default Unit** propose une unité par défaut,
   mais l'utilisateur peut en choisir une autre. Le jeu complet d'unités ne
   garantit donc pas, à lui seul, que seules les unités appropriées sont
   proposées : faites valider et testez le choix.

![Aperçu de la question fictive Pouls et du champ d'unité, non enregistrés](questionnaire-apercu-fr.png)

**Étape 5.** Dans **Coding**, recherchez le code d'observation pertinent et vérifiez
   son système, son code et son libellé. À titre d'essai non enregistré,
   la recherche de `heart rate` a proposé `8867-4` et l'éditeur affichait
   **LOINC: 8867-4** après sélection. La recherche directe par ce code n'a
   pas retourné de résultat lors de cet essai : rechercher aussi le libellé
   et vérifier le code exact. Les champs supplémentaires, tels que l'heure
   ou la méthode de prélèvement, sont à choisir selon le formulaire.

**Étape 6.** Vérifiez l'aperçu et les erreurs, puis **Enregistrer les modifications
   v2** pour créer la version. Depuis la fiche, contrôlez **Aperçu du
   formulaire**, les organisations/services associés et les versions avant
   toute activation. Faites valider le formulaire puis testez une saisie
   fictive avec le rôle concerné ; contrôlez dans le dossier que la réponse
   et, si attendu, l'observation codée et son unité sont bien enregistrées.

**Limite :** seule la création du questionnaire vide en brouillon et
l'exploration temporaire d'une question ont été réalisées. La question
« Pouls », son unité, son code, sa sauvegarde, son activation et la création
effective d'une observation n'ont pas été validés de bout en bout. Les
libellés anglais cités sont ceux de la version examinée. Les captures
illustrent les étapes disponibles en français, pas l'intégralité de l'éditeur.

<a id="observations-examens"></a>

### Préparer les observations et les examens de laboratoire

**Responsables :** administrateur et responsable de laboratoire. Préparer
d'abord les définitions, puis les demandes ; la création d'une définition ne
produit pas de résultat patient.

**Étape 1.** Ouvrez **Paramètres > Définitions d'observations > Créer**. Renseignez
   **Titre**, **Identifiant d'URL**, **Description**, **Catégorie**, **Type
   de données** et **Code LOINC**. Vérifiez le **Statut** : le formulaire
   observé proposait **Actif** par défaut.

![Champs généraux d'une définition d'observation](observation-definition-fr.png)

**Étape 2.** Dans les détails complémentaires, choisissez l'**Unité**, la méthode et
   le site corporel si pertinents. Ajoutez des composants pour une mesure
   composée et des interprétations seulement si le laboratoire les a
   validés. Contrôlez code, type, unités et composants avant de créer.

**Étape 3.** Si l'examen exige un prélèvement, ouvrez **Définitions
   d'échantillons > Créer**. Saisissez le titre, le slug, la description,
   le statut et le **Type de prélèvement effectué**. Renseignez selon le
   circuit le prélèvement, la quantité attendue (**Expected Quantity** dans
   l'interface observée), la méthode, le site et la préparation du patient.

![Informations générales et type de prélèvement d'une définition d'échantillon](echantillon-formulaire-fr.png)

   Complétez les informations du contenant, sa capacité, le volume minimal
   et la préparation selon les instructions validées du laboratoire.
   L'interface observée traduit un champ du contenant par **Gélule /
   Capsule** : faites confirmer sa signification et sa valeur avant usage.
   Vérifiez les champs puis sélectionnez **Enregistrer**.

![Champs du contenant et du volume minimal d'un échantillon](echantillon-contenant-fr.png)

   Le formulaire a été examiné sans créer de définition ; le parcours
   d'échantillon n'a pas été validé de bout en bout. Ne déduisez pas qu'un
   examen réel ne nécessite aucun prélèvement de l'essai fictif ci-dessous.

**Étape 4.** Ouvrez **Définitions d'activités**. Créez ou sélectionnez d'abord la
   catégorie pertinente, puis créez l'activité. Renseignez le titre, le slug,
   la description, l'utilisation, la catégorie, la catégorie de ressource,
   la nature **Demande de service**, le statut et le code adapté.

![Informations générales d'une définition d'activité](activite-definition-fr.png)

**Étape 5.** Dans **Exigences / Conditions**, sélectionnez les observations requises,
   les échantillons nécessaires, le service de santé et les emplacements ;
   associez les tarifs si votre circuit l'exige. Vérifiez également les codes
   de rapport si utilisés. Enregistrez, rouvrez la définition et vérifiez son
   apparition dans le sélecteur de demande.

![Exigences d'échantillon, observations, tarifs, service et emplacements](activite-exigences-fr.png)

Dans la démonstration, l'observation d'hémoglobine `718-7` a été liée à
l'activité fictive et le rapport a pu être produit par l'administrateur.
L'activité utilise toutefois le code SNOMED CT `26604007` : la demande codée
LOINC n'a pas été démontrée. Les images des formulaires montrent des champs
vides, non une configuration clinique validée.

<a id="devise-facturation"></a>

### Préparer la devise de facturation

**Quand :** avant de saisir les tarifs, d'enregistrer un paiement ou de
former l'équipe à la facturation. **Responsables :** administrateur
technique et responsable financier. **Devise cible de cet exemple :** dollar
américain, code international **USD**. Le symbole `$` seul peut désigner
d'autres dollars ; indiquez « USD » dans les documents et consignes.

> **Étape bloquée dans la version examinée.** Aucune procédure de réglage
> en USD n'a été validée dans l'interface ou la configuration de ce dépôt.
> L'application et certains rapports affichent actuellement la roupie
> indienne (₹). Les montants des comptes, factures et paiements examinés ne
> portent pas de devise propre. Il ne suffit donc pas de remplacer ₹ par $
> ou de modifier la langue du profil. Ne présentez pas la facturation en USD
> comme fonctionnelle tant que les travaux et contrôles ci-dessous ne sont
> pas terminés.

1. **Fixer la règle financière.** Faites confirmer par écrit l'USD comme
   devise unique de l'établissement, les règles locales d'arrondi, de taxes
   et de remises, ainsi que les mentions attendues sur les documents. Le
   choix entre USD et CDF, les comptes multidevises et les conversions
   automatiques ne sont pas validés.
2. **Protéger l'existant.** Faites inventorier par l'administrateur
   technique les tarifs, prestations, comptes, factures, paiements et
   rapports existants. Faites vérifier une sauvegarde et sa restauration
   avant toute intervention. Les montants déjà affichés en roupies ne
   doivent pas être considérés automatiquement comme des dollars.
3. **Choisir le traitement des données.** Pour une démonstration, privilégiez
   une installation et une base distinctes, sans données financières
   existantes. Pour une base à conserver, faites définir et approuver une
   migration précisant la devise d'origine, le traitement des historiques,
   les éventuels taux et dates de conversion et les contrôles comptables.
   Une sauvegarde ne vaut pas autorisation de supprimer ou convertir les
   données ; ne modifiez pas la base partagée sans accord.
4. **Faire réaliser l'adaptation technique.** Le responsable technique doit
   adapter et vérifier ensemble l'enregistrement ou l'interprétation de la
   devise, les écrans de saisie et de consultation, les calculs, les
   impressions et les rapports. La version examinée contient notamment des
   constantes INR dans le frontal et un symbole ₹ par défaut dans le filtre
   monétaire des rapports. Aucune variable ni commande de configuration USD
   prête à l'emploi n'a été validée pour ce dépôt.
5. **Tester le circuit complet dans l'environnement isolé.** Après
   adaptation, créez un tarif fictif de `10,00 USD`, ajoutez deux unités à un
   compte et créez une facture sans taxe ni remise : le total attendu est
   `20,00 USD`. Enregistrez un paiement fictif de `5,00 USD` ; vérifiez un
   reste dû de `15,00 USD`. Rouvrez le compte et comparez les montants et la
   devise dans les tarifs, prestations, factures, paiements, reçus,
   impressions, rapports et écrans de pharmacie. Testez également les taxes,
   remises, annulations et remboursements applicables à votre circuit.
6. **Valider et illustrer.** Faites approuver les résultats par les deux
   responsables avant toute mise en service. Capturez ensuite, en français,
   le réglage de devise s'il existe, le tarif, la facture et le paiement
   validés en USD ; ajoutez-les à ce guide avec la version testée. Les
   captures de prix et de compte ci-dessous montrent encore ₹ : elles
   illustrent les écrans existants et ne démontrent pas ce test.

<a id="catalogue-achats"></a>

### Préparer le catalogue et les achats de pharmacie

**Responsables :** administrateur, pharmacien et responsable des tarifs.
**Prérequis :** lieu de stockage autorisé, catalogue, fournisseur et règles
de facturation validés.
Terminez d'abord l'étape « Préparer la devise de facturation ».

**Étape 1 — produit.** Dans **Paramètres > Base de connaissances produit**,
créez d'abord une catégorie si nécessaire avec **Ajouter une catégorie**.
Ouvrez-la, puis choisissez **Ajouter des connaissances produit**. Renseignez
**Nom**, **Identifiant d'URL**, **Catégorie**, **Unité de base**, statut et
type de produit. Pour un médicament, renseignez et faites vérifier les
informations de définition pertinentes, notamment la forme galénique et les
voies d'administration. Enregistrez avec **Créer** et rouvrez la fiche.
Une fiche active ne crée pas de stock.

![Informations générales lors de la création d'une fiche produit](produit-formulaire-fr.png)

**Étape 2 — fournisseur.** Dans l'administration générale, ouvrez
**Organisations > Fournisseurs > Ajouter une organisation**. Saisissez le
**Nom** obligatoire et une description permettant d'identifier le
fournisseur, puis sélectionnez **Créer une organisation**. Retrouvez-le
dans la liste et vérifiez qu'il est sélectionnable lors d'une livraison.
Pour l'exercice, le fournisseur créé est clairement identifié comme fictif.

![Champs de création d'une organisation fournisseur](fournisseur-formulaire-fr.png)

**Étape 3 — tarifs.** Ouvrez **Paramètres > Définitions des tarifs**,
sélectionnez **Ajouter une catégorie** si elle manque, puis ouvrez cette
catégorie et choisissez **Ajouter une définition**. Renseignez le titre,
le slug, la catégorie et le statut, puis les informations complémentaires
nécessaires.

![Informations générales d'une définition tarifaire](tarif-formulaire-fr.png)

Dans **Éléments de tarification**, contrôlez le prix de base, le prix de
vente public, le prix d'achat et, si applicables, les taxes et remises ;
vérifiez le récapitulatif avant de créer. La devise cible est le **dollar
américain (USD)**, mais l'installation de démonstration affiche la roupie
indienne (**INR**, ₹). Cette capture illustre les champs uniquement : elle ne
valide pas un tarif en USD. Ne transposez pas les montants fictifs en
production et ne les interprétez pas comme des dollars.

![Champs de prix, taxes et remises dans la définition tarifaire](tarif-prix-fr.png)

**Étape 4 — stock.** Vérifiez le produit proposé à la réception, puis suivez
la section 5 pour enregistrer la livraison, le lot et sa réception.
Contrôlez ensuite la quantité disponible et le lieu avant de tester une
ordonnance.

Les formulaires de ces captures ont été examinés sans créer de nouveaux
éléments. Le fournisseur fictif et la catégorie tarifaire utilisés pour la
réception existaient déjà ; les permissions de création n'ont pas été testées
pour tous les rôles. Une fiche de connaissance, une ordonnance, une livraison
et un lot sont des objets distincts.

<a id="administration-incidents"></a>

### Administration courante et gestion d'un incident

**Chaque jour ou selon la politique de l'établissement :**

1. Vérifiez que le personnel autorisé peut se connecter, que les files
   attendues sont accessibles et que les sauvegardes se sont terminées.
   Vérifiez l'espace disque et les alertes ; ne consultez pas inutilement
   les dossiers patients pour effectuer ces contrôles.
2. À l'arrivée, au changement de service ou au départ d'un collaborateur,
   vérifiez les rattachements et les droits avec le responsable concerné.
   Désactivez ou retirez les accès devenus inutiles selon la procédure
   locale ; ne réutilisez pas un compte pour une autre personne.
3. Avant de modifier un jeu de valeurs, un questionnaire ou un catalogue,
   identifiez son responsable, ses utilisateurs, sa version, le changement
   demandé et les tests à refaire. Préparez le changement en environnement
   de test et faites-le valider avant sa mise en service.
4. Pour une sauvegarde immédiate, le responsable technique peut utiliser
   `make backup-now` après vérification de l'environnement ; cette commande
   redémarre le service de sauvegarde. Elle ne remplace ni la copie externe
   protégée ni un essai de restauration. Le
   [README technique](../README.md#backups-and-restore) décrit les sauvegardes
   PostgreSQL et MinIO ; la restauration modifie les données et doit d'abord
   être testée sur une copie isolée.

**Si un écran ou une valeur paraît incorrect :** arrêtez l'action concernée,
notez l'heure, l'étape, le message exact, le rôle et la version de
l'application, sans diffuser de données sensibles dans un ticket. Vérifiez
la disponibilité du service, les filtres, le statut de la ressource et les
droits de l'utilisateur. En cas d'incertitude sur un résultat clinique ou
une délivrance, prévenez le responsable métier et appliquez la procédure de
continuité de l'établissement. Ne modifiez pas un résultat déjà validé et
ne relancez pas une opération susceptible de créer un doublon sans consigne
du responsable.

<a id="consultation-prescription"></a>

## 3. Consultation et prescription

**Responsables :** infirmier ou infirmière pour le triage, médecin pour la
consultation et la prescription. **Prérequis :** établissement et
utilisateurs configurés, accès au registre et formulaires cliniques adaptés.
**Résultat visé après validation :** constantes enregistrées, observation et
diagnostic codés, et prescription consultable dans la prise en charge. La
saisie des constantes n'est pas encore validée dans la démonstration.

<a id="accueil-rendez-vous"></a>

### Accueil, rendez-vous et file d'attente

Recherchez le patient dans le registre avant toute création. S'il n'existe
pas, sélectionnez **Ajouter un nouveau patient**, renseignez les champs
obligatoires et enregistrez. Vérifiez le pays du téléphone et les champs
géographiques demandés par l'installation.

![Champs principaux du formulaire patient](patient-formulaire-fr.png)

**Rendez-vous.** Depuis le dossier, sélectionnez **Programmer un
rendez-vous**. Dans **Réserver un rendez-vous**, choisissez le type de
ressource — **Praticien**, **Emplacement** ou **Service de santé** — puis la
ressource, la date et un créneau disponible. Complétez le motif si nécessaire,
vérifiez les informations et confirmez la réservation ; retrouvez-la ensuite
dans les rendez-vous du patient ou dans le menu **Rendez-vous**. Un créneau
exige un agenda et des disponibilités configurés ; s'il n'y en a pas, faites
vérifier le planning et les droits plutôt que de supposer la réservation faite.

![Actions du dossier patient, dont programmer un rendez-vous](patient-actions-fr.png)

**File d'attente.** Dans le menu de l'établissement, ouvrez **Files
d'attente**, vérifiez la date et le praticien, puis ouvrez la file appropriée.
Si elle manque, un utilisateur autorisé peut choisir **Créer une file
d'attente**, renseigner l'intitulé et la date, puis confirmer. Les points de
service et catégories de tickets doivent être configurés pour le circuit
local. Lorsque la génération de tickets est activée et autorisée, l'action
correspondante dans le dossier du patient permet de choisir une ressource et
une catégorie avant création ; vérifiez ensuite le ticket dans la file.
Suivez les états d'attente et d'appel selon la procédure de l'établissement.
Une réservation ne prouve pas à elle seule qu'un ticket a été créé.

![Début du formulaire de création d'une file d'attente](file-attente-creation-fr.png)

**Validation :** les écrans de réservation et de création de file ont été
ouverts avec l'administrateur, sans réservation ni création de file.
La génération d'un ticket et le parcours complet avec un agent d'accueil
restent à tester ; les dates du calendrier étaient partiellement en anglais.

<a id="patient-prise-en-charge"></a>

### Patient et prise en charge

Depuis le dossier trouvé ou créé, sélectionnez **Créer une prise en charge**,
choisissez le type ambulatoire et le service, puis démarrez la prise en charge.
Vérifiez que son statut est **En cours**.

<a id="triage-ordonnance"></a>

### Triage, consultation et ordonnance

Le formulaire dédié aux constantes FHIR, incluant pouls et pression
artérielle, n'a pas été trouvé dans le parcours testé. Ne pas considérer le
triage complet avant de le configurer et de vérifier l'enregistrement de ces
valeurs avec le compte infirmier.

**Prise des signes vitaux, une fois configurée et validée :** l'infirmier
ouvre la prise en charge du bon patient et le questionnaire de constantes
validé, saisit les mesures et leurs unités selon les protocoles locaux,
contrôle l'identité, les valeurs et l'heure, puis enregistre. Il vérifie
ensuite que les données apparaissent dans le dossier et signale toute anomalie
selon la procédure clinique. La configuration du questionnaire est décrite
en section 2 ; aucune valeur ni aucun seuil médical n'est prescrit ici.
Ce scénario cible n'a **pas** été validé de bout en bout dans cette instance.

Depuis l'aperçu de la prise en charge, le médecin peut ouvrir les formulaires
**Symptômes** et **Diagnostic**, renseigner les champs et enregistrer.
Un symptôme et un diagnostic fictifs ont été enregistrés pour la
démonstration.

![Actions de consultation](consultation-actions-fr.png)

![Exemple de champs de gravité et de vérification du symptôme](symptome-champs-fr.png)

Pour prescrire, sélectionner **Médicament / Traitement**, rechercher un
médicament, renseigner la posologie et la fréquence, puis enregistrer.
Vérifier ensuite l'ordonnance dans **Traitements / Médicaments**.

![Action de prescription](prescription-action-fr.png)

![Recherche de médicament dans le formulaire](prescription-recherche-fr.png)

**Résultat observé :** prise en charge en cours, symptôme, diagnostic et
prescription fictifs enregistrés. La lecture des données confirme le code
SNOMED CT `49727002` pour le symptôme « Cough » ; deux diagnostics fictifs
portent aussi ce code SNOMED CT, et non un code CIM-10. Cela ne démontre ni
la saisie d'une observation SNOMED ni le scénario demandé en CIM-10.
Dans le code source CARE examiné, le jeu de valeurs du diagnostic utilise
SNOMED CT ; l'ajout et la validation de la CIM-10 restent à étudier.
Les opérations dans l'interface ont été effectuées avec l'administrateur,
pas avec les comptes infirmier et médecin.

<a id="formation-controle"></a>

### Trame de formation et contrôle des acquis

1. Présentez les objets de la section 0, la confidentialité et les limites
   du jeu de données fictif. Faites identifier à l'apprenant son rôle, son
   établissement et son service ; ne partagez pas de compte.
2. Montrez la recherche du patient et la distinction entre dossier et prise
   en charge. Faites retrouver le dossier fictif avant toute création.
3. Faites ouvrir la prise en charge, identifier les formulaires disponibles,
   puis réaliser le symptôme, le diagnostic et la prescription fictifs
   autorisés par le rôle. N'enseignez pas les constantes comme fonctionnelles
   tant que leur configuration n'a pas passé les tests de la section 2.
4. Expliquez le passage demande → rapport → validation, puis prescription →
   délivrance → administration. Faites vérifier quel événement a réellement
   été enregistré ; ne confondez ni les statuts ni les personnes responsables.
5. Pour chaque exercice, notez le compte et son rôle, les prérequis, les
   actions, le résultat visible, les anomalies et la décision du formateur.
   Si une action est refusée ou qu'une valeur est incohérente, interrompez
   l'exercice et faites vérifier les droits et la configuration ; ne
   contournez pas le problème en utilisant systématiquement l'administrateur.

<a id="demande-resultats-laboratoire"></a>

## 4. Demande et résultats de laboratoire

**Responsables :** médecin pour la demande et la consultation des résultats ;
technicien de laboratoire pour l'exécution et la validation.
**Prérequis :** prise en charge active, activité d'examen et référentiels
adaptés, droits du laboratoire et circuit de résultats configurés.
**Résultat attendu :** demande terminée et résultat validé consultable depuis
la prise en charge.

Dans la prise en charge, ouvrez **Demandes de service** puis
**Créer une demande de service**.

![Action de création d'une demande](demande-action-fr.png)

Sélectionnez l'activité de laboratoire configurée et enregistrez. Dans la
démonstration, « Bilan sanguin de demonstration (CBC) » a été sélectionné.

![Sélection de l'activité de laboratoire](demande-activite-fr.png)

Dans l'emplacement **Laboratoire**, ouvrez **Demandes de services** et
l'onglet **Actif**. Avant sa clôture, la demande fictive y apparaissait ;
**Voir les détails** ouvrait sa fiche. Ce contrôle dans l'interface a été
effectué avec l'administrateur ; le compte de laboratoire a ensuite été
vérifié en lecture par l'API, après rattachement du service à l'emplacement.

![Onglets de la file des demandes du laboratoire](laboratoire-file-fr.png)

Dans la fiche de la demande, sélectionnez **Générer un rapport**, saisissez
le résultat et une conclusion clairement identifiée comme fictive, puis
**Enregistrer les résultats**. Contrôlez les données avant de sélectionner
**Approuver les résultats** ; l'approbation est irréversible. Une fois le
rapport définitif, sélectionnez **Marquer comme terminé** et renseignez la
note de clôture.

![Résultat fictif enregistré dans le rapport](laboratoire-resultat-fr.png)

Depuis la prise en charge, ouvrez **Rapports de diagnostic** pour consulter
le rapport définitif et son résultat.

![Résultat du rapport consulté dans la prise en charge](rapport-consultation-fr.png)

**Résultat observé :** le rapport fictif a été enregistré et approuvé, la
demande est **Terminée**, et le résultat apparaît dans les rapports de la
prise en charge. Ces opérations ont été réalisées avec l'administrateur,
pas avec le technicien ni le médecin. La demande elle-même utilise un code
SNOMED CT et non LOINC ; le scénario demandé avec une demande LOINC reste à
vérifier.

Dans cette installation HTTP, la page de saisie du rapport a d'abord échoué
sur l'accès aux périphériques multimédias. Pour poursuivre cet essai, le
navigateur a temporairement simulé l'absence de périphériques ; cela ne
valide ni la caméra ni le fonctionnement sans adaptation du navigateur.

<a id="pharmacie-stock"></a>

## 5. Pharmacie et stock

**Responsable :** pharmacien ou pharmacienne. **Prérequis :** produit
pharmaceutique configuré, emplacement de stock admissible, fournisseur,
catégorie tarifaire, ordonnance et droits appropriés. Pour la délivrance,
le lot doit d'abord être reçu avec sa quantité et sa date de péremption.
**Résultat attendu :** délivrance enregistrée et quantité disponible du lot
réduite ; l'administration au patient doit faire l'objet d'un suivi distinct.

Dans l'emplacement **Pharmacie centrale**, ouvrez **Inventaire / Stock >
Livraisons d'achats**, puis **Créer une livraison**. Le formulaire demande
un nom et un fournisseur ou distributeur. Dans la démonstration, un
fournisseur fictif et une catégorie tarifaire fictive ont été créés, puis
une livraison a d'abord été enregistrée au statut **Brouillon**.

![Début de création d'une livraison](pharmacie-reception-fr.png)

Ajoutez un article à la livraison : sélectionnez le produit et sa catégorie
tarifaire, renseignez le numéro de lot, la péremption, le conditionnement, la
quantité et le prix, puis enregistrez les modifications. Pour l'essai, le lot
fictif `DEMO-CARE-001` contenait 100 unités et expirait le 31/12/2029.

![Lot fictif ajouté à la livraison](pharmacie-lot-fr.png)

Sélectionnez **Marquer comme approuvé**, puis **Réceptionner et mettre à
jour le stock**. Vérifiez le statut **Terminé** et l'état **Normal**, puis
confirmez. Terminez ensuite la commande avec **Marquer comme terminé**.
L'inventaire affichait 100 unités pour ce lot après réception.

![Choix de réception du lot](pharmacie-validation-reception-fr.png)

Dans **Pharmacie > File d'attente des prescriptions**, ouvrez l'ordonnance
depuis l'onglet **Active**. L'action affichée **View Rx** ouvre son aperçu ;
avant la délivrance, son statut était **Incomplet**.

![File d'attente des prescriptions](pharmacie-file-fr.png)

<a id="facturation-reglement"></a>

### Facturation et règlement

**Responsables :** personnel de facturation et pharmacien selon les droits
locaux. **Prérequis :** compte patient, éléments facturables, tarifs et
devise vérifiés. Une facture et un paiement sont des événements distincts ;
ne considérez pas un acte payé uniquement parce qu'une facture existe.

**Devise cible : USD (dollar américain).** La démonstration utilisée pour les
captures ne répond pas encore à cette exigence : elle affiche ₹ et des
symboles INR sont codés en dur dans des composants de l'application et des
rapports. Un changement de symbole seul ne configure pas la devise, ne convertit
pas les montants et ne rend pas les données existantes valides en USD. Ne pas
utiliser cette installation pour une facturation réelle en USD en l'état.

Suivez l'étape « Préparer la devise de facturation » en section 2 pour
l'inventaire, le traitement des anciennes données et les essais avant mise en
service. La configuration et les essais de bout en bout en USD restent à
réaliser.

L'action **Bill Now** dans la file des prescriptions ouvre la facturation.
Dans cet essai fictif, aucun
produit n'était lié automatiquement au médicament prescrit : le produit de
démonstration a été sélectionné comme substitution et le lot en stock a été
proposé. La sélection a été facturée pour une unité, puis un règlement fictif
en espèces a été enregistré avant de choisir **Terminer la délivrance**.
L'ordonnance apparaît ensuite dans l'onglet **Terminée**. Une substitution
réelle nécessite les vérifications et autorisations cliniques applicables ;
le choix fictif ici ne démontre pas une équivalence clinique.

Pour contrôler le résultat, ouvrez **Facturation > Comptes**, recherchez le
patient, puis choisissez **Accéder au compte**. Vérifiez les onglets
**Factures**, **Frais / Prestations facturables** et **Paiements /
Règlements**, ainsi que les montants facturés, payés et restant dus. Le compte
propose **Créer une facture** et **Acompte / Reçu** selon les droits ; ne
clôturez pas le compte avant les contrôles et autorisations locaux.
L'essai de démonstration a produit une facture et un paiement fictifs ;
le compte affichait un montant dû nul. La devise affichée était la roupie
indienne et doit être vérifiée pour tout autre établissement.

![Totaux fictifs du compte de facturation](facturation-compte-fr.png)

![Statut de la délivrance fictive](pharmacie-terminee-fr.png)

<a id="delivrance-limites"></a>

### Autres accès de délivrance et limites

Le menu **Pharmacie > Délivrer** ouvre séparément les ordres de délivrance.
La présence d'une ordonnance dans la file ne prouve pas sa délivrance.

Dans la prise en charge, l'action **Délivrer** ouvre un sélecteur
d'emplacement. La liste initiale était vide, mais la recherche par
« Pharmacie » a permis de sélectionner la pharmacie centrale :

![Recherche de la pharmacie centrale](pharmacie-selection-fr.png)

Le panneau ouvert propose ensuite d'ajouter un article pour une délivrance
immédiate. Lors du premier essai, avant réception du lot, aucun article
n'était disponible dans la sélection. Ce panneau ne démontre pas à lui seul
la délivrance d'une ordonnance.

![Panneau de délivrance immédiate](pharmacie-ajout-fr.png)

**Résultat observé :** le stock du lot est passé de 100 à 99 unités après la
facturation, avant même la validation finale de la délivrance, puis affichait
toujours 99 unités après celle-ci. La délivrance et l'administration d'un
médicament sont deux événements distincts : l'administration au patient
(`Medication Administration`) n'a pas été vérifiée. Ces opérations ont été
effectuées avec l'administrateur ; la délivrance avec le compte pharmacien
reste à tester. Le règlement et toutes les données sont fictifs.

Le premier ajout de lot et l'ouverture de la facturation ont échoué en HTTP :
`crypto.randomUUID()` n'y était pas disponible. La suite a été testée dans
un navigateur isolé configuré pour traiter cette origine de développement
comme sécurisée. Ce réglage ne sécurise pas la connexion HTTP ; utiliser HTTPS
pour un déploiement réel et retester sans adaptation du navigateur.

<a id="generer-pdf"></a>

## 6. Générer le PDF

Le Markdown est la source du PDF. Installer Python 3, le module Python
`Markdown` et Google Chrome ou Chromium, puis exécuter :

```sh
scripts/generer-guide.sh
```

Pour utiliser un autre exécutable de navigateur, définir `CHROME_BIN`.
Relire le PDF généré et vérifier que chaque capture citée s'y affiche après
toute modification du guide.
