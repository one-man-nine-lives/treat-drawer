import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid
import ".."

KCM.SimpleKCM {
    id: configSidebar

    property alias cfg_writeSomething: customGreeting.checked
    property alias cfg_greetingText: greetingField.text

    property alias cfg_configureOpacity: opacitySetter.checked
    property alias cfg_searchBarOpacity: alphaValue.value

    property alias cfg_searchBarDesign: designChooser.chosenDesignSheetPath

    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing
        Kirigami.Heading {
            text: i18n("Choose a design")
        }

        GroupBox {
            id: designChooser

            property string chosenDesignSheetPath: Plasmoid.configuration.searchBarDesign

            ColumnLayout {
                RadioButton {
                    id: designNull
                    text: i18n("No design")
                    checked: Plasmoid.configuration.searchBarDesign == ""

                    onCheckedChanged: {
                        if (checked)
                            designChooser.chosenDesignSheetPath = ""
                    }
                }

                RadioButton {
                    id: designUnderline
                    text: i18n("Underlining")
                    checked: Plasmoid.configuration.searchBarDesign == "searchbar_designs/Underlining.qml"

                    onCheckedChanged: {
                        if (checked)
                            designChooser.chosenDesignSheetPath = "searchbar_designs/Underlining.qml"
                    }
                }

                RadioButton {
                    id: designFullyFledged
                    text: i18n("Fully-fledged")
                    checked: Plasmoid.configuration.searchBarDesign == "searchbar_designs/FullyFledged.qml"
                    onCheckedChanged: {
                        if (checked)
                            designChooser.chosenDesignSheetPath = "searchbar_designs/FullyFledged.qml"
                    }
                }

                RadioButton {
                    id: designMaterial
                    text: i18n("Material")
                    checked: Plasmoid.configuration.searchBarDesign == "searchbar_designs/MaterialOutlined.qml"
                    onCheckedChanged: {
                        if (checked)
                            designChooser.chosenDesignSheetPath = "searchbar_designs/MaterialOutlined.qml"
                    }
                }

                RadioButton {
                    id: designModernComfy
                    text: i18n("Modern comfy")
                    checked: Plasmoid.configuration.searchBarDesign == "searchbar_designs/ModernComfy.qml"
                    onCheckedChanged: {
                        if (checked)
                            designChooser.chosenDesignSheetPath = "searchbar_designs/ModernComfy.qml"
                    }
                }

            }
        }


        Kirigami.Heading {
            Layout.topMargin: Kirigami.Units.largeSpacing
            text: i18n("Text")
        }

        CheckBox {
            id: customGreeting
            text: i18n("Use my own text")
            onToggled: {
                if (checked && greetingField.text === "") // start from the standard text, ready to be trimmed
                    greetingField.text = i18n("Howdy, %1! Type to start searching…", "{name}")
            }
        }

        TextField {
            id: greetingField
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 25
            enabled: customGreeting.checked
            Accessible.name: i18n("Search bar text")
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
            text: i18n("{name} becomes your user name. Leave it empty to show no text.")
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing
            Layout.bottomMargin: Kirigami.Units.mediumSpacing
            Kirigami.Heading {
                Layout.alignment: Qt.AlignLeft
                text: i18n("Testing ground")
            }
        }


        SearchBar {

            id: testSearchBar
            Layout.fillWidth: true
            writeSomething:  customGreeting.checked
            greetingText:    greetingField.text
            searchBarDesign: designChooser.chosenDesignSheetPath
            searchBarOpacity: alphaValue.value
        }

        Button {
            text: i18n("Restore search bar")
            icon.name: "edit-clear-all"
            enabled: testSearchBar.focus

            Layout.topMargin: Kirigami.Units.mediumSpacing

            onClicked: testSearchBar.unfocus()
        }

        Kirigami.Heading {
            Layout.fillWidth: true
            Layout.topMargin: Kirigami.Units.largeSpacing
            text: i18n("Configure the design")
            visible: !designNull.checked
        }


        CheckBox {
            Layout.fillWidth: true
            id: opacitySetter
            text: i18n("Select the search bar's opacity")
            visible: !designNull.checked
        }

        RowLayout {
            visible: !designNull.checked
            Layout.fillWidth: true

            Slider {
                id: alphaValue
                visible: opacitySetter.checked
                enabled: opacitySetter.checked
            }

            Label {
                id: alphaValueText
                text: Math.floor(alphaValue.value * 100) + "%"
                visible: opacitySetter.checked
            }
        }
    }
}
