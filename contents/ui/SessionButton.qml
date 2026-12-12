import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.core as PlasmaCore

PlasmaComponents.Button {

    property string iconUrl
    property string actionName
    property bool showButtonTooltip

    signal triggered()

    flat: true
    icon.name: iconUrl
    icon.height: Kirigami.Units.iconSizes.large
    icon.width: Kirigami.Units.iconSizes.large
    Accessible.name: actionName

    PlasmaCore.ToolTipArea {
        id: toolTip
        mainText: actionName
        anchors.fill: parent
        active: showButtonTooltip
    }

    Connections {
        target: root
        function onVisibleChanged() {
            toolTip.hideToolTip()
        }
    }

    onClicked: {
        root.toggle() // make sure we hide this application prior to showing the fullscreen leave menu (or leave, this will depend on whether or not the user has set in its settings to skip the fullscreen leave menu)
        triggered()
    }
}
