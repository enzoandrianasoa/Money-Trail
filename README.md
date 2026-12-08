# Money Trail

**Money Trail** est une application mobile personnelle conçue pour aider les étudiants à suivre leurs dépenses quotidiennes en **Ariary (`MGA`)** et à visualiser leur **Reste à vivre** jusqu'à la fin du mois.

L'application répond à deux causes principales d'abandon du suivi budgétaire chez les étudiants :
- **La friction à la saisie** : enregistrer une dépense en moins de 5 secondes (montant entier en `MGA` + catégorie en un tap).
- **Le manque de repère concret** : traduire le budget restant en un montant disponible pour *aujourd'hui*, plutôt que d'afficher uniquement des graphiques passés.

> Documentation associée : [Glossaire métier](GLOSSARY.md) · [Spécification MVP](.scratch/mvp-suivi-depenses/spec.md) · [ADR 0001 — Online-only Supabase](docs/adr/0001-online-only-supabase-mvp.md) · [ADR 0002 — Montants entiers en MGA](docs/adr/0002-integer-mga-currency.md)

---

## Fonctionnement global

1. **Authentification** : l'étudiant crée un compte ou se connecte (Email/mot de passe ou Google Sign-In via Supabase Auth). La session est conservée entre les ouvertures.
2. **Configuration du cycle mensuel** : chaque cycle correspond au mois calendaire. L'étudiant saisit son **Budget** mensuel en `MGA` et ses **Charges fixes** (loyer, forfait, transport mensuel).
3. **Calcul du Reste à vivre (approche B)** :
   - **Reste du mois** : `Budget - Charges fixes actives - Dépenses du cycle`.
   - **Quota du jour** : recalculé chaque matin selon ce qu'il restait la veille divisé par le nombre de jours restants dans le mois (aujourd'hui inclus).
   - **Disponible aujourd'hui** : `Quota du jour - Dépenses d'aujourd'hui` (affiché en négatif avec alerte visuelle en cas de dépassement, sans jamais bloquer la saisie).
4. **Navigation à 3 onglets** :
   - **Accueil** : vue sur le Reste à vivre (jour / semaine / mois) et bouton `+` de saisie rapide.
   - **Historique** : liste des dépenses du cycle groupées par jour, avec filtres, édition et suppression.
   - **Budget & Réglages** : gestion du budget, des charges fixes, des catégories personnalisées, du rappel quotidien local et de la déconnexion.

---

## Architecture globale

L'application repose sur **Flutter + Dart**, **Riverpod** pour la gestion d'état et l'injection de dépendances, et **Supabase** (Auth + PostgreSQL avec Row Level Security par utilisateur) en mode online-only pour le MVP.

```mermaid
flowchart LR
    UI["Écrans Flutter\n(Auth, Accueil, Historique, Budget & Réglages)"]
    Logic["Riverpod & Logique métier\n(Session, Calcul du Reste à vivre, Validation MGA)"]
    Repo["Repositories (Couture de test)\n(Interfaces abstraites)"]
    Supa["Supabase\n(Auth + PostgreSQL + RLS)"]
    Local["Appareil\n(Horloge & Notifications locales)"]

    UI <--> Logic
    Logic <--> Repo
    Repo <--> Supa
    Logic <--> Local
```

### Structure du projet

- `lib/main.dart` : point d'entrée, initialisation de Supabase et `ProviderScope`.
- `lib/app.dart` : widget racine `MoneyTrailApp` et routage selon l'état de session.
- `lib/core/` : configuration Supabase (`supabase_config.dart`) et horloge abstraite (`app_clock.dart`).
- `lib/features/auth/` : authentification (`AuthUser`, `AuthRepository`, `SupabaseAuthRepository`, `AuthScreen`).
- `lib/features/shell/` : coque de navigation à 3 onglets (`AppShell`).
- `lib/features/budget/` & `lib/features/expenses/` *(en cours d'implémentation selon les tickets `.scratch/mvp-suivi-depenses/issues/`)* : gestion du budget, des charges fixes, du calcul du Reste à vivre et des dépenses.
- `test/` : tests automatisés utilisant des implémentations en mémoire à la couture de test (ex. `InMemoryAuthRepository`), exécutables sans réseau.

---

## Lancer le projet en local

### 1. Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installé
- Un projet [Supabase](https://supabase.com) avec **Project URL** et **Publishable / anon key** (*Project Settings → API*)

### 2. Configuration Supabase recommandée en développement

- Dans **Authentication → Providers → Email** : désactiver **Confirm email** (et cliquer sur **Save**) pour éviter les blocages de confirmation par email ou limite d'envoi SMTP en développement.
- Dans **Authentication → URL Configuration** (pour Flutter Web) : définir **Site URL** sur `http://localhost:3000` et ajouter `http://localhost:3000/**` dans **Redirect URLs**.

### 3. Installer les dépendances

```powershell
flutter pub get
```

### 4. Démarrer l'application

Sur **Web (Chrome avec port fixe 3000)** :

```powershell
flutter run -d chrome --web-port=3000 --dart-define=SUPABASE_URL="https://TON_PROJET.supabase.co" --dart-define=SUPABASE_ANON_KEY="TA_CLE_ANON"
```

Sur **Android / iOS / Desktop** :

```powershell
flutter run --dart-define=SUPABASE_URL="https://TON_PROJET.supabase.co" --dart-define=SUPABASE_ANON_KEY="TA_CLE_ANON"
```

### 5. Vérifier l'analyse statique et les tests

```powershell
flutter analyze
flutter test
```
