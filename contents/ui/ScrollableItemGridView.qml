/***************************************************************************
 *   Copyright (C) 2015 by Eike Hein <hein@kde.org>                        *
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
import org.kde.kirigami as Kirigami

import org.kde.plasma.plasmoid

import org.kde.plasma.components as PlasmaComponents
import org.kde.plasma.extras as PlasmaExtras
import org.kde.draganddrop

// vanilla scrollview
import QtQuick.Controls

FocusScope {
    id: itemGrid

    signal keyNavLeft
    signal keyNavRight
    signal keyNavUp
    signal keyNavDown

    //signal menuUpdated

    property bool dragEnabled: false
    property bool showLabels: true

    // each item and its highlight are centered in their cell
    property int tileWidth: cellWidth
    property int tileHeight: cellHeight
    property int iconSize: 0 // 0: as big as the item allows
    property alias currentIndex: gridView.currentIndex
    property alias currentItem: gridView.currentItem
    property alias contentItem: gridView.contentItem
    property alias count: gridView.count
    property alias flow: gridView.flow
    property alias snapMode: gridView.snapMode
    property alias model: gridView.model

    property alias cellWidth: gridView.cellWidth
    property alias cellHeight: gridView.cellHeight

    property bool rootVisible: root.visible

    property bool isFlowVertical: true

    onRootVisibleChanged: {
        // This makes sure that the application tooltip is hidden when the user leaves the menu. We can determine they has left leaves because the root visibility is changed.
        if (!visible && currentIndex != -1 && currentItem) {
            currentItem?.showDelegateToolTip(false, true)
        }
    }

    onFocusChanged: {
        if (!focus) {
            currentIndex = -1;
        }
    }

    function currentRow() {
        if (currentIndex == -1) {
            return -1;
        }

        return Math.floor(currentIndex / Math.floor(width / cellWidth));
    }

    function currentCol() {
        if (currentIndex == -1) {
            return -1;
        }

        return currentIndex - (currentRow() * Math.floor(width / cellWidth));
    }

    function lastRow() {
        var columns = Math.floor(width / cellWidth);
        return Math.ceil(count / columns) - 1;
    }

    function tryActivate(row, col) {
        if (count) {
            var columns = Math.floor(width / cellWidth);
            var rows = Math.ceil(count / columns);
            row = Math.min(row, rows - 1);
            col = Math.min(col, columns - 1);
            currentIndex = Math.min(row ? ((Math.max(1, row) * columns) + col)
            : col,
            count - 1);

            gridView.forceActiveFocus();
        }
    }

    function forceLayout() {
        gridView.forceLayout();
    }

    ActionMenu {
        id: actionMenu

        onActionClicked: (actionId, actionArgument) => {
            var whoActed = visualParent.actionTriggered(actionId, actionArgument)

            if (actionId == "hideApplication") {

                var addName = Plasmoid.configuration.hiddenApplicationsName.slice()
                addName.push(whoActed["name"])
                Plasmoid.configuration.hiddenApplicationsName = addName

                var addDesc = Plasmoid.configuration.hiddenApplicationsDescription.slice()
                addDesc.push(whoActed["description"])
                Plasmoid.configuration.hiddenApplicationsDescription = addDesc

                var addUrl = Plasmoid.configuration.hiddenApplicationsUrl.slice()
                addUrl.push(whoActed["url"])
                Plasmoid.configuration.hiddenApplicationsUrl = addUrl

                var addIcon = Plasmoid.configuration.hiddenApplicationsIcon.slice()
                addIcon.push(whoActed["icon"])
                Plasmoid.configuration.hiddenApplicationsIcon = addIcon

                //                 itemGrid.menuUpdated
            }

            if (actionId == "editApplication" || actionId == "_kicker_jumpListAction" || actionId == "_kicker_recentDocument" || actionId == "runnerAction") {
                root.toggle()
            }
        }
    }

    DropArea {
        id: dropArea

        anchors.fill: parent

        onDragMove: event => {
            if (!dragEnabled || gridView.animating) {
                return;
            }

            var cPos = mapToItem(gridView.contentItem, event.x, event.y);
            var item = gridView.itemAt(cPos.x, cPos.y);

            if (item && item != kicker.dragSource && kicker.dragSource && kicker.dragSource.parent == gridView.contentItem) {
                item.GridView.view.model.moveRow(dragSource.itemIndex, item.itemIndex);
            }

        }

        Timer {
            id: showToolTipTimer
            interval: 500
            running: true
            onTriggered: { // show tooltip after user has hovered for half a second
                if (mouseAreaView.containsMouse && currentIndex != -1) {
                    //console.log("500 ms have passed") // debugging
                    currentItem?.showDelegateToolTip(true, false)
                    showToolTipTimer.stop()
                }
            }
        }

        Timer {
            id: resetAnimationDurationTimer

            interval: 80
            repeat: false

            onTriggered: {
                gridView.animationDuration = interval - 20;
            }
        }

        PlasmaComponents.ScrollBar {
            id: verticalBar
            active: isFlowVertical
            anchors {
                left:   gridView.right
                top:    gridView.top
                bottom: gridView.bottom
            }
        }

        PlasmaComponents.ScrollBar {
            id: horizontalBar
            active: !isFlowVertical
            anchors {
                left:   gridView.left
                right:  gridView.right
                top:    gridView.bottom
            }
        }

        GridView {
            //this defines how the icons will look like in our menu
            id: gridView
            height: parent.height
            width: parent.width
            anchors.top: parent.top
            anchors.left: parent.left
            clip: true

            ScrollBar.vertical: isFlowVertical ? verticalBar : null
            ScrollBar.horizontal: isFlowVertical ? null : horizontalBar

            flow: isFlowVertical ? GridView.FlowLeftToRight : GridView.FlowTopToBottom

            property bool animating: false
            property int animationDuration: dragEnabled ? resetAnimationDurationTimer.interval : 0

            focus: true
            currentIndex: -1

            move: Transition {
                enabled: itemGrid.dragEnabled

                SequentialAnimation {
                    PropertyAction { target: gridView; property: "animating"; value: true }

                    NumberAnimation {
                        duration: gridView.animationDuration
                        properties: "x, y"
                        easing.type: Easing.OutQuad
                    }

                    PropertyAction { target: gridView; property: "animating"; value: false }
                }
            }

            moveDisplaced: Transition {
                enabled: itemGrid.dragEnabled

                SequentialAnimation {
                    PropertyAction { target: gridView; property: "animating"; value: true }

                    NumberAnimation {
                        duration: gridView.animationDuration
                        properties: "x, y"
                        easing.type: Easing.OutQuad
                    }

                    PropertyAction { target: gridView; property: "animating"; value: false }
                }
            }

            keyNavigationWraps: false
            boundsBehavior: Flickable.StopAtBounds

            delegate: ItemGridDelegate {
                tileWidth: itemGrid.tileWidth
                tileHeight: itemGrid.tileHeight
                iconSize: itemGrid.iconSize
                showLabel: showLabels
            }

            Rectangle {
                z: -1 // draw this element under the ItemGridView
                height: parent.height
                width: parent.width
                color:Qt.rgba(Kirigami.Theme.backgroundColor.r, Kirigami.Theme.backgroundColor.g, Kirigami.Theme.backgroundColor.b,  Plasmoid.configuration.showItemGridBackground * Plasmoid.configuration.itemGridTransparency)
                border.color: Qt.rgba(Kirigami.Theme.highlightColor.r,Kirigami.Theme.highlightColor.g,Kirigami.Theme.highlightColor.b,Plasmoid.configuration.showItemGridBackground * Plasmoid.configuration.itemGridTransparency)
                border.width: Math.floor(Kirigami.Units.smallSpacing/2)
                radius: Kirigami.Units.smallSpacing
            }

            highlight: Item {
                PlasmaExtras.Highlight {
                    hovered: true
                    anchors.centerIn: parent
                    width: itemGrid.tileWidth
                    height: itemGrid.tileHeight
                }
            }
            highlightFollowsCurrentItem: true
            highlightMoveDuration: 0


            onCountChanged: {
                animationDuration = 0;
                resetAnimationDurationTimer.start();
            }

            onModelChanged: {
                currentIndex = -1;
            }

            Keys.onLeftPressed: event => {
                if (currentIndex == -1) {
                    currentIndex = 0;
                    return;
                }

                if (currentCol() != 0) {
                    event.accepted = true;
                    moveCurrentIndexLeft();
                } else {
                    itemGrid.keyNavLeft();
                }
            }

            Keys.onRightPressed: event => {
                if (currentIndex == -1) {
                    currentIndex = 0;
                    return;
                }

                var columns = Math.floor(width / cellWidth);

                if (currentCol() != columns - 1 && currentIndex != count - 1) {
                    event.accepted = true;
                    moveCurrentIndexRight();
                } else {
                    itemGrid.keyNavRight();
                }
            }

            Keys.onUpPressed: event => {
                if (currentIndex == -1) {
                    currentIndex = 0;
                    return;
                }

                if (currentRow() != 0) {
                    event.accepted = true;
                    moveCurrentIndexUp();
                    positionViewAtIndex(currentIndex, GridView.Contain);
                } else {
                    itemGrid.keyNavUp();
                }
            }

            Keys.onDownPressed: event => {
                if (currentIndex == -1) {
                    currentIndex = 0;
                    return;
                }

                if (currentRow() < itemGrid.lastRow()) {
                    // Fix moveCurrentIndexDown()'s lack of proper spatial nav down
                    // into partial columns.
                    event.accepted = true;
                    var columns = Math.floor(width / cellWidth);
                    var newIndex = currentIndex + columns;
                    currentIndex = Math.min(newIndex, count - 1);
                    positionViewAtIndex(currentIndex, GridView.Contain);
                } else {
                    itemGrid.keyNavDown();
                }
            }

        //}

        }

        RowScroller {
            id: rowScroller
            view: gridView
            step: gridView.cellHeight
        }

        MouseArea {
            id: mouseAreaView

            anchors.fill: parent

            property int pressX: -1
            property int pressY: -1
            property int lastX: -1
            property int lastY: -1
            property Item pressedItem: null
            property bool menuOpenedByHolding: false
            preventStealing: dragEnabled

            acceptedButtons: Qt.LeftButton | Qt.RightButton

            hoverEnabled: true

            function updatePositionProperties(x, y) {
                // Prevent hover event synthesis in QQuickWindow interfering
                // with keyboard navigation by ignoring repeated events with
                // identical coordinates. As the work done here would be re-
                // dundant in any case, these are safe to ignore.
                if (lastX == x && lastY == y) {
                    return;
                }

                lastX = x;
                lastY = y;

                if (currentIndex != -1 && currentItem) {
                    currentItem?.showDelegateToolTip(false, true)
                }


                var cPos = mapToItem(gridView.contentItem, x, y);
                var item = gridView.itemAt(cPos.x, cPos.y);

                if (!item) {

                    gridView.currentIndex = -1;
                    pressedItem = null;
                } else {
                    gridView.currentIndex = item.itemIndex;
                    itemGrid.focus = (currentIndex != -1)

                    showToolTipTimer.restart()
                }

                return item;
            }

            onWheel: wheel => {
                wheel.accepted = false // prevents scrollArea from breaking.
                if (currentIndex != -1 && currentItem) {
                    currentItem?.showDelegateToolTip(false, true)
                }
                if (isFlowVertical) { // whole rows at a time, so that none is ever cut
                    rowScroller.scroll(wheel)
                    return
                }
                if (wheel.angleDelta.x == 0) {
                    if (wheel.angleDelta.y < 0) horizontalBar.increase()
                    else horizontalBar.decrease()
                }
            }

            onPressed: mouse => {
                mouse.accepted = true;
                menuOpenedByHolding = false;

                updatePositionProperties(mouse.x, mouse.y);
                pressX = mouse.x;
                pressY = mouse.y;

                if (mouse.button == Qt.RightButton) {
                    if (gridView.currentItem) {
                        if (gridView.currentItem.hasActionList) {
                            var mapped = mapToItem(gridView.currentItem, mouse.x, mouse.y);
                            gridView.currentItem.openActionMenu(mapped.x, mapped.y);
                        }
                    } else {
                        var mapped = mapToItem(rootItem, mouse.x, mouse.y);
                        contextMenu.open(mapped.x, mapped.y);
                    }
                } else {
                    pressedItem = gridView.currentItem;
                }
            }

            onReleased: mouse => {
                mouse.accepted = true;

                if (menuOpenedByHolding) { // the press was already handled
                    menuOpenedByHolding = false;
                    return;
                }

                if (gridView.currentItem && gridView.currentItem == pressedItem) {
                    if ("trigger" in gridView.model) {
                        gridView.model.trigger(pressedItem.itemIndex, "", null);

                        if ("toggle" in root) {
                            root.toggle();
                        } else {
                            root.visible = false;
                        }
                    }
                } else if (!pressedItem && mouse.button == Qt.LeftButton) {
                    if ("toggle" in root) {
                        root.toggle();
                    } else {
                        root.visible = false;
                    }
                }

                pressX = -1;
                pressY = -1;
                pressedItem = null;
            }

            onPressAndHold: mouse => {
                if (mouse.button !== Qt.LeftButton) return;

                // Holding is the touchscreen's right click. With a mouse, holding a favorite starts dragging it instead.
                if (!dragEnabled || mouse.source !== Qt.MouseEventNotSynthesized) {
                    pressX = -1;
                    pressY = -1;
                    pressedItem = null;
                    if (gridView.currentItem && gridView.currentItem.hasActionList) {
                        menuOpenedByHolding = true;
                        const mapped = mapToItem(gridView.currentItem, mouse.x, mouse.y);
                        gridView.currentItem.openActionMenu(mapped.x, mapped.y);
                    }
                    return;
                }

                var cPos = mapToItem(gridView.contentItem, mouse.x, mouse.y);
                var item = gridView.itemAt(cPos.x, cPos.y);

                if (!item) {
                    return;
                }

                if (!dragHelper.isDrag(pressX, pressY, mouse.x, mouse.y)) {
                    kicker.dragSource = item;
                    dragHelper.startDrag(kicker, item.url, item.icon);
                }

                pressX = -1;
                pressY = -1;
                pressedItem = null;
            }

            onPositionChanged: mouse => {
                var item = updatePositionProperties(mouse.x, mouse.y);

                if (gridView.currentIndex != -1 && item != null && item.m != null) {
                    if (dragEnabled && pressX != -1 && dragHelper.isDrag(pressX, pressY, mouse.x, mouse.y)) {
                        if ("pluginName" in item.m) {
                            dragHelper.startDrag(kicker, item.url, item.icon,
                                                 "text/x-plasmoidservicename", item.m.pluginName);
                        } else {
                            dragHelper.startDrag(kicker, item.url, item.icon);
                        }

                        kicker.dragSource = item;

                        pressX = -1;
                        pressY = -1;
                    }
                }
            }

            onContainsMouseChanged: {
                // this whole thing is triggered whenever
                // the user places the cursor inside or outside the apps
                // grid
                if (!containsMouse) {

                    if (!actionMenu.opened) {
                        gridView.currentIndex = -1;
                    }

                    pressX = -1;
                    pressY = -1;
                    lastX = -1;
                    lastY = -1;
                    pressedItem = null;
                }
            }
        }
    }
}
