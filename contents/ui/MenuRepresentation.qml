/***************************************************************************
 *   Copyright (C) 2014 by Weng Xuetian <wengxt@gmail.com>                 *
 *   Copyright (C) 2013-2017 by Eike Hein <hein@kde.org>                   *
 *   Copyright (C) 2021-2022 by Hector Iglesias <heqromancer@gmail.com>    *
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
import QtQuick.Window
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

Kicker.DashboardWindow {

    id: root

    // Everything in the middle of the screen is measured in rows. A row of applications is as tall as two categories,
    // and an application icon is twice as big as a category icon, so both lists start, end and scroll in step.
    readonly property int gridRows: Math.max(1, Plasmoid.configuration.gridRows)
    readonly property int categoryRowHeight: Math.floor(listsArea.listHeight / (2 * gridRows))
    readonly property int rowHeight: 2 * categoryRowHeight
    readonly property int labelHeight: Plasmoid.configuration.labelLines * Math.ceil(labelMetrics.height)
    readonly property int categoryIconSize: Math.max(8, Math.floor(Math.min(rowHeight * 0.44, rowHeight - labelHeight - 5 * Kirigami.Units.smallSpacing) / 2))
    readonly property int applicationIconSize: 2 * categoryIconSize

    // an application and its highlight, centered in a cell that also holds the space around it
    readonly property int tileWidth: Math.max(applicationIconSize * 1.4, Kirigami.Units.gridUnit * 7)
    readonly property int tileHeight: Math.min(rowHeight, applicationIconSize + labelHeight + 5 * Kirigami.Units.smallSpacing)
    readonly property int firstScreenCount: gridRows * appsGridLoader.columns
    readonly property int applicationSpacing: Plasmoid.configuration.applicationSpacing

    // distance from the edges of the screen to the search bar above and the session buttons below
    readonly property int edgeMargin: Math.round(Kirigami.Units.gridUnit * 1.5)

    backgroundColor: "transparent"

    // whenever a key is pressed that is not "grabbed" by anything with focus by our application, the search field will react to it
    keyEventProxy: searchField

    // this property is exposed because it will determine the behavior of the grid - whenever we are searching, we will have only a grid dedicated to it. However, when we aren't, we may have two (if favorites support is enabled). It also determines which model we feed to the applications grid.
    property bool searching: searchField.text != ""
    property string searchText: searchField.text

    // we will only show a grid dedicated towards favorites when the user tells us to do so and we have at least an application checked as favorite
    property bool showFavoritesInGrid: Plasmoid.configuration.favoritesInGrid && globalFavorites.count > 0

    property bool showCategories: Plasmoid.configuration.showCategories

    property real alphaValue: Plasmoid.configuration.opacitySet ? Plasmoid.configuration.alphaValue : 0.8

    // boolean values to manage how to show categories in their corresponding sidebar
    property bool showCategoriesIcon: Plasmoid.configuration.categoriesIcon
    property bool showCategoriesText: Plasmoid.configuration.categoriesText
    property bool showCategoriesIconAndText: Plasmoid.configuration.categoriesIconAndText

    property bool showCategoriesTooltip: Plasmoid.configuration.showCategoriesTooltip

    property bool showCategoriesOnTheRight: Plasmoid.configuration.showCategoriesOnTheRight

    // Categories are identified by a key: -1 favorites, -2 recent files, -3 recent applications, anything else is a row of rootModel
    readonly property int allAppsKey: rootModel.showRecentApps + rootModel.showRecentDocs
    readonly property int startCategory: [allAppsKey, -1, -2, -3][Plasmoid.configuration.startCategory] ?? allAppsKey
    property int currentCategory: allAppsKey // the category shown in the grid and highlighted in the sidebar

    readonly property bool categoriesCollapsed: Plasmoid.configuration.categoriesCollapsed // only the icons are shown
    readonly property int categoryIconMargin: Math.round(Kirigami.Units.largeSpacing * 1.5) // around the icon, so that it stays in place when collapsing
    property int categoriesSidebarWidth: categoriesCollapsed ? categoryIconSize + 2 * categoryIconMargin
        : Math.max(Plasmoid.configuration.categoriesButtonWidth, categoryIconSize + 2 * categoryIconMargin)

    property var hiddenApps: Plasmoid.configuration.hiddenApplicationsName

    function getCategoriesList() {
        if (!showCategories) return
        if (categoriesLoader.item) return categoriesLoader.item
    }

    onKeyEscapePressed: { // using escape for either closing the menu or stopping the search

        if (searchField.isSearchBarFocused) { // unfocus when escape key is pressed
            searchField.unfocus()
            selectCategory(startCategory)
        } else {
            root.toggle()
        }
    }

    onSearchingChanged: {
        if (!searching)
            reset("searchingChanged")
    }

    onSearchTextChanged: {
        if (searchField.text != "") {
            appsGridLoader.item.updateQuery(searchField.text)
            appsGridLoader.item.showSearchResults()
        } else {
            appsGridLoader.item.resetAppsGrid()
        }
    }

    onVisibleChanged: {
        if (visible) {
            animationSearch.start() // start fancy animation
            appsGridLoader.item.resetAppsGrid()
        }
        else { // only perform heavy calculations to return to last known state when menu is exited
            searchField.unfocus()
            reset("visibleChanged -> false")
        }
    }

    onStartCategoryChanged: reset("startCategory changed: " + startCategory)

    function reset(reason) { // return everything to the last known state
        log("Resetting... "+reason)

        if (favoritesLoader.item)
            favoritesLoader.item.currentIndex = -1 // don't highlight current item on the favorites grid

        currentCategory = startCategory
        getCategoriesList()?.positionViewAtBeginning()
    }

    function selectCategory(key) {
        currentCategory = key
        appsGridLoader.item.changeCategory(key)
        appsGridLoader.item.highlightItemAt(0, 0)
    }

    function reloadCategory() { // the models behind the grid are replaced when rootModel refreshes (screen rotated, application installed or hidden...)
        if (!appsGridLoader.item || searching) return
        if (currentCategory > allAppsKey && !rootModel.modelForRow(currentCategory))
            currentCategory = startCategory
        appsGridLoader.item.changeCategory(currentCategory)
    }

    mainItem:

        MouseArea {

            id: mainItemRoot

            width: Screen.width
            height: Screen.height

            acceptedButtons: Qt.LeftButton | Qt.RightButton
            LayoutMirroring.enabled: Qt.application.layoutDirection == Qt.RightToLeft
            LayoutMirroring.childrenInherit: true

            FontMetrics {
                id: labelMetrics
                font: Kirigami.Theme.defaultFont
            }

            Shortcut {
                sequences: ["Ctrl+Down", "Ctrl+PgDown"]
                onActivated: getCategoriesList()?.stepCategory(1)
            }

            Shortcut {
                sequences: ["Ctrl+Up", "Ctrl+PgUp"]
                onActivated: getCategoriesList()?.stepCategory(-1)
            }

            ScaleAnimator{
                id: animationSearch
                from: 1.1
                to: 1
                target: mainItemRoot
            }

            onClicked: {
                // when clicked inside this area and outside the applications grid or any cool buttons, register it as if the user wanted to get out of the menu
                if (Plasmoid.configuration.clickToToggle)
                    root.toggle();
            }

            Image {
                id: backgroundImageLoader
                readonly property bool blurEnabled: visible && status == Image.Ready && Plasmoid.configuration.isBlurEnabled
                visible: Plasmoid.configuration.isBackgroundImageSet
                anchors.fill: parent;
                source: Plasmoid.configuration.backgroundImage
                fillMode: Image.PreserveAspectCrop;
            }

            Rectangle{
                visible: !Plasmoid.configuration.isBackgroundImageSet || backgroundImageLoader.status != Image.Ready
                anchors.fill: parent
                color:Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b,  alphaValue)
            }

            SearchBar {

                id: searchField
                z: 1 // show above the blur effect

                writeSomething:  Plasmoid.configuration.writeSomething
                greetingText:    Plasmoid.configuration.greetingText
                searchBarDesign: Plasmoid.configuration.searchBarDesign
                searchBarOpacity:Plasmoid.configuration.searchBarOpacity

                anchors {
                    top: parent.top
                    topMargin: root.edgeMargin
                    horizontalCenter: parent.horizontalCenter
                }

                width: Math.min(parent.width, searchField.usedSpace)

                Keys.onPressed: event => {
                    if (event.key == Qt.Key_Down || event.key == Qt.Key_Right) {
                        event.accepted = true
                        appsGridLoader.item.highlightItemAt(0, 0)
                    } else if (event.key == Qt.Key_Return || event.key == Qt.Key_Enter) {
                        event.accepted = true
                        appsGridLoader.item.triggerFirstEntry()
                    }
                }
            }

            PlasmaComponents.ToolButton { // collapses the categories to their icons, or brings their names back
                id: collapseButton

                visible: showCategories
                width: Kirigami.Units.iconSizes.medium + 2 * Kirigami.Units.smallSpacing
                height: width
                z: 1

                // in line with the search bar, and right above the category icons
                anchors.verticalCenter: searchField.verticalCenter
                x: listsArea.iconColumnCenter - width / 2

                icon.name: "application-menu"
                icon.width: Kirigami.Units.iconSizes.smallMedium
                icon.height: Kirigami.Units.iconSizes.smallMedium
                opacity: hovered ? 1 : 0.6
                text: categoriesCollapsed ? i18n("Show category names") : i18n("Show only category icons")
                display: PlasmaComponents.AbstractButton.IconOnly
                focusPolicy: Qt.NoFocus // typing must keep going to the search bar

                PlasmaComponents.ToolTip {
                    x: showCategoriesOnTheRight ? -width - Kirigami.Units.smallSpacing : parent.width + Kirigami.Units.smallSpacing
                    y: (parent.height - height) / 2
                    text: collapseButton.text
                    visible: collapseButton.hovered
                    delay: Kirigami.Units.toolTipDelay
                }

                onClicked: Plasmoid.configuration.categoriesCollapsed = !categoriesCollapsed
            }

            // Wallpaper blur
            BlurredRegion {
                active: backgroundImageLoader.blurEnabled && Plasmoid.configuration.isWallpaperBlurred
                wallpaper: backgroundImageLoader
                target: mainItemRoot
            }

            // Items blur
            Repeater {
                model: [appsGridLoader, categoriesLoader, favoritesLoader, sessionControlBarLoader]

                BlurredRegion {
                    required property var modelData
                    active: backgroundImageLoader.blurEnabled && !Plasmoid.configuration.isWallpaperBlurred && modelData.active
                    wallpaper: backgroundImageLoader
                    target: modelData
                }
            }

            Item { // the applications and the categories, side by side

                id: listsArea

                readonly property int scrollBarRoom: Kirigami.Units.gridUnit * 1.5
                readonly property int sidebarSpace: showCategories ? categoriesSidebarWidth + scrollBarRoom : 0
                readonly property bool sidebarOnTheRight: showCategoriesOnTheRight

                // height left for the two lists, and what is left over after dividing it in rows
                readonly property int listHeight: height - pageIndicatorLoader.usedHeight - favoritesLoader.usedHeight
                readonly property int remainder: Math.max(0, listHeight - root.gridRows * root.rowHeight)

                // where the category icons are, for the button above them
                readonly property real iconColumnCenter: {
                    const fromEdge = root.categoryIconMargin + root.categoryIconSize / 2
                    return sidebarOnTheRight ? categoriesLoader.x + categoriesSidebarWidth - fromEdge : categoriesLoader.x + fromEdge
                }

                anchors {
                    top: searchField.bottom
                    bottom: sessionControlBarLoader.active ? sessionControlBarLoader.top : parent.bottom
                    topMargin: Kirigami.Units.gridUnit
                    bottomMargin: Kirigami.Units.gridUnit
                    right: parent.right
                    left: parent.left
                }

                Loader {
                    id: categoriesLoader
                    active: showCategories

                    x: listsArea.sidebarOnTheRight ? parent.width - width : 0
                    y: appsGridLoader.y
                    height: appsGridLoader.height
                    width: listsArea.sidebarSpace

                    sourceComponent: CategoriesList {}
                    onLoaded: item.updateCategories()
                }

                Item {

                    id: appsGrid
                    x: listsArea.sidebarOnTheRight ? 0 : listsArea.sidebarSpace
                    height: parent.height
                    width: parent.width - listsArea.sidebarSpace

                    Loader {

                        id: appsGridLoader

                        readonly property int allAppsIndex: root.allAppsKey

                        // as many columns as fit, sharing the whole width; the same margin on both sides keeps them centered
                        readonly property int availableWidth: Math.max(1, parent.width - 2 * listsArea.scrollBarRoom)
                        readonly property int columns: Math.max(1, Math.floor(availableWidth / (root.tileWidth + root.applicationSpacing)))
                        readonly property int columnWidth: Math.floor(availableWidth / columns)

                        height: root.gridRows * root.rowHeight
                        width: columns * columnWidth

                        anchors {
                            top: parent.top
                            topMargin: Math.floor(listsArea.remainder / 2)
                            horizontalCenter: parent.horizontalCenter
                        }

                        onLoaded: {
                            appsGridLoader.item.updateQuery("k")
                            appsGridLoader.item.showSearchResults()
                            reset('appsGridLoader -> onLoaded')
                            if (!Plasmoid.configuration.paginateGrid)
                                rootModel.pageSize = -1 // this automatically triggers a reset on Kicker. Allows ApplicationsGrid.qml to properly work on first launch.
                        }

                        Component.onCompleted: {
                            source = Qt.binding(function() {return Plasmoid.configuration.paginateGrid ? "PaginatedApplicationsGrid.qml" : "ApplicationsGrid.qml"}) // load the component only after knowing the screen real estate we will have
                        }

                        Connections {
                            id: hiddenAppsListener
                            target: root
                            enabled: false
                            function onHiddenAppsChanged() {
                                rootModel.refresh()
                            }
                        }

                    }

                    Loader { // dots to show the current page and the amount of pages.
                        id: pageIndicatorLoader
                        active: Plasmoid.configuration.paginateGrid

                        readonly property int usedHeight: (height + anchors.topMargin) * active

                        anchors {
                            top: appsGridLoader.bottom
                            topMargin: Kirigami.Units.smallSpacing * active
                            horizontalCenter: parent.horizontalCenter
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: mouse => mouse.accepted = true // prevent the menu from closing by misclicking in the space between the delegates
                        }

                        sourceComponent: PageIndicator {

                            id: currentPageIndicator

                            visible: !searching && count != 1

                            count: appsGridLoader.item.pageCount
                            currentIndex: appsGridLoader.item.currentIndex

                            delegate: Rectangle {

                                color: Kirigami.Theme.textColor
                                border.color: index === currentPageIndicator.currentIndex ? Kirigami.Theme.focusColor : Kirigami.Theme.highlightColor
                                border.width: Math.floor(0.7 * Kirigami.Units.smallSpacing)
                                opacity: index === currentPageIndicator.currentIndex ? 0.75 : (indicatorMouseArea.containsMouse ? 0.5 : 0.35)
                                height: index === currentPageIndicator.currentIndex ? Kirigami.Units.iconSizes.medium : Kirigami.Units.iconSizes.smallMedium
                                width:  height
                                radius: height / 2
                                anchors.verticalCenter: parent.verticalCenter // align all indicators

                                Behavior on width { SmoothedAnimation {velocity: 12; easing.type: Easing.OutQuad} }

                                MouseArea {
                                    id: indicatorMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: { appsGridLoader.item.changePage(index) } // send to the apps grid the order to change page
                                }

                            }
                        }
                    }

                    Loader { // we can get away with not setting this boys' width because the loaded item will give such info
                        id: favoritesLoader
                        active: showFavoritesInGrid

                        readonly property int usedHeight: (height + anchors.topMargin) * active
                        readonly property int parentWidth: parent.width

                        anchors {
                            topMargin: Kirigami.Units.mediumSpacing * active
                            bottom: parent.bottom
                            horizontalCenter: parent.horizontalCenter
                        }

                        height: Plasmoid.configuration.favoritesIconSize

                        sourceComponent: ScrollableItemGridView {
                            id: favoritesGridView
                            model: globalFavorites
                            cellWidth: Plasmoid.configuration.favoritesIconSize
                            cellHeight: Plasmoid.configuration.favoritesIconSize
                            showLabels: false
                            dragEnabled: true
                            width: Math.min(cellWidth * Math.floor(parentWidth / cellWidth), cellWidth * globalFavorites.count)
                            height: cellHeight
                            anchors.horizontalCenter: parent.horizontalCenter
                            isFlowVertical: false

                            onKeyNavUp: {
                                currentIndex = -1
                                appsGridLoader.item.highlightItemAt(0,0)
                            }
                        }
                    }
                }
            }

            Loader {
                id: sessionControlBarLoader
                visible: Plasmoid.configuration.showSessionControlBar
                active: Plasmoid.configuration.showSessionControlBar
                sourceComponent: SessionControlBar {
                    showButtonTooltips: Plasmoid.configuration.showSessionControlTooltips
                }
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: active ? root.edgeMargin : 0
                }

                Rectangle {
                    z: -1 // draw this element under the ItemGridView
                    height: parent.height
                    width: parent.width
                    color:Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b,  Plasmoid.configuration.showSessionControlBackground * Plasmoid.configuration.sessionControlTransparency)
                    border.color: Qt.rgba(Kirigami.Theme.highlightColor.r,Kirigami.Theme.highlightColor.g,Kirigami.Theme.highlightColor.b,Plasmoid.configuration.showSessionControlBackground * Plasmoid.configuration.sessionControlTransparency)
                    border.width: Math.floor(Kirigami.Units.smallSpacing/2)
                    radius: Kirigami.Units.smallSpacing
                }
            }
        }

    Component.onCompleted: {
        // Dummy query to preload runner model
        log('MenuRepresentation.qml onCompleted')
        kicker.reset.connect(reloadCategory)
        hiddenAppsListener.enabled = true // reduce first launch penalty by explicitly enabling the signal listener once the menu is finished loading

    }
}

