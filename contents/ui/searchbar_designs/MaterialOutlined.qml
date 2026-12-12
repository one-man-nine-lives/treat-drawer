import QtQuick
import org.kde.kirigami as Kirigami

import org.kde.plasma.components as PlasmaComponents

// user information is called by using this
import org.kde.coreaddons as KCoreAddons

Rectangle { // (CONCEPT) Inspired on https://material.io/components/text-fields

    height: parentHeight
    color: Qt.rgba(Kirigami.Theme.backgroundColor.r,Kirigami.Theme.backgroundColor.g,Kirigami.Theme.backgroundColor.b,searchBarOpacity)

    readonly property real linesWidth: Math.floor(Kirigami.Units.smallSpacing / 2)

    width: t_metrics.width + Math.ceil(1.25 * Kirigami.Units.largeSpacing)

    TextMetrics { // this elements allows us to read the width of the user's input text
        id: t_metrics
        text: writeSomething ? greetingText : "Howdy, " + kuser.loginName + "! Type to start searching..."
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2 // account for the arbitrary font size chosen in the parent object.
    }

    anchors.bottom: parent.top

    Rectangle { // South line
        id: southLine
        height: linesWidth
        width: parent.width

        anchors.top: parent.bottom
    }

    Rectangle { // West line
        id: westLine
        height: parent.height
        width: linesWidth

        anchors.left: parent.left
    }

    Rectangle { // East line
        id: eastLine
        height: parent.height
        width: linesWidth

        anchors.right: parent.right
    }

    Rectangle {
        id: northLeftLine
        height: linesWidth
        width: Kirigami.Units.largeSpacing

        anchors {
            bottom: parent.top
            left: parent.left
        }
    }

    Rectangle { // North line (right side)
        id: northRightLine
        height: linesWidth
        width: isSearchBarFocused ? parent.width - (upperSideMetrics.width * 1.085 + northLeftLine.width) : parent.width

        anchors {
            bottom: parent.top
            right: parent.right
        }

        Behavior on width { SmoothedAnimation  {duration: 100} }
    }

    PlasmaComponents.Label {
        id: textOnFocus
        text: writeSomething ? greetingText : "Howdy, " + kuser.loginName + "! Type to start searching..."

        font.pointSize: isSearchBarFocused ? Kirigami.Theme.defaultFont.pointSize : Kirigami.Theme.defaultFont.pointSize * 2 // account for the arbitrary font size chosen in the parent object.
        anchors.leftMargin: upperSideMetrics.width * 0.0275

        Behavior on font.pointSize {
            NumberAnimation {
                duration: 150
                easing.type: Easing.InQuad
            }
        }


    }

    states: [
        State {
            name: "focused"
            when: isSearchBarFocused
            AnchorChanges {
                target: textOnFocus
                anchors.left: northLeftLine.right
                anchors.verticalCenter: northLeftLine.verticalCenter
            }
        },
        State {
            name: "not focused"
            when: !isSearchBarFocused
            AnchorChanges {
                target: textOnFocus
                anchors.verticalCenter: parent.verticalCenter
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    ]

    transitions: Transition { AnchorAnimation { duration: 80 } }

    TextMetrics {
        id: upperSideMetrics
        text: writeSomething ? greetingText : "Howdy, " + kuser.loginName + "! Type to start searching..."
        font.pointSize: Kirigami.Theme.defaultFont.pointSize
    }

    Connections {

        target: parent

        function onIsSearchBarFocusedChanged() { // this function avoids to have 5 bindings for just swapping a color

            const color = isSearchBarFocused ? Qt.rgba(Kirigami.Theme.focusColor.r,Kirigami.Theme.focusColor.g,Kirigami.Theme.focusColor.b, 1) : Qt.rgba(Kirigami.Theme.highlightColor.r,Kirigami.Theme.highlightColor.g,Kirigami.Theme.highlightColor.b, 1)

            northLeftLine.color  = color
            northRightLine.color = color
            westLine.color       = color
            eastLine.color       = color
            southLine.color      = color
        }

        Component.onCompleted: onIsSearchBarFocusedChanged()
    }

    KCoreAddons.KUser { // this is needed for the greeting message (saying hello whatever the user name is)
        id: kuser
    }

    // Send visual info to the SearchBar so as to customize it
    function getPlaceHolderText() {
        return ""
    }

    function getHorizontalAlignment() {
        return TextInput.AlignHCenter
    }
}
