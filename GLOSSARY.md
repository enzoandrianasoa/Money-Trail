# GestionDepense

Application mobile personnelle permettant aux étudiants de suivre leurs dépenses quotidiennes en Ariary (MGA) et de visualiser leur reste à vivre.

## Language

**Dépense**:
Sortie d'argent ponctuelle du quotidien enregistrée manuellement par l'étudiant, associée à un montant entier en MGA, une date et une catégorie.
_Avoid_: Transaction, achat, opération

**Charge fixe**:
Dépense mensuelle récurrente et prévisible (loyer, forfait téléphonique, transport mensuel) déduite d'emblée du budget du cycle.
_Avoid_: Abonnement, frais récurrent, prélèvement

**Budget**:
Plafond total de dépenses défini par l'étudiant pour un cycle budgétaire en MGA.
_Avoid_: Solde, compte, portefeuille

**Cycle budgétaire**:
Période d'analyse budgétaire correspondant au mois calendaire, du 1er au dernier jour du mois.
_Avoid_: Période, mois fiscal, exercice

**Reste à vivre**:
Montant disponible qu'il reste à dépenser sur le cycle en cours après déduction des charges fixes et des dépenses déjà enregistrées, calculé dynamiquement sur les jours restants pour l'affichage journalier.
_Avoid_: Solde disponible, marge

**Catégorie**:
Étiquette thématique attribuée à une dépense (prédéfinie ou créée par l'étudiant) pour structurer le suivi.
_Avoid_: Tag, type, rubrique
