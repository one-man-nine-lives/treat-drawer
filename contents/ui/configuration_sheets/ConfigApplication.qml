import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import ".."

KCM.SimpleKCM {
    id: configApplication

    property alias cfg_applicationButtonHeight: applicationButton.height
    property alias cfg_applicationButtonWidth: applicationButton.width
    property alias cfg_labelLines: labelLines.value

    property alias cfg_tooltipsInGrid: tooltipsInGrid.checked

    readonly property int rulersSize: Kirigami.Units.iconSizes.small

    Item {
        implicitHeight: applicationButton.height + options.implicitHeight + Kirigami.Units.gridUnit * 2

        Rectangle { // line around the app
            anchors.fill: applicationButton
            color: "transparent"
            radius: Kirigami.Units.smallSpacing
            border.color: Kirigami.Theme.highlightColor
            border.width: Math.floor(Kirigami.Units.smallSpacing / 2)
        }

        Rectangle { // handle for resizing
            width:  configApplication.rulersSize
            height: configApplication.rulersSize
            radius: configApplication.rulersSize
            color: Kirigami.Theme.highlightColor
            anchors.horizontalCenter: applicationButton.horizontalCenter
            anchors.verticalCenter: applicationButton.bottom

            MouseArea {
                readonly property int minimumHeight: 24
                anchors.fill: parent
                drag { target: parent; axis: Drag.YAxis }
                onMouseYChanged: {
                    if (drag.active && validHeightRequested(mouseY)) {
                        applicationButton.height = applicationButton.height + mouseY
                    }
                }

                function validHeightRequested(variation) {
                    return applicationButton.height + variation >= minimumHeight
                }
            }
        }

        Rectangle { // handle for resizing
            width: configApplication.rulersSize
            height: configApplication.rulersSize
            radius: configApplication.rulersSize
            color: Kirigami.Theme.highlightColor
            anchors.horizontalCenter: applicationButton.right
            anchors.verticalCenter: applicationButton.verticalCenter

            MouseArea {
                readonly property int minimumWidth: 24
                anchors.fill: parent
                drag { target: parent; axis: Drag.XAxis }
                onMouseXChanged: {
                    if (drag.active && validWidthRequested(mouseX)) {
                        applicationButton.width = applicationButton.width + mouseX
                    }
                }

                function validWidthRequested(variation) {
                    return applicationButton.width + variation >= minimumWidth
                }
            }
        }

        ApplicationButton {
            id: applicationButton
            applicationName: "An application with a really long name"
            applicationIcon: "emblem-favorite"
            applicationDescription: "The application's description"

            showBackground: true
            backgroundOpacity: Plasmoid.configuration.labelTransparency
            maximumLineCountForName: labelLines.value
            showLabel: true

            height: Plasmoid.configuration.applicationButtonHeight
            width: Plasmoid.configuration.applicationButtonWidth

            anchors {
                horizontalCenter: parent.horizontalCenter
                topMargin: Kirigami.Units.smallSpacing * 2
            }
        }

        Column {
            id: options

            spacing: Kirigami.Units.smallSpacing
            anchors {
                top: applicationButton.bottom
                horizontalCenter: parent.horizontalCenter
                topMargin: Kirigami.Units.smallSpacing * 2
            }

            Row {

                spacing: Kirigami.Units.smallSpacing * 2

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: i18n("Number of lines in labels")
                }

                SpinBox {
                    id: labelLines
                    from: 1
                    to: 3
                    stepSize: 1
                }
            }

            CheckBox {
                id: tooltipsInGrid
                text: i18n("Show tooltips when hovering on an application")
            }
        }
    }
}
