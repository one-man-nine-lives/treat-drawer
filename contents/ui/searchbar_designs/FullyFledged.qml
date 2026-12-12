import QtQuick
import org.kde.kirigami as Kirigami


// user information is called by using this
import org.kde.coreaddons as KCoreAddons

Item { // (CONCEPT) Fully-fledged Gnome-like design.

    height: parentHeight
    width: (t_metrics.width > 0) ? t_metrics.width + Math.ceil(Kirigami.Units.largeSpacing * 2) : Math.ceil(Kirigami.Units.largeSpacing * 2) // if the user has written something, then make this rectangle surround it. If the user has not written anything, leave some room for the design to "breathe".
    anchors.bottom: parent.top

    TextMetrics { // this elements allows us to read the width of the user's input text
        id: t_metrics
        text: isSearchBarFocused ? parentText : placeholderText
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

    // this is needed for the greeting message (saying hello whatever the user name is)
    KCoreAddons.KUser { id: kuser }

    Behavior on width { SmoothedAnimation {velocity: 2500; easing.type: Easing.OutQuad} } // velocity makes it fast. Easing makes it smooth when there is a lot of variation on the text's length for some reason.

    // Send visual info to the SearchBar so as to customize it
    function getPlaceHolderText() {
        return writeSomething ? greetingText : "Howdy, " + kuser.loginName + "! Type to start searching..."
    }

    function getHorizontalAlignment() {
        return TextInput.AlignHCenter
    }

}
