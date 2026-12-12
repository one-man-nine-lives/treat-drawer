
/***************************************************************************
 *   Copyright (C) 2022 by Hector Iglesias <heqromancer@gmail.com>         *
 *                                                                         *
 *   This program is free software; you can redistribute it and/or modify  *
 *   it under the terms of the GNU General Public License as published by  *
 *   the Free Software Foundation; either version 2 of the License, or     *
 *   (at your option) any later version.                                   *
 *                                                                         *
 *   This program is distributed in the hope that it will be useful,       *
 *   but WITHOUT ANY WARRANTY; without even the implied warranty of        *
 *   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the         *
 *   GNU General Public License for more details.                          *
 *                                                                         *
 *   You should have received a copy of the GNU General Public License     *
 *   along with this program; if not, write to the                         *
 *   Free Software Foundation, Inc.,                                       *
 *   51 Franklin Street, Fifth Floor, Boston, MA  02110-1301  USA .        *
 ***************************************************************************/

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasmoid

KCM.AbstractKCM {

    id: configGeneral





    ColumnLayout {

        anchors.fill: parent

        ColumnLayout {

            Layout.fillHeight: true
            Layout.fillWidth: true

            Kirigami.InlineMessage {
                type: Kirigami.MessageType.Positive
                visible: !moduleUnavailableMessage.visible && Plasmoid.configuration.hiddenApplications.length == 0
                Layout.fillWidth: true
                text: i18n("Hide some applications at the dashboard to manage them from this module.")
            }

            Kirigami.InlineMessage { // This will only show for versions of this menu prior to this implementation.
                id: moduleUnavailableMessage
                type: Kirigami.MessageType.Error
                visible: Plasmoid.configuration.hiddenApplications.length != Plasmoid.configuration.hiddenApplicationsName.length
                Layout.fillWidth: true
                text: i18n("Module not available. Please delete the hidden applications list to manage the apps you hide from now on.")
                actions: [
                    Kirigami.Action {
                        icon.name: "edit-clear-history"
                        text: i18n("Clear hidden apps list")
                        onTriggered: { // Clear everything to start anew




                            Plasmoid.configuration.hiddenApplications              = []
                            Plasmoid.configuration.hiddenApplicationsName          = []
                            Plasmoid.configuration.hiddenApplicationsDescription   = []
                            Plasmoid.configuration.hiddenApplicationsUrl           = []
                            Plasmoid.configuration.hiddenApplicationsIcon          = []

                            hiddenAppsView.loadHiddenApps()
                        }
                    }
                ]
            }


            property int hiddenAppsLength: Plasmoid.configuration.hiddenApplicationsIcon.length // the last modified array is the icons array. Making usage of JavaScript code being executed line by line, by waiting for the last element to be modified we ensure the rest of them will be available.

            onHiddenAppsLengthChanged: {
                hiddenAppsView.loadHiddenApps()
            }

            ListView {
                id: hiddenAppsView

                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.topMargin: Kirigami.Units.iconSizes.small
                spacing: Kirigami.Units.iconSizes.small

                model: ListModel {
                    id: hiddenApplicationsModel
                }

                delegate: Rectangle {

                    id: hiddenAppsRectangle

                    property string name: hiddenAppsName
                    property string description: hiddenAppsDescription
                    property string icon: hiddenAppsIcon
                    property int indexInList: hiddenAppsIndex

                    color: Kirigami.Theme.alternateBackgroundColor
                    border.color: Kirigami.Theme.focusColor
                    height: Kirigami.Units.iconSizes.huge + 2 * Kirigami.Units.iconSizes.small
                    width: ListView.view.width

                    RowLayout {

                        id: hiddenAppsRow
                        anchors.fill: parent

                        Kirigami.Icon {
                            id: hiddenAppIconId
                            source: icon
                            Layout.preferredWidth: Kirigami.Units.iconSizes.huge
                            Layout.preferredHeight: Kirigami.Units.iconSizes.huge
                            Layout.leftMargin: Kirigami.Units.iconSizes.small
                        }

                        ColumnLayout {

                            id: columnWithText
                            Layout.fillHeight: true
                            Layout.fillWidth: true
                            Layout.leftMargin: Kirigami.Units.iconSizes.small
                            Layout.rightMargin: Kirigami.Units.iconSizes.small

                            Kirigami.Heading {
                                level: 1
                                text: name
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.topMargin: Kirigami.Units.iconSizes.small
                                Layout.bottomMargin: Kirigami.Units.iconSizes.small
                            }

                            Kirigami.Separator {
                                Layout.fillWidth: true
                            }

                            Label {
                                Layout.fillHeight: true
                                Layout.fillWidth: true
                                Layout.topMargin: Kirigami.Units.iconSizes.small
                                Layout.bottomMargin: Kirigami.Units.iconSizes.small
                                wrapMode: Text.WordWrap
                                elide: Text.ElideRight
                                text: description
                            }
                        }

                        Button {
                            id: confirmAccept
                            Layout.rightMargin: Kirigami.Units.iconSizes.small
                            visible: false
                            text: i18n("Confirm")
                            icon.name: "dialog-apply"
                            onClicked: {

                                var indexInAppsArray = Plasmoid.configuration.hiddenApplications.length - indexInList - 1



                                var newHiddenApps               = Plasmoid.configuration.hiddenApplications.slice()
                                var newHiddenAppsName           = Plasmoid.configuration.hiddenApplicationsName.slice()
                                var newHiddenAppsDescription    = Plasmoid.configuration.hiddenApplicationsDescription.slice()
                                var newHiddenAppsUrl            = Plasmoid.configuration.hiddenApplicationsUrl.slice()
                                var newHiddenAppsIcon           = Plasmoid.configuration.hiddenApplicationsIcon.slice()

                                newHiddenApps           .splice(indexInAppsArray, 1)
                                newHiddenAppsName       .splice(indexInAppsArray, 1)
                                newHiddenAppsDescription.splice(indexInAppsArray, 1)
                                newHiddenAppsUrl        .splice(indexInAppsArray, 1)
                                newHiddenAppsIcon       .splice(indexInAppsArray, 1)

                                Plasmoid.configuration.hiddenApplications               = newHiddenApps
                                Plasmoid.configuration.hiddenApplicationsName           = newHiddenAppsName
                                Plasmoid.configuration.hiddenApplicationsDescription    = newHiddenAppsDescription
                                Plasmoid.configuration.hiddenApplicationsUrl            = newHiddenAppsUrl
                                Plasmoid.configuration.hiddenApplicationsIcon           = newHiddenAppsIcon




                                hiddenAppsView.loadHiddenApps()

                            }
                        }

                        Button {
                            id: confirmCancel
                            Layout.rightMargin: Kirigami.Units.iconSizes.small
                            text: i18n("Cancel")
                            visible: false
                            icon.name: "dialog-cancel"
                            onClicked: {
                                confirmAccept.visible = false
                                confirmCancel.visible = false
                                restoreApp.visible = true
                            }
                        }

                        Button {
                            id: restoreApp
                            Layout.rightMargin: Kirigami.Units.iconSizes.small

                            text: i18n("Restore")
                            onClicked: {
                                confirmAccept.visible = true
                                confirmCancel.visible = true
                                restoreApp.visible = false
                            }
                        }

                    }


                }

                function loadHiddenApps() {
                    if (moduleUnavailableMessage.visible) return;
                    hiddenApplicationsModel.clear()

                    for (var i = 0; i < Plasmoid.configuration.hiddenApplicationsName.length; i++) {

                        var name        = Plasmoid.configuration.hiddenApplicationsName[i]
                        var description = Plasmoid.configuration.hiddenApplicationsDescription[i]
                        var icon        = Plasmoid.configuration.hiddenApplicationsIcon[i] == "undefined" ? "unknown" : Plasmoid.configuration.hiddenApplicationsIcon[i]
                        var index       = Plasmoid.configuration.hiddenApplicationsName.length - i - 1

                        hiddenApplicationsModel.insert(0, {"hiddenAppsName": name, "hiddenAppsDescription": description, "hiddenAppsIcon": icon, "hiddenAppsIndex": index})
                    }



                }
            }


        }

        Button {
            Layout.alignment: Qt.AlignHCenter
            visible: Plasmoid.configuration.hiddenApplications.length != 0
            text: i18n("Clear hidden apps list")
            icon.name: "edit-clear-history"

            onClicked: {





                Plasmoid.configuration.hiddenApplications           = []
                Plasmoid.configuration.hiddenApplicationsName       = []
                Plasmoid.configuration.hiddenApplicationsDescription= []
                Plasmoid.configuration.hiddenApplicationsUrl        = []
                Plasmoid.configuration.hiddenApplicationsIcon       = []

                hiddenApplicationsModel.clear()

            }
        }
    }

    Component.onCompleted: {
        hiddenAppsView.loadHiddenApps()
    }
}
