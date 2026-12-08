# 01: Socle applicatif et Authentification (Email + Google)

**What to build:** L'étudiant peut créer un compte avec email et mot de passe, se connecter (par email ou via Google Sign-In), conserver sa session entre deux ouvertures de l'application, se déconnecter depuis les réglages, et naviguer entre les 3 onglets principaux (Accueil, Historique, Budget & Réglages). Ce ticket pose également le socle Riverpod, la connexion Supabase et les coutures de test (repositories en mémoire et horloge contrôlable).

**Blocked by:** None (can start immediately)

**Status:** ready-for-agent

- [ ] L'étudiant peut s'inscrire avec email et mot de passe et accéder directement à l'application.
- [ ] L'étudiant peut se connecter par email/mot de passe ou via Google Sign-In.
- [ ] La session authentifiée est restaurée automatiquement au redémarrage de l'application.
- [ ] L'étudiant peut se déconnecter depuis l'onglet Budget & Réglages et est renvoyé vers l'écran de connexion.
- [ ] La navigation entre les 3 onglets (Accueil, Historique, Budget & Réglages) fonctionne après connexion.
- [ ] Les parcours d'authentification et de navigation sont couverts par des tests automatisés via la couture de test en mémoire.
