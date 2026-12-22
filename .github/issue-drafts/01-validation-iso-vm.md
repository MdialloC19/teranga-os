# [Bug] Valider la connexion live et l'installation de la nouvelle ISO

## Version

Ancienne image testée : `terangaos-0.1-desktop-amd64.iso`, datée du 28 avril 2026. Correctifs préparés : pipeline `0.1.1-alpha`, branche `fix/live-installer-security-20261221`.

## Environment

- Architecture : amd64 ; Mac Intel, VirtualBox 7.1.8.
- Édition : Desktop ; VM de 4 Go de RAM, 2 CPU et disque virtuel de 40 Go.
- Nouvelle VM préparée : `TerangaOS-Install-20261222`, disque vierge, réseau débranché pour le premier démarrage.

## Steps to Reproduce

1. Démarrer l'ancienne ISO dans VirtualBox.
2. Arriver à l'écran LightDM et essayer les identifiants documentés du live.
3. Vérifier le clavier puis tenter la connexion.

## Expected Behavior

Le live ouvre un bureau utilisable. La nouvelle image propose un installateur qui demande un compte personnel et permet ensuite de démarrer sur le disque virtuel.

## Actual Behavior

L'ancienne image arrive à LightDM mais refuse les deux connexions essayées. Les corrections sont préparées ; la nouvelle image n'est pas encore produite. Le dernier build s'est arrêté sur des erreurs DNS et des délais de connexion Debian.

## Logs or Attachments

- Ancienne ISO SHA256 : `810a0822c356753dbec60f5e32a2736f8b03edf6b985c5bd74c91110420da9f9`.
- Journal local du dernier build : `build/logs/desktop.rZ6En9.log`.
- Ajouter au compte rendu final la nouvelle somme SHA256, le commit source, le manifeste des paquets et les captures. Retirer toute donnée personnelle des journaux avant publication.

## Critères d'acceptation

- [ ] Construire une nouvelle ISO, conserver le journal et vérifier sa somme SHA256.
- [ ] Démarrer le live et ouvrir KDE ; vérifier `user` / `live` si une connexion est demandée.
- [ ] Vérifier langue, clavier et affichage en VM.
- [ ] Installer sur le disque virtuel vierge avec un compte personnel différent de `user`.
- [ ] Vérifier que les confirmations de partitionnement restent interactives.
- [ ] Redémarrer sans ISO et ouvrir la session personnelle.
- [ ] Vérifier l'absence du compte live et de connexion automatique dans le système installé.
- [ ] Contrôler UFW, AppArmor et les timers APT selon `docs/INSTALLATION.md`.
- [ ] Vérifier séparément le parcours avec LVM chiffré.
- [ ] Documenter les résultats BIOS puis UEFI et les éventuelles limites.

Liens : suivi de validation du build ; compléments aux tickets existants #13 et #14. Leur périmètre complet reste ouvert.
