/***************************************************************************
 *   Copyright (C) 2014-2015 by Eike Hein <hein@kde.org>                   *
 *                                                                         *
 *   This program is free software; you can redistribute it and/or modify  *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This program is distributed in the hope that it will be useful,       *
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of        *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the         *
 *   GNU General Public License for more details.                          *
 *                                                                         *
 *   You should have received a copy of the GNU General Public License     *
 *   along with this program; if not, write to the                         *
 *   Free Software Foundation, Inc.,                                       *
 *   51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA .        *
 ***************************************************************************/

import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.private.kicker as Kicker

PlasmoidItem {
    id: kicker


    signal reset

    property bool isDash: false

    preferredRepresentation: fullRepresentation
    compactRepresentation: null
    fullRepresentation: panelButton

    // "treat-drawer" is the icon shipped with the widget; any other name comes from the icon theme
    readonly property string launcherIcon: Plasmoid.configuration.icon === "treat-drawer"
        ? decodeURIComponent(Qt.resolvedUrl("../icons/treat-drawer.svg").toString().replace("file://", ""))
        : Plasmoid.configuration.icon

    Plasmoid.icon: launcherIcon
    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Edit Applications…")
            icon.name: "kmenuedit"
            onTriggered: kicker.action_menuedit()
        }
    ]

    // Kicker reads "configuration" from the object given as appletInterface. Without it there is no "Hide Application" action.
    readonly property QtObject configuration: Plasmoid.configuration

    property Item dragSource: null

    property QtObject globalFavorites: rootModel.favoritesModel
    property QtObject systemFavorites: rootModel.systemFavoritesModel

    property bool debugEnabled: false

    function action_menuedit() {
        processRunner.runMenuEditor();
    }

    Component {
        id: panelButton
        CompactRepresentation {}
    }

    Kicker.RootModel {
        id: rootModel

        autoPopulate: false

        appNameFormat: Plasmoid.configuration.appNameFormat
        flat: true
        sorted: true
        showSeparators: false
        appletInterface: kicker

        paginate: true
        showAllApps: true
//         showRecentApps: false
        //showRecentApps: Plasmoid.configuration.showRecentAppsCategory
        //showRecentDocs: Plasmoid.configuration.showRecentFilesCategory

        showRecentApps: true
        showRecentDocs: true

        showPowerSession: false

        onFavoritesModelChanged: {
            if ("initForClient" in favoritesModel) {
                favoritesModel.initForClient("org.kde.plasma.kicker.favorites.instance-" + Plasmoid.id)

                if (!Plasmoid.configuration.favoritesPortedToKAstats) {
                    favoritesModel.portOldFavorites(Plasmoid.configuration.favoriteApps);
                    Plasmoid.configuration.favoritesPortedToKAstats = true;
                }
            } else {
                favoritesModel.favorites = Plasmoid.configuration.favoriteApps;
            }

            favoritesModel.maxFavorites = pageSize;
        }

        onSystemFavoritesModelChanged: {
           systemFavoritesModel.enabled = false;
           systemFavoritesModel.favorites = Plasmoid.configuration.favoriteSystemActions;
           systemFavoritesModel.maxFavorites = 8;
        }

        Component.onCompleted: {
            if ("initForClient" in favoritesModel) {
               favoritesModel.initForClient("org.kde.plasma.kicker.favorites.instance-" + Plasmoid.id)
               if (!Plasmoid.configuration.favoritesPortedToKAstats) {
                   favoritesModel.portOldFavorites(Plasmoid.configuration.favoriteApps);
                   Plasmoid.configuration.favoritesPortedToKAstats = true;
               }
            } else {
               favoritesModel.favorites = Plasmoid.configuration.favoriteApps;
            }
            favoritesModel.maxFavorites = pageSize;
            rootModel.refresh();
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
           Plasmoid.configuration.favoriteSystemActions = target.favorites;
        }
    }

    Connections {
        target: Plasmoid.configuration

        function onFavoriteAppsChanged() {
            globalFavorites.favorites = Plasmoid.configuration.favoriteApps;
        }

        function onFavoriteSystemActionsChanged() {
            systemFavorites.favorites = Plasmoid.configuration.favoriteSystemActions;
        }
    }

    Kicker.RunnerModel {
        id: runnerModel

        runners: ["krunner_sessions","krunner_services","krunner_systemsettings","baloosearch","calculator","locations",
            "krunner_recentdocuments","krunner_placesrunner","krunner_bookmarksrunner"]
        appletInterface: kicker
        mergeResults: true
    }

    Kicker.DragHelper {
        id: dragHelper
    }

    Kicker.ProcessRunner {
        id: processRunner;
    }

    function resetDragSource() {
        dragSource = null;
    }

    Component.onCompleted: {
        rootModel.refreshed.connect(reset);
        dragHelper.dropped.connect(resetDragSource);
    }

    function log(msg) {
        if (debugEnabled) {
            console.log(msg)
        }
    }
}
