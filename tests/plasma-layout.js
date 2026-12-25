// SPDX-License-Identifier: GPL-3.0-or-later
// Exercise the staged layout with a small Plasma scripting API test double.
const assert = require("node:assert/strict");
const fs = require("node:fs");
const vm = require("node:vm");
const layout = new vm.Script(fs.readFileSync(process.argv[2], "utf8"));
const panels = [];

class Widget {
    constructor(id) {
        this.id = id;
        this.settings = {};
    }
    writeConfig(name, value) {
        this.settings[this.currentConfigGroup.join("/") + "/" + name] = value;
    }
}
class Panel {
    constructor() {
        panels.push(this);
        this.widgets = [];
    }
    addWidget(id) {
        const widget = new Widget(id);
        this.widgets.push(widget);
        return widget;
    }
}
const screens = [new Widget(), new Widget()];
const session = {
    Panel,
    currentActivity: () => "fresh-activity",
    desktopsForActivity: id => id === "fresh-activity" ? screens : [],
    panels: () => panels,
};
layout.runInNewContext(session);
assert.equal(panels.length, 1);
const [panel] = panels;
assert.equal(panel.location, "bottom");
assert.equal(panel.height, 48);
assert.equal(panel.lengthMode, "fill");
assert.equal(panel.floating, false);
assert.equal(panel.opacity, "opaque");
assert.deepEqual(panel.widgets.map(widget => widget.id),
    ["org.kde.plasma.panelspacer", "org.kde.windowsmodern.startmenu", "org.kde.plasma.icontasks", "org.kde.plasma.panelspacer", "org.kde.plasma.systemtray", "org.kde.plasma.digitalclock", "org.kde.plasma.showdesktop"]);
assert.deepEqual(Array.from(panel.widgets[2].settings["General/launchers"]), [
    "applications:org.kde.dolphin.desktop", "applications:firefox-esr.desktop",
    "applications:libreoffice-writer.desktop", "applications:thunderbird.desktop",
    "applications:org.kde.konsole.desktop"
]);
assert.deepEqual(Array.from(panel.widgets[1].settings["General/favoriteApps"]), [
    "applications:org.kde.dolphin.desktop", "applications:firefox-esr.desktop",
    "applications:libreoffice-writer.desktop", "applications:thunderbird.desktop", "applications:org.kde.konsole.desktop"
]);
assert.equal(panel.widgets[1].settings["General/useCustomButtonImage"], true);
assert.equal(panel.widgets[1].settings["General/customButtonImage"],
    "file:///usr/share/terangaos/branding/logo-icon.png");
assert.equal(panel.widgets[1].settings["General/menuLayout"], 1);
assert.equal(panel.widgets[1].settings["General/showRecentApps"], false);
assert.equal(panel.widgets[1].settings["General/showRecentDocs"], false);
assert.equal(panel.widgets[1].settings["General/favoritesPortedToKAstats"], false);
assert.equal(panel.widgets[2].settings["General/groupingStrategy"], 1);
assert.equal(panel.widgets[2].settings["General/showOnlyCurrentActivity"], false);
assert.equal(panel.widgets[4].settings["General/showAllItems"], false);
assert.equal(panel.widgets[5].settings["Appearance/dateDisplayFormat"], 2);
assert.equal(panel.widgets[5].settings["Appearance/showSeconds"], false);
assert.equal(panel.widgets[5].settings["Appearance/autoFontAndSize"], true);
assert.equal(panel.widgets[6].settings["General/size"], 6);
for (const desktop of screens) {
    assert.equal(desktop.wallpaperPlugin, "org.kde.image");
    assert.match(desktop.settings["Wallpaper/org.kde.image/General/Image"], /TerangaDakar\/.*\.jpg$/);
}
panel.addWidget("user.widget");
layout.runInNewContext(session);
assert.equal(panels.length, 1);
assert.equal(panel.widgets.length, 8);
assert.equal(panel.widgets[7].id, "user.widget");
