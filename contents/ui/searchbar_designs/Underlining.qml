import QtQuick
import org.kde.kirigami as Kirigami

Rectangle { // (CONCEPT) line under search field. This should be loaded on demand by the Loader QML type.

    height: Math.floor(Kirigami.Units.smallSpacing / 2)
    width: (t_metrics.width > 0) ? t_metrics.width + 4 * Kirigami.Units.largeSpacing : Kirigami.Units.largeSpacing // if the user has written something, then make this rectangle surround it. If the user has not written anything, leave some room for the design to "breathe".
    anchors.top: parent.bottom
    color: isSearchBarFocused ? Kirigami.Theme.focusColor : Kirigami.Theme.highlightColor

    Rectangle {
        height: parentHeight
        anchors.bottom: parent.top
        radius: 2
        width: parent.width
        color: Qt.rgba(Kirigami.Theme.backgroundColor.r,Kirigami.Theme.backgroundColor.g,Kirigami.Theme.backgroundColor.b,searchBarOpacity)
    }

    TextMetrics { // dummy metrics to help keep the height of the search bar
        id: dummyMetrics
        text: 'Dummy text'
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2 // account for the arbitrary font size chosen in the parent object.
    }


    TextMetrics { // this elements allows us to read the width of the user's input text
        id: t_metrics
        text: parentText !== "" ? parentText : greeting // keep the room of the greeting until something is typed
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2 // account for the arbitrary font size chosen in the parent object.
    }


    Behavior on width { SmoothedAnimation {velocity: 2500; easing.type: Easing.OutQuad} } // setting both duration and velocity helps when the user cancels out his search and the greeting text is too long for the velocity to catch up in a good fashion.

    // Send visual info to the SearchBar so as to customize it
    function getPlaceHolderText() {
        return greeting
    }

    function getHorizontalAlignment() {
        return TextInput.AlignHCenter
    }
}
