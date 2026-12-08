# Spécification : MVP Suivi de Dépenses Étudiant (`GestionDepense`)

Status: ready-for-agent

## Problem Statement

Les étudiants n'arrivent pas à suivre leurs dépenses quotidiennes de manière régulière. Les applications financières classiques sont soit trop complexes (logique de comptabilité, multi-comptes, saisie lente), soit muettes sur l'essentiel : elles affichent ce qui a déjà été dépensé sans indiquer clairement à l'étudiant combien il peut encore dépenser aujourd'hui sans finir le mois à sec. Par oubli et par friction à la saisie, ils abandonnent le suivi après quelques jours.

## Solution

Proposer une application mobile personnelle, simple et centrée sur deux leviers :
1. **Une saisie ultra-rapide (< 5 secondes)** d'une **Dépense** en Ariary (`MGA`) via un montant entier et une **Catégorie** accessible en un tap.
2. **Un calcul dynamique du Reste à vivre** (approche B : quota du jour recalculé chaque matin à partir du **Budget** diminué des **Charges fixes** et des **Dépenses** passées, puis décrémenté en direct au fil de la journée), complété par un rappel local quotidien configurable pour ancrer l'habitude.

## User Stories

1. En tant qu'étudiant, je veux créer un compte avec mon email et un mot de passe, afin de sauvegarder mes données de manière sécurisée.
2. En tant qu'étudiant, je veux me connecter via Google Sign-In, afin d'accéder rapidement à l'application sans retenir un nouveau mot de passe.
3. En tant qu'étudiant connecté, je veux rester connecté d'une session à l'autre, afin de ne pas avoir à ressaisir mes identifiants à chaque ouverture.
4. En tant qu'étudiant, je veux pouvoir me déconnecter depuis les réglages, afin de sécuriser mon compte si je change ou prête mon téléphone.
5. En tant que nouvel utilisateur sans **Budget** configuré pour le **Cycle budgétaire** en cours, je veux être guidé pour saisir mon **Budget** mensuel en `MGA`, afin de démarrer immédiatement le suivi.
6. En tant qu'étudiant, je veux saisir tous mes montants en nombres entiers en Ariary (`MGA`) sans décimales, afin que la saisie corresponde à la monnaie réelle utilisée au quotidien.
7. En tant qu'étudiant, je veux enregistrer mes **Charges fixes** mensuelles (loyer, forfait téléphonique, transport mensuel), afin qu'elles soient déduites d'emblée et ne faussent pas mon **Reste à vivre** quotidien.
8. En tant qu'étudiant, je veux pouvoir modifier ou supprimer une **Charge fixe**, afin d'ajuster mon budget disponible si mes frais fixes évoluent.
9. En tant qu'étudiant, je veux pouvoir activer ou désactiver temporairement une **Charge fixe**, afin de ne pas la compter un mois donné sans la supprimer.
10. En tant qu'étudiant, je veux voir sur l'écran d'accueil mon **Reste à vivre** du jour calculé selon mon quota du matin moins mes **Dépenses** d'aujourd'hui, afin de savoir exactement ce qu'il me reste à dépenser aujourd'hui.
11. En tant qu'étudiant, je veux voir sur l'écran d'accueil la jauge de progression de ma journée (dépensé aujourd'hui sur le quota du jour), afin de visualiser d'un coup d'œil ma marge restante.
12. En tant qu'étudiant, je veux que le **Reste à vivre** journalier se recalcule automatiquement chaque matin en répartissant le reste de la veille sur les jours restants du **Cycle budgétaire**, afin que mes économies ou écarts d'un jour s'ajustent naturellement sur la fin du mois.
13. En tant qu'étudiant, je veux voir sur l'écran d'accueil mon **Reste à vivre** de la semaine en cours et du mois en cours, afin d'avoir une vision à moyen terme en plus du quotidien.
14. En tant qu'étudiant qui dépasse son quota du jour ou son **Budget** mensuel, je veux voir le **Reste à vivre** s'afficher en négatif avec une alerte visuelle claire, afin de prendre conscience du dépassement sans jamais être bloqué pour enregistrer de nouvelles **Dépenses**.
15. En tant qu'étudiant, je veux disposer d'un bouton d'ajout rapide `+` toujours accessible depuis l'écran d'accueil, afin d'ouvrir la saisie d'une **Dépense** en un seul tap.
16. En tant qu'étudiant, je veux saisir une **Dépense** en tapant uniquement un montant entier en `MGA` et en choisissant une **Catégorie** en un tap, afin de boucler l'enregistrement en moins de 5 secondes.
17. En tant qu'étudiant, je veux pouvoir ajouter optionnellement une note courte et choisir une date (aujourd'hui par défaut) lors de la saisie d'une **Dépense**, afin de préciser ou rattraper un achat d'hier.
18. En tant qu'étudiant, je veux disposer dès le départ de **Catégories** prédéfinies adaptées à la vie étudiante (Alimentation, Transport, Sorties, Études, Santé, Autre), afin de commencer sans configuration.
19. En tant qu'étudiant, je veux pouvoir créer, renommer et supprimer mes propres **Catégories** personnalisées, afin d'adapter le suivi à mes habitudes réelles.
20. En tant qu'étudiant, je veux consulter l'historique de toutes mes **Dépenses** du **Cycle budgétaire** en cours groupées par jour, afin de retrouver facilement où est passé mon argent.
21. En tant qu'étudiant, je veux filtrer l'historique par **Catégorie** et/ou par date, afin d'analyser un poste de dépense précis (ex. Transport ou Alimentation).
22. En tant qu'étudiant, je veux pouvoir modifier le montant, la **Catégorie**, la date ou la note d'une **Dépense** existante, afin de corriger une erreur de saisie.
23. En tant qu'étudiant, je veux pouvoir supprimer une **Dépense** depuis l'historique, afin de retirer un doublon et mettre à jour immédiatement mon **Reste à vivre**.
24. En tant qu'étudiant, je veux activer ou désactiver un rappel local quotidien et choisir son heure (par défaut 20h00), afin de penser à noter mes **Dépenses** avant la fin de la journée.
25. En tant qu'étudiant utilisant l'application sans connexion Internet temporaire, je veux recevoir un message d'erreur clair et non destructif lors d'une action réseau, afin de comprendre pourquoi l'opération n'a pas pu être enregistrée.

## Implementation Decisions

- **Architecture applicative et gestion d'état** : L'application est structurée par fonctionnalités métier (authentification, budget et calcul du reste à vivre, dépenses et catégories) avec Riverpod pour la gestion d'état et l'injection de dépendances.
- **Backend et persistance (ADR 0001)** : L'application fonctionne en mode online-only directement avec Supabase (Auth + PostgreSQL). Aucune base locale SQLite ni moteur de synchronisation hors-ligne n'est implémenté dans le MVP.
- **Sécurité des données** : Toutes les tables PostgreSQL (`budgets`, `fixed_charges`, `categories`, `expenses`, `user_settings`) sont isolées par utilisateur via Row Level Security (`user_id = auth.uid()`).
- **Modèle monétaire (ADR 0002)** : Tous les montants (**Budget**, **Charge fixe**, **Dépense**, **Reste à vivre**) sont représentés par des entiers (`int` côté Dart, `bigint` côté PostgreSQL) en Ariary (`MGA`), sans décimales ni conversion de devise.
- **Formule du Reste à vivre (Approche B)** :
  - Le **Cycle budgétaire** correspond au mois calendaire (du 1er au dernier jour du mois).
  - Le budget disponible pour le quotidien est `Budget - somme(Charges fixes actives)`.
  - Le quota du jour est calculé à partir des dépenses antérieures à aujourd'hui : `floor((Budget disponible - somme(Dépenses du cycle avant aujourd'hui)) / Jours restants aujourd'hui inclus)`.
  - Le **Reste à vivre** affiché pour aujourd'hui vaut `Quota du jour - somme(Dépenses d'aujourd'hui)`.
  - Le **Reste à vivre** du mois vaut `Budget disponible - somme(Dépenses du cycle)`.
  - Si le reste avant aujourd'hui est déjà négatif, le quota du jour peut être négatif ou nul selon la formule ci-dessus, et tout dépassement s'affiche en négatif sans bloquer la saisie.
- **Navigation MVP** : Après authentification, l'interface repose sur 3 onglets principaux (Accueil, Historique, Budget & Réglages) et une feuille modale de saisie rapide déclenchée par le bouton `+`.
- **Rappels quotidiens** : Planifiés localement sur l'appareil via un service de notifications locales encapsulé derrière une interface dédiée, synchronisé avec les préférences de l'utilisateur.

## Testing Decisions

- **Principe de test** : Les tests vérifient uniquement le comportement observable externe (résultats des calculs, états affichés à l'écran, données persistées via les contrats de repository), jamais les détails internes d'implémentation ou les widgets privés.
- **Couture de test unique à la frontière externe** : L'application est testée de bout en bout via `flutter_test` en montant l'arbre complet sous `ProviderScope` avec substitution uniquement des interfaces externes : repositories Supabase (implémentations en mémoire), service de notifications locales (espion en mémoire) et horloge système (horloge contrôlable pour simuler les changements de jour dans le **Cycle budgétaire**).
- **Tests unitaires purs** : Le module de calcul du **Reste à vivre** (approche B) est testé unitairement sur les cas limites : 1er jour du mois, dernier jour du mois, mois de 28/29/30/31 jours, dépenses d'aujourd'hui vs jours précédents, charges fixes supérieures au budget, et dépassement négatif.
- **Antécédents dans le dépôt** : Seul le test de fumée Flutter par défaut existe actuellement ; les nouveaux tests suivront les conventions standard `flutter_test` (`WidgetTester` et tests unitaires Dart).

## Out of Scope

- Mode hors-ligne complet (cache local SQLite, file d'attente de synchronisation, résolution de conflits).
- Synchronisation bancaire automatique (Open Banking) ou scan OCR de reçus.
- Dépenses partagées entre plusieurs utilisateurs (colocation, groupes type Tricount).
- Gestion multi-comptes bancaires, virements entre comptes, épargne ou investissements.
- Support multi-devises ou montants décimaux.
- Cycles budgétaires personnalisés (jour de début différent du 1er du mois).

## Further Notes

- Vocabulaire canonique défini dans le glossaire du dépôt (`Dépense`, `Charge fixe`, `Budget`, `Cycle budgétaire`, `Reste à vivre`, `Catégorie`).
- Décisions architecturales associées : mode online-only Supabase (ADR 0001) et montants entiers en MGA (ADR 0002).
