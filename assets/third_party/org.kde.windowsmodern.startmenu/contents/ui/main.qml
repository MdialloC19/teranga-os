/***************************************************************************
 *   Ported from com.jeysef.windowsmodernstartmenu
 *   License: GPL-3.0-or-later
 *   Author: Jeysef
 ***************************************************************************/

import QtQuick

import org.kde.plasma.plasmoid

import org.kde.plasma.core as PlasmaCore

import org.kde.plasma.private.kicker 0.1 as Kicker

PlasmoidItem {

    id: kicker

    anchors.fill: parent

    preferredRepresentation: compactRep
    compactRepresentation: compactRep
    fullRepresentation: compactRep

    function action_menuedit() {
        processRunner.runMenuEditor();
    }

    Component {
        id: compactRep
        CompactRepresentation {}
    }

    property QtObject globalFavorites: rootModel.favoritesModel
    property QtObject systemFavorites: rootModel.systemFavoritesModel

    function activityFavoriteId(id) {
        // Plasma 6 stores application favorites as applications: URLs. Older
        // Kicker configuration also accepts bare .desktop IDs, but KActivities
        // can persist those as unresolved favorites and then show an empty grid.
        if (typeof id !== "string" || id.length === 0 || id.indexOf(":") >= 0)
            return id;
        return id.endsWith(".desktop") ? "applications:" + id : id;
    }

    Plasmoid.icon: Plasmoid.configuration.useCustomButtonImage
                   ? Plasmoid.configuration.customButtonImage
                   : Plasmoid.configuration.icon

    onSystemFavoritesChanged: {
        if (systemFavorites) {
            systemFavorites.favorites = Plasmoid.configuration.favoriteSystemActions;
        }
    }

    Kicker.RootModel {
        id: rootModel

        autoPopulate: false

        appNameFormat: 0
        flat: true
        sorted: true
        showAllAppsCategorized: false
        showSeparators: false
        appletInterface: kicker
        showAllApps: true
        showRecentApps: Plasmoid.configuration.showRecentApps
        showRecentDocs: Plasmoid.configuration.showRecentDocs
        showPowerSession: false

        onShowRecentAppsChanged: {
            Plasmoid.configuration.showRecentApps = showRecentApps;
        }

        onShowRecentDocsChanged: {
            Plasmoid.configuration.showRecentDocs = showRecentDocs;
        }

        Component.onCompleted: {
            favoritesModel.initForClient("org.kde.plasma.kicker.favorites.instance-" + Plasmoid.id)

            if (!Plasmoid.configuration.favoritesPortedToKAstats) {
                // KActivities may already contain Plasma's generic defaults
                // in a fresh session. Replace those defaults with the
                // distro's curated list on the first launch, then preserve
                // any later edits made by the user.
                favoritesModel.favorites = Plasmoid.configuration.favoriteApps.map(activityFavoriteId);
                Plasmoid.configuration.favoritesPortedToKAstats = true;
            }
        }
    }

    Connections {
        target: globalFavorites

        function onFavoritesChanged() {
            Plasmoid.configuration.favoriteApps = target.favorites;
        }
    }

    Connections {
        target: systemFavorites

        function onFavoritesChanged() {
            if (Plasmoid.configuration && target)
                Plasmoid.configuration.favoriteSystemActions = target.favorites;
        }
    }

    Connections {
        target: Plasmoid.configuration

        function onFavoriteAppsChanged() {
            globalFavorites.favorites = Plasmoid.configuration.favoriteApps.map(activityFavoriteId);
        }

        function onFavoriteSystemActionsChanged() {
            systemFavorites.favorites = Plasmoid.configuration.favoriteSystemActions;
        }

        function onHiddenApplicationsChanged() {
            rootModel.refresh();
        }
    }

    Kicker.RunnerModel {
        id: runnerModel

        appletInterface: kicker

        favoritesModel: globalFavorites

        // Always load the full runner set; the SearchPage filter pills
        // narrow results via Milou's singleRunner property instead of
        // rebuilding this model.
        runners: ["krunner_services",
                  "baloosearch",
                  "bookmarks",
                  "krunner_systemsettings",
                  "krunner_sessions",
                  "krunner_powerdevil",
                  "calculator",
                  "unitconverter"]
    }

    Kicker.ProcessRunner {
        id: processRunner
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Edit Applications…")
            icon.name: "kmenuedit"
            visible: Plasmoid.immutability !== PlasmaCore.Types.SystemImmutable
            onTriggered: processRunner.runMenuEditor()
        }
    ]

    Component.onCompleted: {
        if (Plasmoid.hasOwnProperty("activationTogglesExpanded")) {
            Plasmoid.activationTogglesExpanded = true;
        }
    }
}
