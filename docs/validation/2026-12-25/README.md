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

The source now configures the Windows Modern launcher with its dedicated custom-image settings and the packaged `logo-icon.png`. The earlier layout wrote a filesystem path into the symbolic `icon` setting, so the applet kept showing its generic glyph. The SDDM Breeze theme is also configured to use the Dakar wallpaper and TérangaOS logo at the graphical sign-in screen. The panel now stages Windows Modern's Plasma theme, icon theme, Aurorae decoration, Kvantum style and dark color scheme. Its full-width 48 px bar uses the matching panel artwork, grouped task icons and a two-line clock. The menu now replaces KActivities' generic pins with the five configured TérangaOS applications on the first launch.

These source changes are not present in the ISO pictured above: that ISO was built before these corrections. They need a new ISO build and a fresh live boot before their appearance can be confirmed. The existing Plasma system tray and digital clock remain native widgets, which provide the calendar popup and device icons. The upstream custom System Tray and Icon Tasks require Plasma 6.7+, and its custom clock needs 6.6+; this ISO has Plasma 6.3.6. A battery icon appears when the machine exposes a battery device; this VirtualBox desktop VM does not expose one. Sound devices are also disabled in this VM, as noted above.

## Follow-up

Rebuild and boot a fresh profile to verify the launcher logo, SDDM branding, Windows Modern theme, all five pinned applications, stacked clock and calendar. Then verify the live and installed first-login paths. A later upgrade to a Plasma 6.7+ base is required to use the upstream custom tray and taskbar applets. Enable virtual audio in the validation VM before checking sound controls.
