# Interface KDE Plasma TérangaOS

L’édition Desktop vise Debian 13 Trixie et Plasma 6 avec le [thème global TérangaOS](../assets/themes/org.terangaos.desktop). La base visuelle reprend maintenant le thème Plasma, les icônes, les décorations et les contrôles Kvantum de Windows Modern, avec le logo et les fonds TérangaOS. Le [menu Windows Modern](../assets/third_party/org.kde.windowsmodern.startmenu/UPSTREAM.md) est intégré depuis une révision amont identifiée. Le [détail des adaptations](WIN11OS_INTEGRATION.md) décrit les composants et leurs licences.

## Diagnostic de l’ancien bureau

La session Live affichait une barre vide et le journal de Plasma indiquait `Containment graphic object not valid`. Le fichier `plasma-org.kde.plasma.desktop-appletsrc` préinstallé demandait un composant de bureau absent, `org.kde.plasma.desktop`. Il contenait aussi `launchers=` sans application. La présence de cette configuration court-circuitait la création d’une nouvelle disposition. Le modèle de panneau livré à côté n’était jamais appelé.

Le thème confie les identifiants à Plasma, utilise le bureau Dossier et crée la barre à la première connexion. Le logo et le fond de Dakar sont des JPEG. Le script de construction les installe avec une extension adaptée. Le paquet `qml-module-qt-labs-platform` fournit séparément le module requis par l’indicateur de clavier.

## Vérification dans VirtualBox

1. Vérifier la somme SHA-256 depuis `build/output` et monter le fichier ISO correspondant dans le lecteur DVD. Démarrer en mode Live avec un profil vierge. Une reprise d’état de la VM peut restaurer l’ancien bureau.
2. Contrôler le numéro de version dans `/usr/share/doc/terangaos/build.json`. Le fond de Dakar doit être visible. En bas, le logo et les cinq applications doivent être regroupés entre deux espaces flexibles. La zone système, l’horloge et le bouton pour afficher le bureau restent à droite.
3. Ouvrir le menu avec Meta ou Alt+F1, vérifier les favoris et rechercher une application. Tester Meta+E pour Dolphin, Meta+R pour KRunner et l’indicateur de clavier français. Fermer les fenêtres et vérifier que les cinq icônes restent présentes.
4. Avant publication, répéter sur une installation de test, déplacer une icône et se reconnecter pour vérifier la conservation des préférences. Ne pas supprimer la configuration d’un compte personnel pour tester la première connexion.

En cas d’écart, relever ces informations dans Konsole sans modifier le profil.

```sh
cat /usr/share/doc/terangaos/build.json
kreadconfig6 --file kdeglobals --group KDE --key LookAndFeelPackage
grep -E '^(plugin|launchers|Image|AppletOrder)=' ~/.config/plasma-org.kde.plasma.desktop-appletsrc
journalctl -b --no-pager -o cat _COMM=plasmashell | grep -Ei 'not installed|not valid|failed to initialize layout|error loading'
```

Le thème attendu est `org.terangaos.desktop`, avec `Windows-modern-dark`, `windows-modern`, `WindowsModernDark` et `kvantum` actifs. Le bureau doit utiliser `org.kde.plasma.folder`, le lanceur doit être `org.kde.windowsmodern.startmenu`, et les cinq favoris doivent correspondre aux raccourcis de la barre. Le menu doit s’ouvrir sur la page Windows 11 avec la recherche, la grille épinglée et le pied de menu. Les identifiants sont fournis au système via `/etc/xdg/kicker-extra-favoritesrc`, puis normalisés en URI Plasma 6 `applications:<desktop-id>` avant leur import dans KActivities.

La barre des tâches garde ses lanceurs dans l’ordre défini, regroupe toujours les fenêtres par application et affiche les aperçus groupés au survol. La zone système met réseau, volume et batterie (si le matériel en fournit une) avant le menu de débordement. L’horloge affiche l’heure sur 24 heures puis la date localisée; le calendrier commence le lundi. Le calendrier Windows Modern amont et le panneau système unifié restent à intégrer quand la base Plasma sera compatible avec ces widgets.

## Suivi de la validation

Le contrôle du bureau Live et celui d’une installation sur disque sont distincts. La [liste de validation](RELEASE_CHECKLIST.md) reste à compléter avant publication. Les profils organisationnels attendent la validation du bureau commun.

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

## Menu Démarrer Windows Modern

Le dépôt amont documente Plasma 6 comme prérequis. TérangaOS livre donc l’applet Windows Modern dans l’édition Desktop Trixie et la configure avec une liste épinglée correspondant au panneau. Les autres éditions conservent leur base Bookworm.
