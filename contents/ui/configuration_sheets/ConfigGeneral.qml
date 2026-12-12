/***************************************************************************
 *   Copyright (C) 2014 by Eike Hein <hein@kde.org>                        *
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

KCM.SimpleKCM {
    id: configGeneral

    property string cfg_icon: Plasmoid.configuration.icon

    property alias cfg_favoritesIconSize: favoritesIconSize.value

    property alias cfg_favoritesInGrid: favoritesInGrid.checked
    property alias cfg_writeSomething: writeSomething.checked
    property alias cfg_greetingText: greetingText.text

    property alias cfg_opacitySet: opacitySetter.checked
    property alias cfg_alphaValue: alphaValue.value

    property alias cfg_clickToToggle: clickToToggle.checked

    property alias cfg_startCategory: startCategory.currentIndex

    property alias cfg_paginateGrid: paginateGrid.checked

    ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        Kirigami.Heading {
            text: i18n("Icons")
        }

        RowLayout {
            spacing: Kirigami.Units.smallSpacing

            Label {
                text: i18n("Icon:")
            }

            IconPicker {
                currentIcon: cfg_icon
                defaultIcon: "start-here-kde"
                onIconPicked: iconName => cfg_icon = iconName
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            CheckBox{
                id: favoritesInGrid
                text: i18n("Show favorite applications")
            }
        }

        RowLayout{
            Layout.fillWidth: true
            Label {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                text: i18n("Size of favorite icons")
            }
            SpinBox{
                id: favoritesIconSize
                from: 24
                to: 256
                stepSize: 4
            }
        }

        RowLayout {
            Layout.fillWidth: true
            CheckBox {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                id: writeSomething
                text: i18n("Write a greeting text")
            }
            TextField {
                id: greetingText
                enabled: writeSomething.checked
            }
        }

        CheckBox {
            Layout.fillWidth: true
            Layout.leftMargin: Kirigami.Units.smallSpacing
            id: paginateGrid
            text: i18n("Paginate the applications grid")
        }

        RowLayout {
            Layout.fillWidth: true

            CheckBox {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                id: opacitySetter
                text: i18n("Select the menu's opacity")
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Slider {
                id: alphaValue
                enabled: opacitySetter.checked
            }

            Label {
                id: alphaValueText
                text: Math.floor(alphaValue.value * 100) + "%"
                visible: opacitySetter.checked
            }
        }

        Kirigami.Heading {
            text: i18n("Behavior")
        }

        RowLayout {

            Layout.fillWidth: true

            CheckBox {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                id: clickToToggle
                text: i18n("Hide the menu by clicking in an empty region")
            }
        }

        Kirigami.Heading {
            text: i18n("Startup")
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                Layout.leftMargin: Kirigami.Units.smallSpacing
                text: i18n("Start the menu on:")
            }
            ComboBox {
                id: startCategory
                model: [i18n("All Applications"), i18n("Favorites"), i18n("Recent Files"), i18n("Recent Applications")]
            }
        }

    }

}
