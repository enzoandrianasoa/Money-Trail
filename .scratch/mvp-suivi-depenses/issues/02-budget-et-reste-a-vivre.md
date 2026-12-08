# 02: Budget mensuel et Calcul du Reste à vivre

**What to build:** Un nouvel étudiant sans **Budget** configuré pour le **Cycle budgétaire** en cours est guidé pour saisir son **Budget** mensuel en entiers `MGA` (et peut le modifier ensuite depuis Budget & Réglages). L'écran d'Accueil affiche son **Reste à vivre** du jour (calculé selon l'approche B : quota du matin recalculé à partir des dépenses antérieures à aujourd'hui), sa jauge de progression journalière, ainsi que son **Reste à vivre** de la semaine et du mois.

**Blocked by:** 01: Socle applicatif et Authentification (Email + Google)

**Status:** ready-for-agent

- [ ] Un nouvel utilisateur sans **Budget** pour le **Cycle budgétaire** en cours est invité à définir son **Budget** mensuel en `MGA`.
- [ ] Tous les montants saisis et affichés sont des entiers en Ariary (`MGA`), sans décimales.
- [ ] Le **Budget** est persisté dans Supabase avec isolation par utilisateur (RLS).
- [ ] L'Accueil affiche le **Reste à vivre** du jour (approche B), la jauge de progression du jour, le reste de la semaine et le reste du mois.
- [ ] Des tests unitaires purs vérifient la formule du **Reste à vivre** sur les cas limites (1er jour du mois, dernier jour, mois de 28/29/30/31 jours, dépenses antérieures vs du jour, dépassement négatif).
- [ ] Des tests widget de bout en bout vérifient la configuration du **Budget** et l'affichage sur l'Accueil, y compris lors d'un changement de jour simulé via l'horloge.
