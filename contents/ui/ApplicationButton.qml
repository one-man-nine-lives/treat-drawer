import QtQuick
import org.kde.kirigami as Kirigami
import QtQuick.Controls

import org.kde.plasma.core as PlasmaCore

Column {
    property string applicationName
    property var applicationIcon
    property string applicationDescription

    property bool showBackground
    property real backgroundOpacity

    property int maximumLineCountForName

    property bool showLabel

    property int iconSize: 0 // 0: as big as the button allows

    bottomPadding: iconSize > 0 ? 2 * Kirigami.Units.smallSpacing : Kirigami.Units.largeSpacing
    topPadding: bottomPadding
    spacing: iconSize > 0 ? Kirigami.Units.smallSpacing : 0

    Kirigami.Icon {
        id: icon
        source: applicationIcon
        height: iconSize > 0 ? iconSize : parent.height - parent.topPadding - parent.bottomPadding - labelLoader.height * labelLoader.active
        roundToIconSize: iconSize === 0
        width: height
        anchors.horizontalCenter: parent.horizontalCenter
    }

    Loader {
        id: labelLoader
        active: showLabel
        height: active ? t_metrics.height * maximumLineCountForName : 0
        width: active ? parent.width - Kirigami.Units.largeSpacing : 0
        anchors.horizontalCenter: parent.horizontalCenter

        sourceComponent: Item {

            id: labelBoundary
            anchors.fill: parent

            Label {

                id: label
                visible: showLabel

                anchors.top: parent.top // one and two line names start at the same height
                width: parent.width

                horizontalAlignment: Text.AlignHCenter

                elide: Text.ElideRight
                wrapMode: Text.WordWrap
                maximumLineCount: maximumLineCountForName

                text: applicationName ?? ""
                padding: 0

                background: Rectangle {
                    z: -1
                    width: parent.contentWidth + Kirigami.Units.largeSpacing
                    height: parent.contentHeight + Kirigami.Units.smallSpacing
                    anchors.centerIn: parent
                    visible: showBackground
                    color: Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b,  backgroundOpacity)
                    radius: 4
                }

            }
        }

        TextMetrics { // tool get font's height so as to define rectangle's height
            id: t_metrics
            text: applicationName ?? ""
        }
    }

    PlasmaCore.ToolTipArea {
        id: delegateTooltip
        mainText: applicationName ?? ""
        subText: applicationDescription ?? ""
        //subText: model.url != undefined ? model.url : "" // debugging option for future stuff.
        interactive: false
    }

    function showDelegateToolTip(show, now) {
        if (showToolTips) {
            if (show) {
                delegateTooltip.showToolTip()
            } else {
                if (now) {
                    delegateTooltip.hideImmediately()
                } else {
                    delegateTooltip.hideToolTip()
                }
            }
        }
    }
}
