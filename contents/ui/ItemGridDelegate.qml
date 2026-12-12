import QtQuick

import org.kde.plasma.plasmoid

// for using ColumnLayout
import QtQuick.Layouts
import QtQuick.Controls

import "../code/tools.js" as Tools

Item {
    id: item

    width: GridView.view.cellWidth
    height: GridView.view.cellHeight

    property bool showLabel: true
    property int tileWidth: width
    property int tileHeight: height
    property int iconSize: 0
    property bool showToolTips: Plasmoid.configuration.tooltipsInGrid

    readonly property var m: model
    readonly property string icon: iconNameOf(model.decoration)
    readonly property int itemIndex: model.index
    readonly property url url: model.url != undefined ? model.url : ""
    property bool pressed: false
    readonly property bool hasActionList: ((model.favoriteId != null)
                                           || (("hasActionList" in model) && (model.hasActionList == true)))

    Accessible.role: Accessible.MenuItem
    Accessible.name: model.display != undefined ? model.display : ""
    Accessible.description: model.description != undefined ? model.description : ""

    function iconNameOf(decoration) { // applications expose the icon as a plain name, while some other entries expose a QIcon
        if (typeof decoration === "string") return decoration
        return decoration?.toString().split('"')[1] ?? ""
    }

    function openActionMenu(x, y) {
        var actionList = hasActionList ? model.actionList : [];
        Tools.fillActionMenu(i18n, actionMenu, actionList, GridView.view.model.favoritesModel, model.favoriteId);
        actionMenu.visualParent = item;
        actionMenu.open(x, y);
    }

    function actionTriggered(actionId, actionArgument) {

        // We send the information about the name of the app that triggered the action, its description as well as the url for finding it (for restoring)
        var data = []
        data["name"] = model.display != undefined ? model.display : ""
        data["description"] = model.description != undefined ? model.description : ""
        data["url"] = model.url != undefined ? model.url : ""
        data["icon"] = item.icon !== "" ? item.icon : "unknown"

        Tools.triggerAction(kicker, GridView.view.model, model.index, actionId, actionArgument);

        return data
    }

    function showDelegateToolTip(show, now) {
        applicationButton.showDelegateToolTip(show, now)
    }

    ApplicationButton {
        id: applicationButton
        applicationName: model.display
        applicationIcon: model.decoration
        applicationDescription: model.description

        showBackground: Plasmoid.configuration.showLabelBackground
        backgroundOpacity: Plasmoid.configuration.labelTransparency
        maximumLineCountForName: Plasmoid.configuration.labelLines
        showLabel: parent.showLabel

        iconSize: item.iconSize

        anchors.centerIn: parent
        width: item.tileWidth
        height: item.tileHeight
    }

    Keys.onPressed: event => {
        if (event.key == Qt.Key_Menu && hasActionList) {
            event.accepted = true;
            openActionMenu(item);
        } else if ((event.key == Qt.Key_Enter || event.key == Qt.Key_Return)) {
            event.accepted = true;
            GridView.view.model.trigger(index, "", null);
            root.toggle();

        }
    }
}
