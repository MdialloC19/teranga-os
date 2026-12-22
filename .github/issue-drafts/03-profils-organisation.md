# [Cadrage] Définir les profils de personnalisation des organisations

## Problem

Une organisation doit pouvoir adapter son bureau sans entretenir une copie divergente de toute la distribution. Les personnalisations actuelles sont réparties entre hooks et fichiers d'apparence.

## Proposed Solution

Définir un profil déclaratif versionné contenant le nom affiché, le logo, le fond d'écran, les favoris et une liste d'applications provenant des dépôts approuvés. Préparer deux exemples fictifs : une école et une administration.

Le profil ne contient aucun mot de passe, clé privée ou jeton. L'installation continue de créer des comptes personnels. Les paramètres d'apparence par défaut doivent respecter les modifications déjà faites par l'utilisateur.

## Alternatives

- Maintenir une branche complète par organisation : simple au départ, mais corrections à reporter sur chaque branche.
- Déployer les réglages après installation par un outil de gestion de parc : à comparer avec les besoins du pilote.

## Beneficiaries

Écoles, associations et administrations souhaitant un bureau familier et une identité visuelle propre. Cette orientation est demandée par le mainteneur ; son périmètre devra être reflété dans la documentation de contribution.

## Effort

Premier lot : spécification du format et exemples, puis prototype limité à l'apparence. L'estimation de l'intégration et de la maintenance suit ce cadrage.

## Critères d'acceptation du cadrage

- [ ] Écrire le schéma et la liste des champs autorisés.
- [ ] Définir la priorité entre valeurs système, profil d'organisation et préférences utilisateur.
- [ ] Définir le contrôle des chemins d'assets et des noms de paquets.
- [ ] Préparer deux profils d'exemple sans données réelles d'organisation.
- [ ] Définir les tests : profil invalide refusé, fichiers absents signalés, valeurs utilisateur préservées.
- [ ] Relier les éléments visuels existants aux tickets #7 et #8.
- [ ] Après validation de l'ISO, tester deux profils et une mise à jour dans des VM distinctes.

L'intégration à un annuaire et la gestion de parc feront l'objet d'un lot ultérieur, après un premier pilote.
