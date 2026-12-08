# 04: Charges fixes mensuelles

**What to build:** Dans l'onglet Budget & Réglages, l'étudiant peut ajouter, modifier, activer/désactiver et supprimer ses **Charges fixes** mensuelles en `MGA` (loyer, forfait téléphonique, transport mensuel). Les **Charges fixes** actives sont déduites d'emblée du **Budget** disponible dans le calcul du **Reste à vivre** affiché sur l'Accueil.

**Blocked by:** 02: Budget mensuel et Calcul du Reste à vivre

**Status:** ready-for-agent

- [ ] L'étudiant peut créer une **Charge fixe** avec un libellé et un montant entier en `MGA`.
- [ ] L'étudiant peut modifier, supprimer ou activer/désactiver une **Charge fixe** existante.
- [ ] Les **Charges fixes** sont persistées dans Supabase avec isolation par utilisateur (RLS).
- [ ] Seules les **Charges fixes** actives sont déduites du **Budget** disponible pour le calcul du **Reste à vivre** sur l'Accueil (y compris si la somme des charges fixes dépasse le budget).
- [ ] Les opérations sur les **Charges fixes** et leur impact immédiat sur le **Reste à vivre** sont couverts par des tests unitaires et widget.
