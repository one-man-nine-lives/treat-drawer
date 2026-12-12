import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import ".."

KCM.SimpleKCM {
    id: configCategory

    property alias cfg_categoriesText: categoriesShowTextCheckbox.checked
    property alias cfg_categoriesIcon: categoriesShowIconCheckbox.checked
    property alias cfg_categoriesIconAndText: categoriesShowTextAndIconCheckbox.checked

    property alias cfg_showCategoriesTooltip: categoriesTooltip.checked

    property alias cfg_showCategories: showCategories.checked

    property alias cfg_showCategoriesOnTheRight: categoriesOnTheRight.checked

    property alias cfg_customizeCategoriesFontSize: customizeCategoriesFontSizeCheckbox.checked
    property alias cfg_categoriesFontSize: categoriesFontSizeSpinbox.value

    property alias cfg_customizeCategoriesButtonSize: customizeCategoriesSize.checked
    property alias cfg_categoriesButtonHeight: myCategoryTemplate.height
    property alias cfg_categoriesButtonWidth: myCategoryTemplate.width

    property alias cfg_showFavoritesCategory: showFavoritesCategory.checked
    property alias cfg_showRecentFilesCategory: showRecentFilesCategory.checked
    property alias cfg_showRecentAppsCategory: showRecentAppsCategory.checked

    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing
        CheckBox {
            id: showCategories
            text: i18n("Show the categories sidebar")
        }

        Kirigami.Heading {
            text: i18n("Appearance")
            visible: showCategories.checked
        }

        CheckBox {
            id: categoriesOnTheRight
            visible: showCategories.checked
            text: i18n("Show the categories sidebar at the right side of the menu")
        }

        GroupBox {

            visible: showCategories.checked

            Column {
                RadioButton {
                    id: categoriesShowTextCheckbox
                    text: i18n("Show categories' names only")
                }

                RadioButton {
                    id: categoriesShowIconCheckbox
                    text: i18n("Show categories' icons only")
                }

                RadioButton {
                    id: categoriesShowTextAndIconCheckbox
                    text: i18n("Show categories' icons and names")
                    checked: true
                }
            }
        }

        Row {
            visible: showCategories.checked && (categoriesShowTextCheckbox.checked || categoriesShowTextAndIconCheckbox.checked)

            CheckBox {
                id: customizeCategoriesFontSizeCheckbox
                text: i18n("Customize categories' font size")
            }

            SpinBox {
                id: categoriesFontSizeSpinbox
                from: 4
                to: 128
                stepSize: 1
                enabled: customizeCategoriesFontSizeCheckbox.checked
            }
        }

        CheckBox {
            id: customizeCategoriesSize
            text: i18n("Customize categories' size")
            visible: showCategories.checked
        }

        Item { // artificial spacer
            implicitHeight: Kirigami.Units.smallSpacing * 2
        }

        Item { // the template is resized freely by its handles, so keep it out of the layout
            implicitWidth: myCategoryTemplate.width
            implicitHeight: myCategoryTemplate.height
            visible: showCategories.checked && customizeCategoriesSize.checked

            CategoryButton {
                id: myCategoryTemplate
                readonly property int rulersSize: Kirigami.Units.iconSizes.small

                categoryName: "I am a category. Customize my size"

                customizeCategoriesFontSize: customizeCategoriesFontSizeCheckbox.checked
                categoriesFontSize: categoriesFontSizeSpinbox.value

                buttonHeight: Plasmoid.configuration.categoriesButtonHeight
                buttonWidth: Plasmoid.configuration.categoriesButtonWidth
                visible: showCategories.checked && customizeCategoriesSize.checked

                showCategoriesIcon: categoriesShowIconCheckbox.checked
                showCategoriesText: categoriesShowTextCheckbox.checked
                showCategoriesIconAndText: categoriesShowTextAndIconCheckbox.checked
                showCategoriesOnTheRight: categoriesOnTheRight.checked

                showCategoriesTooltip: categoriesTooltip.checked

                Rectangle {
                    width: parent.rulersSize
                    height: parent.rulersSize
                    radius: parent.rulersSize
                    color: Kirigami.Theme.highlightColor
                    anchors.horizontalCenter: parent.right
                    anchors.verticalCenter: parent.verticalCenter

                    MouseArea {
                        readonly property int minimumWidth: Kirigami.Units.iconSizes.huge
                        anchors.fill: parent
                        drag { target: parent; axis: Drag.XAxis }
                        onMouseXChanged: {
                            if (drag.active && validWidthRequested(mouseX)) {
                                myCategoryTemplate.width = myCategoryTemplate.width + mouseX
                            }
                        }

                        function validWidthRequested(variation) {
                            return myCategoryTemplate.width + variation >= minimumWidth
                        }
                    }
                }

                Rectangle {
                    width:  parent.rulersSize
                    height: parent.rulersSize
                    radius: parent.rulersSize
                    color: Kirigami.Theme.highlightColor
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.verticalCenter: parent.bottom

                    MouseArea {
                        readonly property int minimumHeight: Kirigami.Units.iconSizes.smallMedium
                        anchors.fill: parent
                        drag { target: parent; axis: Drag.YAxis }
                        onMouseYChanged: {
                            if (drag.active && validHeightRequested(mouseY)) {
                                myCategoryTemplate.height = myCategoryTemplate.height + mouseY
                            }
                        }

                        function validHeightRequested(variation) {
                            return myCategoryTemplate.height + variation >= minimumHeight
                        }
                    }
                }

                Rectangle {
                    anchors.fill: parent
                    color: "transparent"
                    radius: Kirigami.Units.smallSpacing
                    border.color: Kirigami.Theme.highlightColor
                    border.width: Math.floor(Kirigami.Units.smallSpacing / 2)
                }

                Component.onCompleted: {
                    setSourceIcon("emblem-favorite")
                }
            }
        }

        Item { // artificial spacer
            implicitHeight: Kirigami.Units.smallSpacing * 2
        }

        Kirigami.Heading {
            text: i18n("Behavior")
            visible: showCategories.checked
        }

        CheckBox {
            visible: showCategories.checked
            id: categoriesTooltip
            text: i18n("Show tooltip on hover")
        }

        Kirigami.Heading {
            text: i18n("Extra categories")
            visible: showCategories.checked
        }

        Column {
            visible: showCategories.checked

            CheckBox {
                id: showFavoritesCategory
                text: i18n("Show Favorites")
            }

            CheckBox {
                id: showRecentFilesCategory
                text: i18n("Show Recent Files")
            }

            CheckBox {
                id: showRecentAppsCategory
                text: i18n("Show Recent Applications")
            }
        }
    }
}
