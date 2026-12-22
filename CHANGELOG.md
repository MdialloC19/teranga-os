# Changelog — TérangaOS

Tous les changements notables de ce projet sont documentés dans ce fichier.

Le format est basé sur [Keep a Changelog](https://keepachangelog.com/fr/1.1.0/),
et ce projet adhère au [Versionnage sémantique](https://semver.org/lang/fr/).

## [Non publié]

### Corrigé — pipeline 0.1.1-alpha
- Construction locale et CI réunies dans un seul pipeline, avec Debian Installer intégré.
- Dépendances explicites de la session live et guide inclus dans l'ISO.
- Compte live public user/live ; compte installé demandé à l'utilisateur.
- Suppression des identifiants installés prédéfinis et des confirmations automatiques de partitionnement.
- Sélection des hooks, chemins de journaux et listes de paquets corrigés.
- Conservation du trousseau sécurisé et détection UFW active/inactive corrigée.
- Tests de régression de la configuration générée ; validation VM requise avant publication.
- Construction Docker avec image d'outils réutilisable et volume de cache persistant ; intégration réelle à valider.
- Plan de reprise et brouillons de tickets pour la validation VM, le cache et les profils d'organisation.
- Cadrage de l'assistant textuel/vocal facultatif et proposition de charte KDE Téranga, avec tickets à préparer ; fonctions non implémentées.


### Ajouté
- Structure initiale du projet
- Configuration live-build pour Debian 12 (Bookworm)
- Listes de paquets : Desktop (KDE Plasma), Léger (Xfce), Server
- Makefile pour automatiser le build
- Documentation : README, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY
- Licence GPLv3

### Prévu
- Thème KDE Windows 11-like
- Fonds d'écran sénégalais
- Intégration suite logicielle (Element, Nextcloud, Jitsi)
- Configuration de sécurité durcie
- Support des langues locales (Wolof, Pulaar, Serer)
