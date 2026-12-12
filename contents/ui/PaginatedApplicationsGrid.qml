import QtQuick
import org.kde.kirigami as Kirigami

// for using RowLayout
import QtQuick.Layouts

import org.kde.plasma.plasmoid


import QtQuick.Window


// for vanilla scrollview
import QtQuick.Controls

Item {

    property int pageCount
    readonly property int currentIndex: appsSwipeview.currentIndex
    readonly property int numberOfColumns: appsGridLoader.columns
    readonly property int numberOfRows: root.gridRows

    id: itemGrid

    anchors.fill: parent

    // Given that the dimensions of the apps grid is calculated right after the menu is launched (because that's how Layouts work), we have to communicate that the grid needs to be updated (if it needs to). The right way to do it -I believe- is to listen for whether or not the number of rows/columns of the app grid are to be updated. Thus, we save up calling this function too many times.
    onNumberOfRowsChanged: {
        rootModel.pageSize = numberOfColumns * numberOfRows // only communicate updated pageSize to avoid resetting the entire menu (not thoroughly tested, but less processor heavy nonethelesss)
    }
    onNumberOfColumnsChanged: {
        rootModel.pageSize = numberOfColumns * numberOfRows // only communicate updated pageSize to avoid resetting the entire menu (not thoroughly tested, but less processor heavy nonetheless)
    }

    function calculateNumberOfPages(categoryIndex, isFavoritePage) {
        pageCount = 1
        if (isFavoritePage || categoryIndex < allAppsIndex) { // the favorites category, as well as the recent files/apps, are set to have only one page as per the KDE's built-in model's design
            return pageCount
        }

        if (categoryIndex == allAppsIndex)
            pageCount = rootModel.modelForRow(categoryIndex).rowCount() - 1
        else
            pageCount = rootModel.modelForRow(categoryIndex).rowCount()

        appsSwipeview.interactive = true
        return pageCount

    }

    function resetAppsGrid() {

        rootModel.pageSize = numberOfColumns * numberOfRows
        appsSwipeview.interactive = true

        changeCategory(root.startCategory)
        highlightItemAt(0,0) // preemptively focus first item
    }

    function changeCategory(appsGridModelKey) { // this function receives the "change category!" order from the category buttons and translates the index from said button into an order the paginated applications grid can understand.
        var categoryIndexToDoStuffWith
        var isCategoryFavorites = false
        switch (appsGridModelKey) {
            case -1: { // Favorites are hard-tagged as index -1
                categoryIndexToDoStuffWith = allAppsIndex
                isCategoryFavorites = true
                break
            }
            case -2: { // Recent documents are hard-tagged as index -2
                categoryIndexToDoStuffWith = 1
                break
            }
            case -3: { // Recent Applications are hard-tagged as index -3
                categoryIndexToDoStuffWith = 0
                break
            }
            default: { // Generic category or All applications
                categoryIndexToDoStuffWith = appsGridModelKey
            }
        }

        calculateNumberOfPages(categoryIndexToDoStuffWith, isCategoryFavorites)
        appsGridPagesRepeater.model = pageCount
        appsSwipeview.updateGridModel(categoryIndexToDoStuffWith, isCategoryFavorites)
    }

    // Functions to call from our search bar to manage this grid.
    function showSearchResults() {
        calculateNumberOfPages(-1, true) // HACK - search results is only a page like favorites is
        appsGridPagesRepeater.model = pageCount
        appsSwipeview.changeToSearchModel()
        appsSwipeview.interactive = false
    }

    function updateQuery(text) {
        runnerModel.query = text
    }

    function highlightItemAt(row, column) {
        appsSwipeview.tryActivateItemAt(row, column)
    }

    function triggerFirstEntry() {
        appsSwipeview.triggerFirstEntry()
    }

    function changePage(pageNumber) {
        log("Change page from"+ appsSwipeview.currentIndex+ "to"+pageNumber)
        appsSwipeview.setCurrentIndex(pageNumber)
        log(appsSwipeview.currentIndex)
    }

    WheelHandler { // switch pages with the mouse wheel or the touchpad
        property real travelled: 0
        target: null
        orientation: Qt.Vertical
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            travelled += Math.abs(event.angleDelta.y) >= Math.abs(event.angleDelta.x) ? event.angleDelta.y : event.angleDelta.x
            if (Math.abs(travelled) < 120) return
            if (travelled < 0) appsSwipeview.incrementCurrentIndex()
            else appsSwipeview.decrementCurrentIndex()
            travelled = 0
        }
    }

    SwipeView {

        id: appsSwipeview

        signal updateGridModel(int myCategoryIndex, bool isFavorite)
        signal changeToSearchModel()
        signal tryActivateItemAt(int row, int column)
        signal triggerFirstEntry()

        anchors.fill: parent
        clip: true
        spacing: Kirigami.Units.largeSpacing * 5

        Repeater {

            id: appsGridPagesRepeater
            model: pageCount

            ItemGridView {

                id: appsGridPage

                // Filling every page at once would keep the menu from showing up for seconds. The current page is
                // filled right away, the ones next to it a moment later, and the others when they get close.
                property var pageModel: null
                property bool filled: false
                readonly property int distance: Math.abs(index - appsSwipeview.currentIndex)
                model: filled ? pageModel : null

                function show(newModel) {
                    filled = distance === 0
                    pageModel = newModel
                }

                onDistanceChanged: if (distance === 0) filled = true

                Timer {
                    interval: 300
                    running: root.visible && !appsGridPage.filled && appsGridPage.distance === 1
                    onTriggered: appsGridPage.filled = true
                }

                dragEnabled: root.currentCategory === -1 && !root.searching // favorites can be reordered
                tileWidth: root.tileWidth
                tileHeight: root.tileHeight
                iconSize: root.applicationIconSize
                cellWidth: appsGridLoader.columnWidth
                cellHeight: root.rowHeight

                Rectangle {
                    z: -1 // draw this element under the ItemGridView
                    height: parent.height
                    width: parent.width
                    color:Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b,  Plasmoid.configuration.showItemGridBackground * Plasmoid.configuration.itemGridTransparency)
                    border.color: Qt.rgba(Kirigami.Theme.highlightColor.r,Kirigami.Theme.highlightColor.g,Kirigami.Theme.highlightColor.b,Plasmoid.configuration.showItemGridBackground * Plasmoid.configuration.itemGridTransparency)
                    border.width: Math.floor(Kirigami.Units.smallSpacing/2)
                    radius: Kirigami.Units.smallSpacing
                }

                onKeyNavUp: {
                    currentIndex = -1
                    searchField.focus = true
                }

                onKeyNavRight: {
                    if ((index == appsSwipeview.currentIndex) && (appsSwipeview.currentIndex < appsSwipeview.count - 1)) { // there are more items on our right
                        var rowToHighlight = currentRow()
                        appsSwipeview.incrementCurrentIndex()
                        appsSwipeview.tryActivateItemAt(rowToHighlight, 0) // highlight item at the corresponding row of the first column
                    }
                }

                onKeyNavLeft: {
                    if ((index == appsSwipeview.currentIndex) && (appsSwipeview.currentIndex > 0)) { // there are more items on our left
                        var rowToHighlight = currentRow()
                        appsSwipeview.decrementCurrentIndex()
                        appsSwipeview.tryActivateItemAt(rowToHighlight, numberOfColumns - 1)
                    }
                }

                onKeyNavDown: { //TODO: this needs some work to communicate where to return if we are pressing the "up" key on sessionControlBar
                    if (favoritesLoader.active) {
                        currentIndex = -1
                        favoritesLoader.item.tryActivate(0,0)
                    }
                }

                Connections {
                    target: appsSwipeview

                    function onUpdateGridModel(myCategoryIndex, isFavorite) { // magic function that assigns the right model according to myCategoryIndex and whether or not the category is "Favorites"
                        //console.log("ntro",index) // counting how many times this processor-heavy function is called. (For lower-end devices optimization purposes)
                        if (myCategoryIndex == allAppsIndex)  // we are either going to show favorites or all apps
                            if (isFavorite)
                                appsGridPage.show(rootModel.modelForRow(myCategoryIndex).modelForRow(0))
                            else
                                appsGridPage.show(rootModel.modelForRow(myCategoryIndex).modelForRow(index + 1)) // shift first "All applications" index to account for the "Favorites" category
                        else if (myCategoryIndex <= allAppsIndex) // show either recent docs or recent apps
                            appsGridPage.show(rootModel.modelForRow(myCategoryIndex))
                        else // show a generic category
                            appsGridPage.show(rootModel.modelForRow(myCategoryIndex).modelForRow(index))
                    }

                    function onChangeToSearchModel() {
                        appsGridPage.show(runnerModel.modelForRow(0))
                    }

                    function onTryActivateItemAt(row,column) { // highlight item at coordinates (row, column) in the visible grid
                        if (appsSwipeview.currentIndex == index)
                            appsGridPage.tryActivate(row, column)
                    }

                    function onTriggerFirstEntry() {
                        if (appsSwipeview.currentIndex == index && appsGridPage.model.count > 0) {
                            appsGridPage.model.trigger(0, "", null);
                            root.toggle()
                        }
                    }
                }
            }
        }

    }
}
