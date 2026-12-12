import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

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

    property alias cfg_categoriesCollapsed: categoriesCollapsed.checked
    property alias cfg_categoriesButtonWidth: categoriesWidth.value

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
            id: categoriesCollapsed
            visible: showCategories.checked
            text: i18n("Collapse the sidebar to its icons")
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

        Row {
            visible: showCategories.checked
            spacing: Kirigami.Units.smallSpacing * 2

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: i18n("Width of the sidebar when it is not collapsed")
            }

            SpinBox {
                id: categoriesWidth
                from: 100
                to: 600
                stepSize: 10
            }
        }

        Kirigami.Heading {
            text: i18n("Behavior")
            visible: showCategories.checked
        }

        CheckBox {
            visible: showCategories.checked
            id: categoriesTooltip
            text: i18n("Show the full name on hover when it is cut off")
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
