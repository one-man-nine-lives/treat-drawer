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

    bottomPadding: Kirigami.Units.largeSpacing
    topPadding: Kirigami.Units.largeSpacing

    Kirigami.Icon {
        id: icon
        source: applicationIcon
        height: parent.height - parent.topPadding - parent.bottomPadding - labelLoader.height * labelLoader.active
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

                anchors.centerIn: parent
                anchors.leftMargin:     Kirigami.Units.smallSpacing/2
                anchors.rightMargin:    Kirigami.Units.smallSpacing/2
                anchors.bottomMargin:   Kirigami.Units.smallSpacing/3
                width: parent.width

                horizontalAlignment: Text.AlignHCenter

                elide: Text.ElideRight
                wrapMode: Text.WordWrap
                maximumLineCount: maximumLineCountForName

                text: applicationName ?? ""
                padding: Kirigami.Units.smallSpacing * 2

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
