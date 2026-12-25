# Plasma 6 ISO validation

## Image and VM

- ISO: `terangaos-0.1.1-alpha+plasma6-desktop-amd64.iso`
- Base: Debian 13 Trixie, amd64
- Plasma packages in the generated package manifest: Plasma Desktop/Workspace 6.3.6
- SHA-256: `2d481e1148b9922d17caf6327e01bb27c6ad09ed8684b29402f8e6db75a58895`
- VM: `TerangaOS-KDE-Validation-20261224`, VirtualBox, 4096 MiB RAM, 2 CPUs, BIOS, 1280×800 display
- Boot mode: live session from the ISO; no installation was performed

## Results

- ISO checksum matches the generated `.sha256` file.
- The VM booted from the ISO into the live desktop. Plasma 6 displayed the Dakar wallpaper and centered panel.
- The Windows Modern menu opened. Its search field returned Firefox ESR for the query `firefox`.
- The pinned grid showed only Firefox ESR, System Settings, and Dolphin. The panel layout config requests five pins (Dolphin, Firefox ESR, Writer, Thunderbird, Konsole). The configured list was therefore not imported into the visible menu on this live boot.
- VirtualBox audio is disabled for this VM, so Plasma reports that no input/output audio device is available. This is a VM setting, not evidence of an ISO audio regression.

## Captures

- `01-live-desktop.png`: live desktop and centered panel.
- `02-start-menu-search.png`: Windows Modern menu search result for Firefox ESR.
- `03-live-lock-screen.png`: the same live VM after its session locked; this records the current ISO’s lock screen, not the new SDDM branding.

## Branding and right side of the panel

The source configures the Windows Modern launcher with its dedicated custom-image settings and packaged logo. The SDDM Breeze theme is configured to use the Dakar wallpaper and TérangaOS avatar at graphical sign-in. The panel stages Windows Modern's Plasma theme, icon theme, Aurorae decoration, Kvantum style and dark color scheme. Its full-width 48 px bar uses the matching panel artwork, grouped task icons and a two-line clock. The five desired menu pins are declared both in the applet configuration and through KDE's system-wide `kicker-extra-favoritesrc` mechanism. The first new ISO still showed an empty pinned area, so this configuration needs another clean-boot check before it can be called fixed.

These source changes are not present in the ISO pictured above: that ISO was built before these corrections. They need the user's next ISO build and a fresh live boot before their appearance can be confirmed. The native icon task manager is configured to always group windows by application and show grouped previews on hover. The Plasma system tray and digital clock remain native widgets on Plasma 6.3.6, configured to keep network, sound and available battery icons in the taskbar status group and to show a two-line 24-hour clock with a Monday-first calendar. The upstream custom System Tray and Icon Tasks require Plasma 6.7+, and its custom clock needs 6.6+; the reference-style Quick Settings/calendar popup therefore remains a known gap on this base. A battery icon appears when the machine exposes a battery device; this VirtualBox desktop VM does not expose one. Sound devices are also disabled in this VM, as noted above.

## Follow-up

Verify the launcher logo, SDDM branding, Windows Modern theme, all five pinned applications, stacked clock and calendar in a fresh profile. Then verify the live and installed first-login paths. A later upgrade to a Plasma 6.7+ base is required to use the upstream custom tray and taskbar applets. Enable virtual audio in the validation VM before checking sound controls.

## Fresh ISO retest (12:00)

- ISO retested: `build/output/terangaos-0.1.1-alpha+plasma6-desktop-amd64.iso`
- SHA-256: `e7b183814b877103dc81e9a3faaccad3f179a69912839fee606c66ba43cdabbf`
- VM: `TerangaOS-UI-Validation-20261225`, fresh diskless VirtualBox VM, 4096 MiB RAM, 2 CPUs, BIOS, 1280×800; live session only.
- Boot: successful. The Dakar desktop, centered panel, five visible launchers, TérangaOS launcher logo, and stacked clock/date are visible.
- Start menu: opens, but its `Pinned` area is entirely empty on this fresh ISO boot. This reproduces the primary launcher defect and means the five configured menu pins are not validated.
- `All apps`, search results, calendar popup and tray controls were not completed in this retest because host UI automation could not connect to the VM window. Do not treat these as passed.
- No installation, disk changes, commit or push was made.

### New captures

- `04-fresh-iso-desktop.png`: desktop from the fresh ISO VM.
- `05-fresh-iso-start-menu-empty-pins.png`: Start menu showing the empty pinned area.

The next step is to fix and rebuild the Start menu pin model, then retest on a clean live boot before pushing. The current fresh-ISO observation takes precedence over the earlier historical note that the configured five pins appeared on another image/session.

## Branded boot retest (12:00)

- ISO: `terangaos-0.1.1-alpha-desktop-amd64.iso`
- SHA-256: `2848f2e1d5d82d00713b340facd8df378b922d7a5019bc60d79c95ef51c9eebb`
- VM: `TerangaOS-Branding-Validation-20261225`, fresh diskless VirtualBox VM, 4096 MiB RAM, 2 CPUs, BIOS, 1024×768; live session only.
- Boot menu: the custom Syslinux screen displays TérangaOS branding and an “Essayer TérangaOS” live entry. In this ISO, the installer entry still reads “Start installer”; the Syslinux installer templates are now translated and branded in source for the next build.
- Desktop: live session boots successfully with the Dakar wallpaper, centered Windows Modern panel, custom launcher icon, and an “Installer TérangaOS” desktop shortcut. The Start menu footer identifies the session as “TérangaOS Live” and displays the TérangaOS avatar.
- Start menu: opens, but its pinned grid is still empty. Search for `firefox` returns Firefox ESR. The current QML-only favorite normalization did not resolve the pin defect.
- Plymouth splash and SDDM sign-in were not visually observed in this run. The live session auto-logs in, so SDDM remains unverified.
- No installation, disk changes, commit or push was made.

### Captures

- `06-branding-boot.png`: new TérangaOS Syslinux boot screen.
- `07-branding-live-desktop.png`: successful boot into the branded live session.
- `08-branding-start-menu.png`: empty pinned area with TérangaOS Live identity and avatar.
- `09-branding-menu-search.png`: Firefox ESR search result in the Windows Modern menu.

KDE’s system administration documentation specifies `/etc/xdg/kicker-extra-favoritesrc` for system-wide menu favorites, including the `Prepend` and `IgnoreDefaults` keys. That supported configuration is now added to the source for the next build. The next fresh-ISO test must confirm whether it seeds favorites into the custom Windows Modern menu.

## Final branded ISO retest

- ISO: `build/output/terangaos-0.1.1-alpha-desktop-amd64.iso`
- SHA-256: `3a00d5ea9e1f0159a59dc9d95cfbf10ac48486c8173872eef2d24233fcdcede7`
- VM: `TerangaOS-Branding-Validation-20261225`, diskless VirtualBox VM, 4096 MiB RAM, 2 CPUs, BIOS, 1280×800; started again after the build completed.
- Boot: successful. The BIOS/Syslinux menu now shows TérangaOS branding and French entries, including “Essayer TérangaOS”, “Installer TérangaOS” and “Installation graphique”.
- Desktop: successful live boot with the Dakar wallpaper, centered Windows Modern panel, TérangaOS installer icon and branded desktop shortcut.
- Start menu and calendar: not verified in this run. Host UI automation could not connect to the VM window, and VirtualBox keyboard injection did not open the launcher. Do not mark the pin fix or calendar appearance as passed.
- No installation, disk changes, commit or push was made.

### Final ISO captures

- `10-final-iso-boot.png`: branded BIOS/Syslinux menu with localized TérangaOS installer entries.
- `11-final-iso-live-boot.png`: successful live desktop from the final ISO.

### Remaining visual gap

The calendar and right-side system tray are still the native Plasma 6.3.6 widgets with the Windows Modern theme. Upstream Windows Modern custom tray/icon-task widgets require Plasma 6.7+, and its custom clock requires Plasma 6.6+. This ISO therefore does not yet reproduce the Windows 11 calendar/Quick Settings flyout. The battery status also cannot be evaluated in this VirtualBox desktop VM because it does not expose a battery device. Resolve this through a compatible Plasma base or a TérangaOS port of those widgets, then verify the flyouts in a fresh VM.

## Latest user-built ISO retest

- ISO: `build/output/terangaos-0.1.1-alpha-desktop-amd64.iso` (built 2026-12-25 22:07 local time)
- SHA-256: `788d9a5257045a37cdeb11405c8ac3d3310224fd5caa5cc29923d54ba93a41d2`
- VM: `TerangaOS-UI-Validation-20261225-build2`, fresh diskless VirtualBox VM, 4096 MiB RAM, 2 CPUs, BIOS, VMSVGA, NAT, Live session only.
- Boot and desktop: successful. The branded Dakar wallpaper, TérangaOS Start icon, pinned taskbar launchers, and stacked 24-hour clock/date appeared.
- Start menu: opens, but its pinned grid is empty. Searching `firefox` returns Firefox ESR. The pin configuration remains unresolved and should be fixed before calling the interface ready for friends to test.
- Calendar: opens and shows French weekday labels with Monday first. It remains the native Plasma 6.3.6 popup, with a square dark panel; it does not match the Windows Modern reference popup yet.
- Hardware-dependent tray: the VM has no battery device, so battery display cannot be confirmed. No installation to disk was performed.

### Latest ISO captures

- `12-new-build-start-empty-pins.png`: the empty pinned grid on the fresh VM.
- `12-new-build-start-search.png`: working Firefox ESR search result.
- `13-new-build-desktop.png`: successful fresh Live desktop.
