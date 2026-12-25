# Session de validation Live — 24 décembre 2026

## Environnement

- VM neuve `TerangaOS-KDE-Validation-20261224` dans VirtualBox
- 4 Gio de mémoire, 2 CPU, contrôleur VMSVGA et accélération 3D désactivée
- Disque virtuel de test vierge de 32 Gio
- ISO `terangaos-0.1.1-alpha+kde1-desktop-amd64.iso`
- Démarrage Live uniquement. L’installateur n’a pas touché au disque vierge.

## Résultat observé

Le menu Live s’affiche et le système démarre jusqu’au bureau Plasma. Le fond de Dakar et la barre inférieure apparaissent. La zone système, l’horloge et le bouton Afficher le bureau sont visibles à droite. Les applications actuellement affichées dans la barre sont centrées.

Le menu Kickoff s’ouvre et affiche ses catégories et actions système. Ses favoris visibles sont Konqueror, Configuration du système et Dolphin. La configuration souhaitée avec cinq applications épinglées n’est donc pas encore en place. Le menu reste le Kickoff standard de Plasma plutôt qu’un menu compact inspiré de Windows 11.

### Cause identifiée et correction préparée

Le script écrivait la liste dans `favorites`, mais Plasma 5.27 peut déjà avoir basculé Kickoff vers les favoris conservés par KActivities. Le marqueur `favoritesPortedToKAstats` n’était pas forcé à `false` lors de la création d’un profil neuf ; Kickoff reprenait alors sa liste par défaut persistée au lieu d’importer celle du thème. Le script force maintenant l’import initial et le test vérifie ce marqueur ainsi que les six entrées.

Cette correction concerne les profils neufs. Elle ne remplace pas les favoris déjà enregistrés dans une session existante. Il faudra reconstruire l’ISO et vérifier le menu dans une nouvelle session Live pour confirmer le résultat visuel.

Captures de la session :

- `00-live-boot-menu.png` montre le menu de démarrage.
- `03-live-desktop.png` montre le bureau Live après chargement.
- `04-start-menu.png` montre le menu ouvert et les favoris réellement présents.
- `01-black-after-live-boot.png` et `02-current-vm-screen.png` conservent les observations faites avant l’achèvement du démarrage graphique. La VM poursuivait son démarrage quand ces captures ont été prises.

## Ancien défaut et correction

L’ancienne session affichait une barre vide et le journal rapportait `Containment graphic object not valid`. Le fichier statique préinstallé demandait un composant Plasma absent et avait `launchers=` vide. Le modèle de barre fourni à côté n’était pas utilisé.

Le nouvel ISO fournit un thème global Plasma qui confie les identifiants de widgets à Plasma, utilise le bureau Dossier et crée la barre à partir d’un script de première connexion. Cette version rend visible le fond de Dakar et un groupe d’applications centré. Le menu démarre, mais ses favoris affichés ne correspondent pas aux cinq applications demandées. Vérifier la configuration Kickoff effective et le modèle d’icônes avant de considérer cette partie terminée.

## Travail restant pour se rapprocher de Windows 11

1. Reconstruire l’ISO, démarrer une session Live neuve et confirmer que les favoris importés correspondent aux raccourcis de la barre.
2. Le menu Démarrer complet de KDE-Windows-Modern exige Plasma 6 ; étudier un port Plasma 5 ou planifier une migration séparément validée. Ne pas installer directement son plasmoid Plasma 6 dans l’image Bookworm.
3. Vérifier que le logo de démarrage TérangaOS apparaît à gauche de la barre. Dans cette capture, l’icône visible est petite et son apparence devra être contrôlée à l’échelle réelle.
4. Contrôler les fenêtres, leurs boutons et la décoration Aurorae, l’ouverture des applications, les menus contextuels, les notifications, le réseau, le volume, la disposition française et les raccourcis clavier.
5. Régler la taille, l’espacement et les effets de la barre pour la rendre lisible sur différentes résolutions. Vérifier également l’affichage après reconnexion.
6. Répéter ces contrôles sur un système installé avant d’annoncer une version prête à publier.

Plasma peut s’inspirer de l’apparence de Windows 11, mais ces contrôles ne transforment pas l’environnement en Windows 11 ni ne garantissent un rendu pixel pour pixel identique.

## Provenance

Le panneau reprend le principe des deux espaces flexibles du script de [KDE-Windows-Modern](https://github.com/Jeysef/KDE-Windows-Modern), adapté aux composants Plasma 5.27 de Debian. Les couleurs et décorations viennent de [Win11OS-kde](https://github.com/yeyushengfan258/Win11OS-kde). Voir [les adaptations et licences](../../WIN11OS_INTEGRATION.md).
