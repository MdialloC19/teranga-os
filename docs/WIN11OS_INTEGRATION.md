# Windows-friendly KDE integration

The Desktop ISO targets Debian 13 Trixie and Plasma 6.3.6. TérangaOS stages the Windows Modern look from the project tree; no theme installer or Git clone runs in the user's session.

## Upstream components

- The centered panel follows [Windows Modern's Plasma 6 layout](https://github.com/Jeysef/KDE-Windows-Modern/blob/e211171add1422fee8b7c160a74742cad5197c93/plasma/layout-templates/org.kde.windowsmodern.panel/contents/layout.js): a full-width opaque 48 px panel, centered Start/tasks, and tray, two-line clock and show-desktop control at the right.
- The native icon task manager now groups windows by application at all times and uses grouped hover previews, while keeping the five launchers pinned in their configured order.
- The Start Menu applet is based on [Windows Modern at the same revision](https://github.com/Jeysef/KDE-Windows-Modern/tree/e211171add1422fee8b7c160a74742cad5197c93/plasma/applets/org.kde.windowsmodern.startmenu). TérangaOS declares its five default pins using KDE’s supported `/etc/xdg/kicker-extra-favoritesrc` system configuration, then imports the curated first-session pins using Plasma 6 `applications:` favorite URLs and normalizes older bare `.desktop` IDs.
- The image now includes the reference Windows Modern dark Plasma desktop theme, Windows-style icon theme, Aurorae window decoration, Kvantum widget theme and color scheme. The TérangaOS logo, Dakar wallpaper and SDDM branding remain the local identity.
- The layout now keeps network, volume and (when hardware exposes it) battery in a compact Windows 11 status group; remaining tray entries stay behind the overflow control. The clock uses a two-line 24-hour layout, short localized date and Monday-first calendar.
- The upstream custom System Tray and Icon Tasks applets need Plasma 6.7 or later; the upstream custom digital clock needs 6.6 or later. Debian 13 Trixie supplies Plasma 6.3.6, so this ISO uses the themed native Plasma tray, tasks and clock. This preserves working controls, but the calendar and tray flyout do not yet match the reference's custom Windows Modern popups. Use the upstream widgets after moving to a compatible Plasma base or porting them to Trixie; do not install them as defaults on 6.3.6.
- See [the integration attribution](../assets/themes/windows-modern/ATTRIBUTION.md), [upstream authors](../assets/themes/windows-modern/AUTHORS), [GPL license](../assets/themes/windows-modern/LICENSE), and [TérangaOS adaptation notice](../assets/themes/org.terangaos.desktop/NOTICE).

## First login

1. `scripts/build-edition.sh` stages the global theme, original artwork, Windows Modern assets and applet only for the KDE edition.
2. `03-kde-windows-theme.hook.chroot` verifies the installed plugins, desktop entries and Qt modules, selects `org.terangaos.desktop` in the account skeleton and installs the appearance settings.
3. Plasma Shell loads the selected theme's `contents/layouts/org.kde.plasma.desktop-layout.js` when initializing an empty layout. Plasma assigns the activity and widget IDs. The desktop uses `org.kde.plasma.folder`. The string `org.kde.plasma.desktop` identifies the shell in the filename.
4. Plasma stores the user's layout in their home directory. An existing account with saved panels will retain them. A Live boot with a fresh profile tests the defaults without changing a personal desktop.

## Verification

The current source changes are awaiting the user's next ISO build. After that build, follow [the VM procedure](KDE_INTERFACE.md) to inspect the panel grouping, calendar, tray flyout and Start menu in a fresh profile, including a separate installed-session check before release.
