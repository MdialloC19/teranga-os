# Windows Modern Start Menu provenance

- Upstream: https://github.com/Jeysef/KDE-Windows-Modern
- Component: `plasma/applets/org.kde.windowsmodern.startmenu`
- Revision: `e211171add1422fee8b7c160a74742cad5197c93`
- License: GPL-3.0-or-later; see the bundled `LICENSE` and `AUTHORS` files.

TérangaOS adapts the applet's first-session favorites migration so its configured favorites replace KActivities' generic defaults, then configures it from the global Plasma layout with the TérangaOS pinned application list. The upstream metadata requires Plasma 6.0 or newer; the Desktop edition therefore targets Debian 13 (Trixie). Other editions remain on their existing Debian base.
