import QtQuick
import QtQuick.Controls.Basic as Basic
import org.kde.coreaddons as KCoreAddons
import org.kde.kirigami as Kirigami

Basic.TextField { //searchbar

    id: searchBar

    // Properties inherited from parent object to customize the TextField
        // Whether or not the user wants to set a custom greeting text
    required property bool writeSomething
    required property string greetingText
        // Which design to load
    required property string searchBarDesign
        // Property used by certain designs where its background's transparency can be tweaked
    required property real searchBarOpacity

    // Properties to consult from outside the scope of this element
        // The width it needs
    readonly property int usedSpace: designChooser.active ? designChooser.width : parent.width
    readonly property bool isSearchBarFocused: activeFocus || text != ""

    // we expose this property to be able to run much more powerful tests involving the designs the loader can load
    readonly property Loader design: designChooser

    // The text shown before typing. "{name}" in a custom text becomes the user name
    readonly property string greeting: writeSomething ? greetingText.replace(/\{name\}/g, kuser.loginName)
        : i18n("Howdy, %1! Type to start searching…", kuser.loginName)

    KCoreAddons.KUser { // this is needed for the greeting message (saying hello whatever the user name is)
        id: kuser
    }

    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 2

    // Qt hides the placeholder of centered text as soon as the field has the focus, so it is drawn here instead
    readonly property string hint: (designChooser.active && designChooser.status == Loader.Ready) ? designChooser.item.getPlaceHolderText() : greeting

    horizontalAlignment: (designChooser.active && designChooser.status == Loader.Ready) ? designChooser.item.getHorizontalAlignment() : TextInput.AlignHCenter

    color: Kirigami.Theme.textColor
    placeholderTextColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.8)
    selectionColor: Kirigami.Theme.highlightColor
    selectedTextColor: Kirigami.Theme.highlightedTextColor

    Text {
        anchors.fill: parent
        visible: searchBar.text === "" && searchBar.preeditText === ""
        text: searchBar.hint
        font: searchBar.font
        color: searchBar.placeholderTextColor
        horizontalAlignment: searchBar.horizontalAlignment
        verticalAlignment: Text.AlignVCenter
    }

    cursorDelegate: Rectangle { // no cursor in the middle of that text
        id: cursor
        width: 2
        color: searchBar.color
        visible: searchBar.cursorVisible && (searchBar.text !== "" || searchBar.hint === "")

        SequentialAnimation on opacity {
            running: cursor.visible
            loops: Animation.Infinite
            PropertyAction { value: 1 }
            PauseAnimation { duration: 500 }
            PropertyAction { value: 0 }
            PauseAnimation { duration: 500 }
        }
    }

    background: Item {} // the actual background is drawn by the chosen design

    Loader {
        id: designChooser

        readonly property int parentHeight: parent.height // propagate this property so that each and every design can make use of it (without explicitly assigning a value to the Loader element because it will affect loaded elements' dimensions.)
        property alias parentText: searchBar.text // we want parentText to be exactly the same as the search bar's text. I am using this property alias because some search bar designs make use of it for their buttons & functionality (such as clearing the query text).
        readonly property bool isSearchBarFocused: parent.isSearchBarFocused

        z: -1 // draw everything under the parent
        active: searchBarDesign != ""
        anchors {
            horizontalCenter: parent.horizontalCenter
            top: parent.bottom
        }
        source: searchBarDesign

        function toggleFocus() { // This function is called to request toggling focus from certain search bar designs (say, those featuring a button to collapse the search bar)
            parent.focus = !parent.focus
            parentText = ""
        }
    }
    function toggleFocus() { // this allows to clear the text within the config module
        designChooser.toggleFocus()
    }

    function unfocus() {
        focus = false
        designChooser.parentText = ""
    }
}
