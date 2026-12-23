# Win11OS-kde integration

TérangaOS uses the upstream [Win11OS-kde](https://github.com/yeyushengfan258/Win11OS-kde) project as a design reference for the Windows-friendly KDE experience.

The upstream project is GPL-3.0. We keep its attribution and license when reusing code or assets. TérangaOS does not run the upstream `install.sh` directly: the build pipeline installs packages and writes configuration through its own hooks so that the Senegalese wallpaper, TérangaOS palette, French keyboard and organization profiles remain authoritative.

## Integrated concepts

- centered bottom panel and familiar taskbar behavior;
- KDE color scheme and window decoration compatibility;
- Plasma widgets and KWin add-ons available for future profile variants;
- GTK style integration for applications outside KDE;
- TérangaOS-specific wallpaper, logo and palette layered on top.

## Validation requirements

Any imported theme component must work in the Live session and after installation, preserve user preferences, contain no credentials, and pass the ISO/VM checklist in `docs/RELEASE_CHECKLIST.md`.
