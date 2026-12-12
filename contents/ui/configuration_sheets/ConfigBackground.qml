import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import QtQuick.Dialogs
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

KCM.SimpleKCM {

    id: configBackground

    property alias cfg_isBackgroundImageSet: setBackgroundImageCheckbox.checked
    property alias cfg_backgroundImage: fileDialog.chosenPath

    property alias cfg_showLabelBackground: showBackgroundLabelCheckbox.checked
    property alias cfg_labelTransparency: labelAlphaValue.value

    property alias cfg_showCategoriesBackground: showBackgroundCategoriesCheckbox.checked
    property alias cfg_categoriesTransparency: categoriesListAlphaValue.value

    property alias cfg_showItemGridBackground: itemGridCheckbox.checked
    property alias cfg_itemGridTransparency: appsGridAlphaValue.value

    property alias cfg_showSessionControlBackground: sessionControlCheckbox.checked
    property alias cfg_sessionControlTransparency: sessionControlAlphaValue.value

    property alias cfg_blurRadius: radiusSpinbox.value

    property alias cfg_isBlurEnabled: menuBlurCheckbox.checked
    property alias cfg_isWallpaperBlurred: blurBackgroundRButton.checked


    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Heading {
            text: i18n("Background image")
        }

        RowLayout{

            Row{
                spacing: Kirigami.Units.smallSpacing

                CheckBox {
                    id: setBackgroundImageCheckbox
                    checked: false
                    text: i18n("Image background:")
                }

                TextField {
                    text: fileDialog.chosenPath
                    readOnly: true
                    visible: fileDialog.chosenPath != ''
                }

                Button {
                    id: imageButton
                    icon.name: "document-open-folder"
                    Accessible.name: i18n("Select image")
                    ToolTip.text: i18n("Select image")
                    ToolTip.visible: hovered
                    onClicked: fileDialog.open()
                }

                FileDialog {
                    id: fileDialog

                    property string chosenPath

                    title: i18n("Pick an image file")
                    nameFilters: [ "Image files (*.jpg *.png *.jpeg)", "All files (*)" ]
                    onAccepted: {
                        chosenPath = selectedFile.toString()
                    }
                }
            }
        }

        Kirigami.Heading {
            text: i18n("Opacity")
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            CheckBox{
                id: showBackgroundLabelCheckbox
                text: i18n("Add background to your applications' labels")
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Slider {
                id: labelAlphaValue
                enabled: showBackgroundLabelCheckbox.checked
            }

            Label {
                text: Math.floor(labelAlphaValue.value * 100) + "%"
                visible: showBackgroundLabelCheckbox.checked
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            visible: Plasmoid.configuration.showCategories
            CheckBox{
                id: showBackgroundCategoriesCheckbox
                text: i18n("Add background to your categories sidebar")
            }
        }

        RowLayout {
            Layout.fillWidth: true
            visible: Plasmoid.configuration.showCategories

            Slider {
                id: categoriesListAlphaValue
                enabled: showBackgroundCategoriesCheckbox.checked
            }

            Label {
                text: Math.floor(categoriesListAlphaValue.value * 100) + "%"
                visible: showBackgroundCategoriesCheckbox.checked
            }
        }

        CheckBox {
            id: itemGridCheckbox
            text: i18n("Add background to applications grid and favorites grid")
        }

        RowLayout {
            Layout.fillWidth: true

            Slider {
                id: appsGridAlphaValue
                enabled: itemGridCheckbox.checked
            }

            Label {
                text: Math.floor(appsGridAlphaValue.value * 100) + "%"
                visible: itemGridCheckbox.checked
            }
        }

        CheckBox {
            id: sessionControlCheckbox
            text: i18n("Add background to the session control bar")
            visible: Plasmoid.configuration.showSessionControlBar
        }

        RowLayout {
            visible: Plasmoid.configuration.showSessionControlBar
            Layout.fillWidth: true

            Slider {
                id: sessionControlAlphaValue
                enabled: sessionControlCheckbox.checked
            }

            Label {
                text: Math.floor(sessionControlAlphaValue.value * 100) + "%"
                visible: sessionControlCheckbox.checked
            }
        }

        Row {
            CheckBox { id: menuBlurCheckbox }
            Kirigami.Heading {
                text: i18n("Blur")
            }
        }

        Row {
            visible: menuBlurCheckbox.checked
            Label {
                text: i18n('Radius: ')
                PlasmaCore.ToolTipArea {
                    mainText: i18n('Influence of a pixel on its neighboring pixels')
                    subText: i18n('The higher, the bigger blur effect')
                    anchors.centerIn: parent
                    anchors.fill: parent
                }
            }

            SpinBox {
                id: radiusSpinbox
                from: 1
                to: 64
            }
        }

        GroupBox {
            visible: menuBlurCheckbox.checked
            Column {
                Label {
                    text: i18n('Apply blur...')
                }
                RadioButton {
                    id: blurItemsRButton
                    text: i18n('to the menu\'s items')
                    checked: true
                }
                RadioButton {
                    id: blurBackgroundRButton
                    text: i18n('to the wallpaper image')
                }
            }
        }

    }
}
