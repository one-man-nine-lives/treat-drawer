import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: configApplication

    property alias cfg_gridRows: gridRows.value
    property alias cfg_applicationSpacing: applicationSpacing.value
    property alias cfg_labelLines: labelLines.value
    property alias cfg_tooltipsInGrid: tooltipsInGrid.checked

    Kirigami.FormLayout {

        SpinBox {
            id: gridRows
            Kirigami.FormData.label: i18n("Rows of applications:")
            from: 3
            to: 10
        }

        Label {
            Layout.fillWidth: true
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.8
            text: i18n("The sidebar shows %1 categories next to them. Icons are sized to fit.", 2 * gridRows.value)
        }

        SpinBox {
            id: applicationSpacing
            Kirigami.FormData.label: i18n("Space between columns:")
            from: 0
            to: 200
            stepSize: 4
        }

        SpinBox {
            id: labelLines
            Kirigami.FormData.label: i18n("Number of lines in labels:")
            from: 1
            to: 3
        }

        CheckBox {
            id: tooltipsInGrid
            text: i18n("Show tooltips when hovering on an application")
        }
    }
}
