# Interface KDE Plasma TérangaOS

Ce document décrit le parcours de personnalisation de l’édition desktop, en gardant chaque étape testable dans VirtualBox.

## Parcours en neuf étapes

- [x] **1. Socle** : démarrage ISO, clavier français, réseau NAT et installation.
- [ ] **2. Identité visuelle** : logo, fond sénégalais et couleurs TérangaOS.
- [ ] **3. Thème KDE** : couleurs, décoration des fenêtres, icônes et typographie.
- [ ] **4. Panneau** : panneau inférieur compact, zone système et horloge.
- [x] **5. Menu Applications** : lanceur KDE, favoris et catégories de base configurés.
- [x] **6. Ergonomie Windows-friendly** : raccourcis, boutons de fenêtre et panneau centrés configurés.
- [x] **7. Profils organisationnels** : base documentée pour personnel, entrepreneur, entreprise et administration.
- [x] **8. Validation VM initiale** : ISO, SHA256 et démarrage Live validés ; l’installation complète reste à finaliser.
- [ ] **9. Livraison** : commit familial, pull request, revue et fusion dans `main`.

## Politique des branches

- `develop` est la branche de développement quotidienne.
- Les familles de fonctionnalités sont commitées et testées sur `develop`.
- `main` reçoit uniquement une version ISO validée par VM et prête à être publiée.
- Le passage `develop` → `main` se fait par pull request de release.

## Règles de contribution

- Regrouper les changements cohérents en familles de fonctionnalités plutôt qu’un commit par fichier.
- Tester chaque famille dans la VM avant le commit.
- Ne jamais embarquer de mot de passe par défaut.
- Conserver les assets sous `assets/branding/` et les hooks KDE sous `config/hooks/desktop/`.

## Première famille à implémenter

La famille actuelle est « socle + identité KDE » : clavier français, lanceur KDE, fond par défaut et compression ISO compatible VirtualBox. La prochaine famille ajoutera la charte graphique TérangaOS (palette, icônes et décoration des fenêtres).
