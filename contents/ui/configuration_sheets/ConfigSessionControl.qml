import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configSessionControl

    property alias cfg_showSessionControlBar: showSessionControlBar.checked
    property alias cfg_showSessionControlTooltips: showTooltips.checked

    property alias cfg_showCloseButton: showCloseButton.checked
    property alias cfg_sessionButtonSize: sessionButtonSize.value

    ColumnLayout {
        Kirigami.Heading {
            text: i18n("Behavior")
        }
        CheckBox {
            Layout.fillWidth: true
            id: showSessionControlBar
            text: i18n("Show the session control bar")
        }
        CheckBox {
            Layout.fillWidth: true
            id: showTooltips
            visible: showSessionControlBar.checked
            text: i18n("Show tooltips on each session control button")
        }
        CheckBox {
            Layout.fillWidth: true
            id: showCloseButton
            visible: showSessionControlBar.checked
            text: i18n("Show a button to close the menu")
        }
        RowLayout {
            visible: showSessionControlBar.checked
            Label {
                text: i18n("Size of the icons")
            }
            SpinBox {
                id: sessionButtonSize
                from: 16
                to: 128
                stepSize: 4
            }
        }
    }
}
