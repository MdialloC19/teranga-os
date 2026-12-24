# Windows-friendly KDE integration

The Desktop ISO targets Debian Bookworm and Plasma 5.27. The theme is assembled offline from the project tree. No theme installer or Git clone runs in the user's session.

## Upstream components

- The panel follows [Windows Modern's layout script by Jeysef](https://github.com/Jeysef/KDE-Windows-Modern/blob/e211171add1422fee8b7c160a74742cad5197c93/plasma/layout-templates/org.kde.windowsmodern.panel/contents/layout.js). Expanding spacers surround the launcher and icon tasks. The tray, clock and show-desktop button stay on the right. [Windows Modern](https://github.com/Jeysef/KDE-Windows-Modern) targets Plasma 6. The adaptation uses Bookworm's Kickoff, task manager and system widgets.
- The [Win11OS-kde defaults by yeyushengfan258](https://github.com/yeyushengfan258/Win11OS-kde/blob/9f021c3e71da7baf59a0614ab858d53b1e455fd5/plasma/look-and-feel/com.github.yeyushengfan258.Win11OS-dark/contents/defaults) supply the reference for Win11OSDark and the Aurorae decoration. The image combines them with Papirus Dark, Breeze, the TérangaOS logo and Dakar wallpaper.
- See [the adaptation notice](../assets/themes/org.terangaos.desktop/NOTICE), [theme credits](../assets/themes/win11os/AUTHORS) and [GPLv3](../assets/themes/win11os/LICENSE). Keep attribution with the theme files.

## First login

1. `scripts/build-edition.sh` stages the global theme, original artwork and Win11OS assets only for the KDE edition.
2. `03-kde-windows-theme.hook.chroot` verifies the installed plugins, desktop entries and Qt module, selects `org.terangaos.desktop` in the account skeleton and installs the appearance settings.
3. [Plasma 5.27 ShellCorona](https://github.com/KDE/plasma-workspace/blob/v5.27.5/shell/shellcorona.cpp) loads the selected theme's `contents/layouts/org.kde.plasma.desktop-layout.js` when initializing an empty layout. Plasma assigns the activity and widget IDs. The desktop uses `org.kde.plasma.folder`. The string `org.kde.plasma.desktop` identifies the shell in the filename.
4. Plasma stores the user's layout in their home directory. An existing account with saved panels will retain them. A Live boot with a fresh profile tests the defaults without changing a personal desktop.

## Verification

Run `python3 -m unittest discover -s tests -v` with Node.js available to include the JavaScript test. It checks widget order, pins, wallpaper settings and repeated execution using a test double. It cannot verify the rendered desktop or load QML. Follow [the VM procedure](KDE_INTERFACE.md) for those checks, including a separate installed-session check before release.
