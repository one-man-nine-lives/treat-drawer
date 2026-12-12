import QtQuick
import org.kde.kirigami as Kirigami

Item { // (CONCEPT) Fully-fledged Gnome-like design.

    height: parentHeight
    width: (t_metrics.width > 0) ? t_metrics.width + 4 * Kirigami.Units.largeSpacing : Math.ceil(Kirigami.Units.largeSpacing * 2) // if the user has written something, then make this rectangle surround it. If the user has not written anything, leave some room for the design to "breathe".
    anchors.bottom: parent.top

    TextMetrics { // this elements allows us to read the width of the user's input text
        id: t_metrics
        text: parentText !== "" ? parentText : greeting // keep the room of the greeting until something is typed
        font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2 // account for the arbitrary font size chosen in the parent object.
    }

    Kirigami.Icon {
        source: "search"
        height: Math.floor(4 * parent.height / 5)
        width: Math.floor(4 * parent.height / 5)

        anchors {
            right: parent.left
            verticalCenter: parent.verticalCenter
        }
    }

    Rectangle { // border around text + search icon
        z: -1 // set this element under the parent element
        height: parent.height
        width: parent.height + parent.width + Kirigami.Units.smallSpacing/2
        radius: 40

        border.color: isSearchBarFocused ? Kirigami.Theme.focusColor : Kirigami.Theme.highlightColor
        border.width: Math.floor(Kirigami.Units.smallSpacing/2)
        color: Qt.rgba(Kirigami.Theme.backgroundColor.r,Kirigami.Theme.backgroundColor.g,Kirigami.Theme.backgroundColor.b, searchBarOpacity)

        anchors.right: parent.right
    }

    Behavior on width { SmoothedAnimation {velocity: 2500; easing.type: Easing.OutQuad} } // velocity makes it fast. Easing makes it smooth when there is a lot of variation on the text's length for some reason.

    // Send visual info to the SearchBar so as to customize it
    function getPlaceHolderText() {
        return greeting
    }

    function getHorizontalAlignment() {
        return TextInput.AlignHCenter
    }

}
