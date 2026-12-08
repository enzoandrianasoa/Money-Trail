# 07: Rappel quotidien local et gestion des erreurs réseau

**What to build:** Dans Budget & Réglages, l'étudiant peut activer ou désactiver un rappel local quotidien et choisir l'heure de notification (20h00 par défaut) pour penser à noter ses **Dépenses**. Par ailleurs, toute opération Supabase effectuée sans connexion Internet affiche un message d'erreur clair et non destructif.

**Blocked by:** 02: Budget mensuel et Calcul du Reste à vivre

**Status:** ready-for-agent

- [ ] L'étudiant peut activer/désactiver le rappel local quotidien et modifier son heure (20h00 par défaut) dans Budget & Réglages.
- [ ] La modification des préférences de rappel programme ou annule la notification locale via la couture de service de notification et persiste les réglages utilisateur.
- [ ] Une perte de connexion lors d'une lecture ou écriture Supabase affiche un message d'erreur clair et non destructif permettant de réessayer sans perdre la saisie en cours.
- [ ] La programmation du rappel et la gestion des erreurs réseau simulées sont couvertes par des tests widget via la couture de test.
