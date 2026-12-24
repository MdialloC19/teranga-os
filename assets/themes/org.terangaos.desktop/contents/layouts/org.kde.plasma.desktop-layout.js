// SPDX-License-Identifier: GPL-3.0-only
// Adapted 2026-12-24 from Jeysef/KDE-Windows-Modern, e211171add1422fee8b7c160a74742cad5197c93.
// Plasma 5.27: use native widgets, the current activity and one primary panel.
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
    panel.hiding = "none";

    // Two expanding spacers center the group independently of the tray width.
    panel.addWidget("org.kde.plasma.panelspacer");
    var start = panel.addWidget("org.kde.plasma.kickoff");
    start.currentConfigGroup = ["Shortcuts"];
    start.writeConfig("global", "Alt+F1");
    start.currentConfigGroup = ["General"];
    start.writeConfig("icon", "/usr/share/terangaos/branding/start.jpg");
    var apps = [
        "org.kde.dolphin.desktop",
        "firefox-esr.desktop",
        "libreoffice-writer.desktop",
        "thunderbird.desktop",
        "org.kde.konsole.desktop"
    ];
    start.writeConfig("favorites", apps.concat(["systemsettings.desktop"]));

    var tasks = panel.addWidget("org.kde.plasma.icontasks");
    tasks.currentConfigGroup = ["General"];
    tasks.writeConfig("launchers", apps.map(function (id) { return "applications:" + id; }));
    tasks.writeConfig("showOnlyCurrentScreen", false);
    tasks.writeConfig("showOnlyCurrentDesktop", false);
    tasks.writeConfig("maxStripes", 1);
    panel.addWidget("org.kde.plasma.panelspacer");

    panel.addWidget("org.kde.plasma.systemtray");
    var clock = panel.addWidget("org.kde.plasma.digitalclock");
    clock.currentConfigGroup = ["Appearance"];
    clock.writeConfig("showDate", true);
    clock.writeConfig("use24hFormat", 1);
    panel.addWidget("org.kde.plasma.showdesktop");
}
