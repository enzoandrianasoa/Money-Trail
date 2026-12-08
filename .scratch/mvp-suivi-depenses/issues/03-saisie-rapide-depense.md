# 03: Saisie rapide d'une Dépense et Catégories prédéfinies

**What to build:** Depuis un bouton `+` toujours accessible sur l'Accueil, l'étudiant peut enregistrer une **Dépense** en moins de 5 secondes en saisissant un montant entier en `MGA` et en choisissant une **Catégorie** prédéfinie en un tap (Alimentation, Transport, Sorties, Études, Santé, Autre), avec date (aujourd'hui par défaut) et note optionnelles. L'enregistrement met immédiatement à jour le **Reste à vivre** (jour, semaine, mois), y compris en négatif avec alerte visuelle sans jamais bloquer la saisie.

**Blocked by:** 02: Budget mensuel et Calcul du Reste à vivre

**Status:** ready-for-agent

- [ ] Les **Catégories** prédéfinies (Alimentation, Transport, Sorties, Études, Santé, Autre) sont disponibles dès le départ pour tout utilisateur.
- [ ] Le bouton `+` sur l'Accueil ouvre une feuille de saisie rapide permettant d'enregistrer une **Dépense** avec montant entier en `MGA` et **Catégorie** en un tap.
- [ ] L'utilisateur peut optionnellement modifier la date (aujourd'hui par défaut) et ajouter une note courte.
- [ ] La **Dépense** est persistée dans Supabase avec isolation par utilisateur (RLS).
- [ ] Le **Reste à vivre** (jour, semaine, mois) et la jauge de l'Accueil se mettent à jour immédiatement après l'enregistrement.
- [ ] En cas de dépassement (`Reste à vivre < 0`), l'Accueil affiche le montant négatif avec une alerte visuelle claire sans bloquer l'ajout de nouvelles **Dépenses**.
- [ ] Le parcours complet de saisie rapide et de dépassement est couvert par des tests widget via la couture de test.
