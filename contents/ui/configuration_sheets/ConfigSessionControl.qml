import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configSessionControl

    property alias cfg_showSessionControlBar: showSessionControlBar.checked
    property alias cfg_showSessionControlTooltips: showTooltips.checked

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
    }
}
