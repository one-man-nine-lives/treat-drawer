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
import org.kde.plasma.plasmoid
import org.kde.plasma.private.kicker as Kicker

Kicker.DashboardWindow {

    id: root

    property int applicationButtonHeight: Plasmoid.configuration.applicationButtonHeight
    property int applicationButtonWidth: Plasmoid.configuration.applicationButtonWidth

    backgroundColor: "transparent"

    // whenever a key is pressed that is not "grabbed" by anything with focus by our application, the search field will react to it
    keyEventProxy: searchField

    property int columns: Math.floor(0.8 * Math.ceil(width / applicationButtonWidth))

    property int widthScreen:  columns * applicationButtonWidth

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

    // boolean value to know whether or not the user wants the menu to drop the user right into the favorites section instead of the "All applications" section on startup.
    property bool startOnFavorites: Plasmoid.configuration.startOnFavorites
    property int favoritesCategoryIndex: 1

    property bool customizeCategoriesSidebarSize: Plasmoid.configuration.customizeCategoriesButtonSize
    property int categoriesSidebarWidth: Plasmoid.configuration.categoriesButtonWidth

    property var hiddenApps: Plasmoid.configuration.hiddenApplicationsName

    function getCategoriesList() {
        if (!showCategories) return
        if (categoriesLoader.item) return categoriesLoader.item
    }

    onKeyEscapePressed: { // using escape for either closing the menu or stopping the search

        if (searchField.isSearchBarFocused) { // unfocus when escape key is pressed
            searchField.unfocus()
            appsGridLoader.item.changeCategory(appsGridLoader.allAppsIndex)
            appsGridLoader.item.highlightItemAt(0, 0)
            getCategoriesList()?.setCurrentIndex(0)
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

    onStartOnFavoritesChanged: {
        reset("startOnFavorites changed: " + startOnFavorites)
    }

    function reset(reason) { // return everything to the last known state
        log("Resetting... "+reason)

        if (favoritesLoader.active && favoritesLoader.state == Loader.Ready)
            favoritesLoader.item.currentIndex = -1 // don't highlight current item on the favorites grid
        if (appsGridLoader.state == Loader.Ready)
            appsGridLoader.item.resetAppsGrid()

        if (Plasmoid.configuration.showFavoritesCategory && showCategories && getCategoriesList().item)
            getCategoriesList().positionViewAtBeginning()

        if (startOnFavorites) {
            if (showCategories) {
                if (Plasmoid.configuration.showFavoritesCategory)
                    getCategoriesList().setCurrentIndex(favoritesCategoryIndex) // highlight "Favorites" category
                else
                    getCategoriesList().setCurrentIndex(-1)
            }
        } else {
            if (showCategories) {
                getCategoriesList().setCurrentIndex(0) // highlight first category on the list (always will be "All applications")
            }
        }
    }

    mainItem:

        MouseArea {

            id: mainItemRoot

            width: Screen.width
            height: Screen.height

            acceptedButtons: Qt.LeftButton | Qt.RightButton
            LayoutMirroring.enabled: Qt.application.layoutDirection == Qt.RightToLeft
            LayoutMirroring.childrenInherit: true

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
                    topMargin:    Kirigami.Units.largeSpacing * 2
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

            Row {

                id: appsGridPlusCategories
                layoutDirection: showCategories && showCategoriesOnTheRight ? Qt.RightToLeft : Qt.LeftToRight

                anchors {
                    top: searchField.bottom
                    bottom: sessionControlBarLoader.active ? sessionControlBarLoader.top : parent.bottom
                    topMargin: Kirigami.Units.largeSpacing
                    bottomMargin: Kirigami.Units.largeSpacing
                    right: parent.right
                    left: parent.left
                }

                Loader {
                    id: categoriesLoader
                    active: showCategories

                    height: parent.height
                    width: active * Math.ceil(categoriesSidebarWidth + Kirigami.Units.iconSizes.medium)

                    sourceComponent: CategoriesList {}
                    onLoaded: item.updateCategories()
                }

                Item {

                    id: appsGrid
                    height: parent.height
                    width: parent.width - categoriesLoader.width

                    Loader {

                        id: appsGridLoader

                        readonly property int allAppsIndex: rootModel.showRecentApps + rootModel.showRecentDocs
                        readonly property int startCategoryIndex: Plasmoid.configuration.startOnFavorites ? -1 : allAppsIndex
                        readonly property int availableHeight: parent.height - pageIndicatorLoader.usedHeight - favoritesLoader.usedHeight

                        height: Plasmoid.configuration.paginateGrid ? applicationButtonHeight * Math.floor(availableHeight / applicationButtonHeight) : availableHeight
                        width: applicationButtonWidth * Math.floor((parent.width - !Plasmoid.configuration.paginateGrid * 50) / applicationButtonWidth) // 50 is a little bit higher than the usual scrollbar width. We are implicitly making room for it with this expression (when we are using the scrollable version).

                        anchors {
                            top: parent.top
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
                                appsGridLoader.item.resetAppsGrid()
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
                    bottomMargin: active ? Kirigami.Units.iconSizes.smallMedium : 0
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
        kicker.reset.connect(function resetBecauseOfKicker() {
            if (appsGridLoader.state == Loader.Ready) {reset("Kicker reset")}
            else log("Won't reset (Component is loading and will reset once it is done loading)")
        });
        hiddenAppsListener.enabled = true // reduce first launch penalty by explicitly enabling the signal listener once the menu is finished loading

    }
}

