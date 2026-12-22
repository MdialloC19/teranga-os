# Identité visuelle Téranga — proposition initiale

Version de cadrage du 22 décembre 2026. Cette proposition n'est pas encore un thème KDE installé ou une charte graphique finalisée. La palette, les composants et les références culturelles doivent être confrontés à des maquettes et à des usages réels.

## Direction

Créer un bureau accueillant, lisible et reconnaissable. Partir de l'ancrage sénégalais du projet, puis permettre des déclinaisons conçues avec les communautés et organisations concernées. L'Afrique comprend des cultures et des langues diverses ; un seul jeu de motifs ne peut pas toutes les représenter.

Conserver des commandes de bureau familières : menu d'applications, recherche, barre des tâches, notifications et réglages. Donner une identité propre à l'accueil, aux fonds d'écran, à la palette et aux contenus. Les motifs et photographies restent discrets autour des zones de travail ; les licences et crédits sont conservés.

## Palette de départ

| Rôle | Couleur proposée | Usage |
| --- | --- | --- |
| Vert profond | `#174B36` | Action principale et identité |
| Ocre | `#C58B2B` | Accent ponctuel, avec texte sombre |
| Terre cuite | `#A94733` | Accent secondaire ; erreurs différenciées par icône et texte |
| Ivoire | `#F7F2E8` | Surface claire et texte sur fond sombre |
| Encre | `#202822` | Texte principal sur surface claire |
| Nuit végétale | `#17241E` | Surface sombre |
| Vert clair | `#83CCA3` | Liens et accent sur surface sombre |

Pour les variantes claire et sombre, tester chaque couple texte/fond. Les premiers calculs de contraste sur couleurs unies donnent 13,56:1 pour encre sur ivoire, 8,98:1 pour ivoire sur vert profond, 5,12:1 pour encre sur ocre et 8,51:1 pour vert clair sur nuit végétale. Ces calculs ne valident pas encore les états réels du thème.

Utiliser comme repère un contraste d'au moins 4,5:1 pour le texte courant, issu des [critères WCAG](https://www.w3.org/TR/WCAG22/#contrast-minimum). Le repère ne constitue pas une déclaration de conformité du bureau. Les liens, erreurs, sélections et états du microphone doivent être compréhensibles autrement que par la couleur.

## Typographie, icônes et mouvement

- Évaluer Noto Sans pour les textes et Noto Mono pour le code, avec les glyphes nécessaires aux langues retenues. Ces polices sont déjà présentes dans la sélection de paquets ; leur rendu doit être vérifié.
- Conserver une famille d'icônes cohérente au premier prototype ; ajouter les icônes propres à Téranga avec les mêmes règles de taille et de contraste.
- Prévoir plusieurs tailles de texte, un focus clavier visible et une disposition utilisable à 200 % d'échelle.
- Limiter les animations à des transitions courtes et désactivables. L'assistant utilise des états lisibles : prêt, enregistrement, traitement, réponse et erreur.
- Garder les tâches vocales disponibles au clavier et les réponses visibles sous forme de texte.

## Personnalisation des organisations

Le thème Téranga fournit les valeurs par défaut ; le profil d'organisation peut proposer nom, logo, fond d'écran, couleur d'accent et favoris. Les contrastes sont à recontrôler avec la nouvelle couleur. Les préférences personnelles déjà choisies ne sont pas écrasées lors d'une mise à jour.

Préparer deux exemples fictifs, école et administration, sans identité réelle ni données personnelles. Le bouton d'accès à l'assistant reste identifiable dans chaque variante. La recherche d'une identité visuelle n'oblige pas à changer le bureau ou les moteurs de l'assistant.

## Livrables avant intégration

1. Une planche de références et de crédits avec les contributeurs culturels et graphiques.
2. Des maquettes du bureau, du menu, de l'accueil, des réglages de profil et du panneau de l'assistant, en clair et sombre.
3. La palette et les règles de typographie, d'icônes, de composition et d'animation.
4. Un thème KDE versionné et deux profils d'exemple, adaptés à la version de Plasma retenue.
5. Des essais clavier, lisibilité, agrandissement, plusieurs écrans et préservation des préférences après mise à jour.

Les hooks actuels règlent principalement Breeze, Papirus, les panneaux et quelques applications. Ils constituent un point de départ à examiner dans la nouvelle VM. Une charte cohérente exige encore les maquettes, les assets et les essais ci-dessus.

Voir le [ticket de charte KDE](../.github/issue-drafts/05-charte-kde-teranga.md), le [cadrage des profils](../.github/issue-drafts/03-profils-organisation.md) et le [plan de travail](PLAN_DE_TRAVAIL.md).
