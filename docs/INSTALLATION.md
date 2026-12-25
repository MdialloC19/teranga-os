# Installer et essayer TérangaOS

Ce guide accompagne le nouveau pipeline 0.1.1-alpha. Les ISO antérieures, notamment celle du 28 avril 2026, ne sont pas corrigées par une modification du dépôt : il faut reconstruire une image. TérangaOS reste une version de développement. La validation VM de cette nouvelle image doit être consignée avant sa diffusion.

## Deux comptes, deux usages

| Situation | Nom d'utilisateur | Mot de passe |
| --- | --- | --- |
| Essayer le système live depuis l'ISO | `user` | `live` |
| Système installé sur le disque | Celui choisi pendant l'installation | Celui choisi pendant l'installation |

Le compte live est un compte de démonstration public avec des droits d'administration sur la session d'essai. Son mot de passe n'est pas un secret. Ne l'utilisez pas comme compte d'organisation. Ne mettez pas de données sensibles dans une session de démonstration persistante. Aucun accès SSH entrant n'est ouvert par la configuration commune du pare-feu.

L'installateur démarre séparément depuis le menu de l'ISO. Il copie le système de l'image puis crée votre compte personnel. Le compte live est créé au démarrage live, en mémoire ; il n'est pas précréé dans l'image du système installé. Aucun nom d'utilisateur ni mot de passe personnel n'est inscrit dans le preseed. La connexion root directe est désactivée. Ne choisissez pas `user` comme compte personnel afin de pouvoir vérifier clairement cette séparation.

## Obtenir l'image

Utilisez une ISO produite par le nouveau pipeline et son fichier `.sha256`. Sur Debian, vérifiez dans le même dossier :

```bash
sha256sum --check terangaos-0.1.1-alpha-desktop-amd64.sha256
```

Sur macOS :

```bash
shasum -a 256 -c terangaos-0.1.1-alpha-desktop-amd64.sha256
```

La somme vérifie l'intégrité de la copie ; l'authenticité exige une source de téléchargement de confiance. Les signatures de publication restent un chantier distinct.

## Premier essai dans VirtualBox

1. Créez une nouvelle VM Linux / Debian 64 bits : 2 processeurs, 4 Go de RAM et disque virtuel dynamique de 40 Go.
2. Attachez l'ISO au lecteur optique et utilisez le réseau NAT. Laissez les dossiers partagés désactivés pour le premier essai.
3. Démarrez sur **Live system**. Si un écran de connexion apparaît, utilisez `user` / `live`.
4. Desktop utilise KDE Plasma 6 fourni par Debian 13 (Trixie) ; Léger utilise Xfce sur Debian 12. Un bureau différent signale une autre image ou un problème de build.
5. Vérifiez le clavier français avant de saisir un mot de passe. Testez le navigateur, les applications et le son.
6. Pour installer, redémarrez la VM sur l'ISO et choisissez **Graphical install** ou **Install**. Le libellé dépend du menu BIOS/UEFI de Debian.

## Installer sur le disque virtuel

1. Choisissez la langue, le clavier et le fuseau horaire. Les valeurs proposées sont français, clavier français et Africa/Dakar.
2. Saisissez votre nom, un nom de compte personnel et un mot de passe unique. Aucun mot de passe de secours commun n'est prévu.
3. Choisissez explicitement le disque virtuel de 40 Go. Vérifiez sa taille avant de confirmer l'écriture des partitions.
4. Pour une installation conservant des données sensibles, choisissez le partitionnement guidé avec LVM chiffré et saisissez une phrase secrète de disque distincte. Sauvegardez-la : aucun mécanisme de récupération spécifique TérangaOS n'est fourni.
5. Lisez et confirmez les modifications de partitionnement. Le preseed ne confirme pas automatiquement l'effacement du disque.
6. Terminez l'installation, détachez l'ISO puis redémarrez sur le disque virtuel.
7. Connectez-vous avec le compte personnel créé à l'étape 2. Le mot de passe live ne devient pas votre mot de passe personnel.

## Contrôles après installation

Dans un terminal du système installé :

```bash
cat /etc/os-release
teranga version
sudo ufw status
systemctl is-active apparmor
systemctl list-timers 'apt-*'
getent passwd user
```

Le dernier contrôle ne doit pas trouver de compte `user` si vous avez choisi un autre nom personnel. Vérifiez aussi l'absence de connexion automatique dans `/etc/sddm.conf.d/` (Desktop) ou `/etc/lightdm/` (Léger). Sur le système installé, vos opérations d'administration doivent demander votre mot de passe personnel.

Testez une mise à jour, redémarrez et confirmez que les réglages et fichiers personnels restent présents. La présence d'un fichier de configuration de sécurité ne suffit pas à valider l'état effectif du service.

## Dépannage

- **Mot de passe refusé dans le live :** vérifiez la disposition du clavier et la version de l'ISO. Pour cette nouvelle image, les identifiants sont `user` / `live`, pas `teranga` / `teranga123`. Si l'échec persiste, conservez `/var/log/live/config.log` et `journalctl -b -u live-config` depuis une console accessible.
- **Aucune entrée d'installation :** vous utilisez probablement une ancienne image ou une construction incomplète. Ne confondez pas la présence d'un preseed dans le dépôt et l'intégration de Debian Installer dans l'ISO.
- **Écran noir :** attendre la fin du démarrage, puis essayer le mode live fail-safe et noter le contrôleur graphique de la VM.
- **Mot de passe personnel oublié :** `live` n'est pas un mot de passe de secours pour le système installé. Utilisez la procédure de récupération de votre organisation.

## Construire depuis les sources

Le pipeline ISO produit Desktop avec Debian 13 (Trixie) et Plasma 6. Léger et Server restent sur Debian 12 (Bookworm). La génération d'une image Raspberry Pi nécessite un pipeline de démarrage propre à la carte ; `--edition rpi` est refusé pour éviter de produire une ISO trompeuse.

Sur un hôte Debian 13 amd64 dédié :

```bash
sudo apt-get update
sudo apt-get install -y live-build debootstrap jq git cpio xorriso squashfs-tools grub-efi-amd64-bin grub-pc-bin syslinux-common isolinux mtools dosfstools debian-archive-keyring gcc libc6-dev make util-linux gnupg rsync xz-utils bzip2 zstd file python3 ca-certificates
make test
sudo bash scripts/build-edition.sh --edition desktop
```

Depuis macOS avec Docker Desktop :

```bash
make docker-build EDITION=desktop
```

Le script `scripts/build-in-docker.sh` crée une image d'outils Debian 13 locale au premier lancement. Les lancements suivants la réutilisent. Le volume nommé `terangaos-build-trixie-amd64` conserve les paquets téléchargés et le cache de base même après la suppression du conteneur. Ne supprimez pas ce volume pour une simple reprise. Pour mettre explicitement à jour l'image d'outils : `bash scripts/build-in-docker.sh --edition desktop --refresh-builder` ; cette opération télécharge à nouveau les outils.

Le dossier de travail du chroot reste dans ce volume Linux ; seuls les fichiers de sortie et les journaux sont écrits dans `build/` sur l'hôte. Cela évite les limitations de fichiers spéciaux des dossiers partagés macOS. Les sources sont montées en lecture seule. La construction nécessite un conteneur privilégié ; utilisez une copie de travail dédiée. Prévoyez au moins 30 Go libres pour la construction, en plus de la VM de test, et un accès aux dépôts Debian.

Sur une connexion limitée, commencez par une seule édition. Une erreur DNS ou un délai de connexion interrompt la construction : aucune nouvelle ISO complète n'est alors disponible. Rétablissez la connexion puis relancez la même commande ; les archives complètes déjà mises en cache peuvent être réutilisées. Les paquets manquants et les métadonnées à jour nécessitent toujours le réseau. Ne désactivez pas les vérifications APT pour contourner ces erreurs.

La sélection automatique de tous les firmwares est désactivée. Les firmwares explicitement listés dans `config/package-lists/base.list.chroot` restent inclus dans le système ; l'installateur n'embarque pas un second ensemble automatique. La compatibilité avec un matériel physique particulier doit donc être vérifiée séparément. Le build vise d'abord l'essai en VM.

Les sorties sont dans `build/output/`. Chaque exécution utilise un dossier neuf et partage un cache de paquets par version Debian et architecture ; APT et debootstrap conservent leurs vérifications de signature et d’intégrité. Un verrou empêche deux constructions d’écrire simultanément dans le même cache. Les journaux sont conservés dans `build/logs/`. Les métadonnées incluses dans `/usr/share/doc/terangaos/build.json` indiquent le commit source si Git est accessible, ainsi que l’indicateur `source_dirty`. Une copie non commitée ou sans métadonnées Git ne doit pas être présentée comme une publication reproductible à partir d’un commit propre. Le guide est aussi inclus à la racine de l'ISO et dans `/usr/share/doc/terangaos/`.

Pour préparer et contrôler la configuration sans construire une ISO ni utiliser root :

```bash
bash scripts/build-edition.sh --edition desktop --prepare-only
make test
```

Le succès de ces contrôles ne prouve pas qu'une ISO démarre. Avant toute publication, validez en VM : compte live, ouverture du bureau, installation avec un compte personnel, redémarrage sans ISO, absence du compte live et absence de connexion automatique.

Références : [Debian Live et les comptes](https://manpages.debian.org/bookworm/live-config-doc/live-config.7.en.html), [intégration de Debian Installer](https://live-team.pages.debian.net/live-manual/html/live-manual/customizing-installer.en.html).
