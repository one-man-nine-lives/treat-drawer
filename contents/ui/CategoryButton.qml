// it won't work with any lower version (silent error)
import QtQuick
import org.kde.kirigami as Kirigami

// for using the button itself
import org.kde.plasma.components as PlasmaComponents

// for using RowLayout
import QtQuick.Layouts


Item {

    id: containerForCategory

    // appsGridModelKey is communicated to the applications grid to change the currently shown category. It's an index that may correspond to rootModel's index or may not (for example, when we want to show recent apps, recent docs or favorites).
    property int appsGridModelKey
    required property string categoryName

    // font size related properties
    required property bool customizeCategoriesFontSize
    property int categoriesFontSize

    // button size related properties
    required property int buttonHeight
    required property int buttonWidth
    required property int iconSize
    required property int iconMargin

    // design related properties
    required property bool showCategoriesIcon
    required property bool showCategoriesText
    required property bool showCategoriesIconAndText
    required property bool showCategoriesOnTheRight

    // behavior related properties
    required property bool showCategoriesTooltip

    // properties related to the list with the rest of the buttons
    property int categoriesListCurrentIndex
    property int indexInCategoriesList

    property bool shown: true // "visible" is also false while the whole menu is hidden
    visible: shown
    height: shown ? buttonHeight : 0
    width:  buttonWidth

    opacity: categoriesListCurrentIndex == indexInCategoriesList || mouseArea.containsMouse ? 1 : 0.4

    signal changeCategoryRequested(int appsGridModelKey, int indexInCategoriesList)

    Row {

        id: rowLayout

        anchors {
            fill: parent
            leftMargin: iconMargin
            rightMargin: iconMargin
        }

        layoutDirection: showCategoriesOnTheRight ? Qt.RightToLeft : Qt.LeftToRight

        spacing: Kirigami.Units.largeSpacing

        // center the icon when it is alone
        leftPadding: categoryTextId.visible ? 0 : Math.max(0, (width - categoryIconId.width) / 2)
        rightPadding: leftPadding

        Kirigami.Icon {
            id: categoryIconId
            height: iconSize
            width: iconSize
            roundToIconSize: false
            visible: showCategoriesIcon || showCategoriesIconAndText
            anchors.verticalCenter: parent.verticalCenter
        }

        PlasmaComponents.Label { // label showing the category name
            id: categoryTextId
            text: categoryName
            verticalAlignment: Text.AlignVCenter

            // Using font sizes that are consistent with plasma
            font.pointSize: customizeCategoriesFontSize ? categoriesFontSize : Kirigami.Theme.defaultFont.pointSize * 1.2
            minimumPointSize: containerForCategory.height

            visible: showCategoriesText || showCategoriesIconAndText
            height: parent.height
            width: parent.width - (categoryIconId.visible ? categoryIconId.width + parent.spacing : 0)
            horizontalAlignment: showCategoriesOnTheRight && categoryIconId.visible ? Text.AlignRight : Text.AlignLeft
            anchors.verticalCenter: parent.verticalCenter
            fontSizeMode: Text.VerticalFit

            // collapsing text when needed
            elide: Text.ElideRight
            wrapMode: Text.NoWrap
        }


    }

    PlasmaComponents.ToolTip { // the category's name, beside the list so that it never covers another category
        id: toolTip
        readonly property bool active: showCategoriesIcon || (categoryTextId.truncated && showCategoriesTooltip) // a lone icon always needs its name
        x: showCategoriesOnTheRight ? -width - Kirigami.Units.smallSpacing : parent.width + Kirigami.Units.smallSpacing
        y: (parent.height - height) / 2
        text: categoryName
        delay: Kirigami.Units.shortDuration
        visible: active && mouseArea.containsMouse
    }

    MouseArea { // I am using this MouseArea to recreate how a button would behave (just using Buttons didn't entirely work the way I intended.)
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        onClicked: changeCategoryRequested(appsGridModelKey, indexInCategoriesList)
    }

    function setSourceIcon(source) {
        categoryIconId.source = source
    }

    // Debugging functions

    function isTooltipActive() {
        return toolTip.active
    }

    function isIconVisible() {
        return categoryIconId.visible
    }

    function isTextVisible() {
        return categoryTextId.visible
    }

    function getLayoutDirection() {
        return rowLayout.layoutDirection
    }
}
