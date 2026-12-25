// SPDX-License-Identifier: GPL-3.0-only
// Adapted 2026-12-25 from Jeysef/KDE-Windows-Modern, e211171add1422fee8b7c160a74742cad5197c93.
// Plasma 6: use native widgets and one primary panel.
var desktopsArray = desktopsForActivity(currentActivity());
for (var i = 0; i < desktopsArray.length; ++i) {
    var desktop = desktopsArray[i];
    desktop.wallpaperPlugin = "org.kde.image";
    desktop.currentConfigGroup = ["Wallpaper", "org.kde.image", "General"];
    desktop.writeConfig("Image", "file:///usr/share/wallpapers/TerangaDakar/contents/images/1024x1024.jpg");
}

// Keep personal panels when this script is evaluated a second time.
if (panels().length === 0) {
    var panel = new Panel;
    panel.location = "bottom";
    panel.height = 48;
    panel.alignment = "center";
    panel.lengthMode = "fill";
    panel.floating = false;
    panel.opacity = "opaque";
    panel.hiding = "none";

    // Two expanding spacers center the group independently of the tray width.
    panel.addWidget("org.kde.plasma.panelspacer");
    var start = panel.addWidget("org.kde.windowsmodern.startmenu");
    start.currentConfigGroup = ["Shortcuts"];
    start.writeConfig("global", "Alt+F1");
    start.currentConfigGroup = ["General"];
    // The Windows Modern applet keeps its symbolic icon and custom image in
    // separate settings.  Point the image setting at the packaged TérangaOS
    // mark so Plasma never falls back to the generic Start glyph.
    start.writeConfig("useCustomButtonImage", true);
    start.writeConfig("customButtonImage", "file:///usr/share/terangaos/branding/logo-icon.png");
    var apps = [
        "org.kde.dolphin.desktop",
        "firefox-esr.desktop",
        "libreoffice-writer.desktop",
        "thunderbird.desktop",
        "org.kde.konsole.desktop"
    ];
    start.writeConfig("favoriteApps", apps.map(function (id) { return "applications:" + id; }));
    start.writeConfig("favoriteSystemActions", ["logout", "reboot", "shutdown"]);
    start.writeConfig("showRecentApps", false);
    start.writeConfig("showRecentDocs", false);
    start.writeConfig("menuLayout", 1);
    // Let the upstream applet import this curated list into KActivities on
    // first launch instead of seeding its generic Plasma defaults.
    start.writeConfig("favoritesPortedToKAstats", false);

    var tasks = panel.addWidget("org.kde.plasma.icontasks");
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", apps.map(function (id) { return "applications:" + id; }));
    tasks.writeConfig("showOnlyCurrentScreen", false);
    tasks.writeConfig("showOnlyCurrentDesktop", false);
    tasks.writeConfig("showOnlyCurrentActivity", false);
    tasks.writeConfig("groupingStrategy", 1);
    tasks.writeConfig("onlyGroupWhenFull", false);
    tasks.writeConfig("groupPopups", true);
    tasks.writeConfig("groupedTaskVisualization", 1);
    tasks.writeConfig("maxStripes", 1);
    panel.addWidget("org.kde.plasma.panelspacer");

    var tray = panel.addWidget("org.kde.plasma.systemtray");
    tray.currentConfigGroup = ["General"];
    tray.writeConfig("showAllItems", false);
    // Keep the Windows 11 status cluster visible in the panel. Other tray
    // items stay behind Plasma's overflow button, like the reference layout.
    tray.writeConfig("shownItems", [
        "org.kde.plasma.networkmanagement",
        "org.kde.plasma.volume",
        "org.kde.plasma.battery"
    ]);
    tray.writeConfig("iconSpacing", 2);
    var clock = panel.addWidget("org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", true);
    clock.writeConfig("use24hFormat", 1);
    clock.writeConfig("dateFormat", "shortDate");
    clock.writeConfig("dateDisplayFormat", 2);
    clock.writeConfig("firstDayOfWeek", 1);
    clock.writeConfig("showWeekNumbers", false);
    clock.writeConfig("showSeconds", false);
    clock.writeConfig("autoFontAndSize", true);
    var showDesktop = panel.addWidget("org.kde.plasma.showdesktop");
    showDesktop.currentConfigGroup = ["General"];
    showDesktop.writeConfig("size", 6);
}
