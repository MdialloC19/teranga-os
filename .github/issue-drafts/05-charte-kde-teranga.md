# [Design] Définir la charte Téranga et son thème KDE

## Problem

Les réglages actuels reprennent surtout une disposition de bureau familière, Breeze, Papirus et un fond d'écran. Le mainteneur souhaite une identité culturelle cohérente, adaptable aux organisations, avec une charte graphique documentée.

## Proposed Solution

Faire évoluer la proposition `docs/CHARTE_GRAPHIQUE.md` : palette claire/sombre, typographie, icônes, motifs et photographies crédités, règles de disposition et états de l'assistant. Partir de l'ancrage sénégalais avec des contributeurs concernés et permettre des déclinaisons régionales.

## Alternatives Considered

Conserver Breeze avec un fond d'écran constitue une base rapide pour valider l'OS. Une identité dédiée demande des assets, des maquettes et des tests de lisibilité supplémentaires. Progresser par composants pour préserver le fonctionnement du bureau.

## Critères d'acceptation

- [ ] Préparer les références culturelles, les contributeurs et les licences des assets.
- [ ] Valider une charte avec palette, typographie, icônes, composition et mouvement.
- [ ] Maquetter bureau, menu, accueil, profil d'organisation et assistant en clair/sombre.
- [ ] Vérifier contraste, focus clavier, agrandissement et usage sans couleur seule.
- [ ] Adapter le thème à la version de Plasma livrée ; identifier les changements nécessaires pour une migration ultérieure.
- [ ] Produire deux profils fictifs distincts et préserver les préférences utilisateur après mise à jour.
- [ ] Tester en VM puis sur les écrans du pilote.

## Test Case

Desktop, session personnelle et live, clair/sombre, 100 % et 200 % d'échelle, clavier seul, plusieurs résolutions. Les actions de l'assistant restent disponibles au texte quand la voix est désactivée.

## Additional Context

Complète les tickets #7 et #8 et le brouillon de profils d'organisation. Le cadrage et les maquettes peuvent avancer pendant l'attente de la connexion rapide ; le thème n'est pas encore implémenté.
