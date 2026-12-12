/*
 * IconPicker taken from Redshift Control applet by Martin Kotelnik:
 * https://github.com/kotelnik/plasma-applet-redshift-control
 *
 * Copyright 2015  Martin Kotelnik <clearmartin@seznam.cz>
 *
 * This program is free software; you can redistribute it and/or
 * modify it under the terms of the GNU General Public License as
 * published by the Free Software Foundation; either version 2 of
 * the License, or (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http: //www.gnu.org/licenses/>.
 */
import QtQuick
import QtQuick.Controls
import org.kde.iconthemes as KIconThemes
import org.kde.kirigami as Kirigami

Button {
    id: iconButton

    property string currentIcon
    property string defaultIcon

    signal iconPicked(string iconName)

    implicitWidth: Kirigami.Units.iconSizes.large + Kirigami.Units.smallSpacing * 2
    implicitHeight: implicitWidth

    Accessible.name: i18n("Icon")

    KIconThemes.IconDialog {
        id: iconDialog
        onIconNameChanged: iconName => {
            if (iconName !== "") iconButton.iconPicked(iconName)
        }
    }

    Kirigami.Icon {
        anchors.centerIn: parent
        width: Kirigami.Units.iconSizes.medium
        height: width
        source: iconButton.currentIcon === "treat-drawer" ? Qt.resolvedUrl("../../icons/treat-drawer.svg") : iconButton.currentIcon
    }

    onClicked: iconMenu.open()

    Menu {
        id: iconMenu
        y: iconButton.height

        MenuItem {
            text: i18nc("@item:inmenu Open icon chooser dialog", "Choose…")
            icon.name: "document-open-folder"
            onTriggered: iconDialog.open()
        }
        MenuItem {
            text: i18nc("@item:inmenu Reset icon to default", "Clear Icon")
            icon.name: "edit-clear"
            onTriggered: iconButton.iconPicked(iconButton.defaultIcon)
        }
    }
}
