import QtQuick
import org.kde.plasma.plasmoid

// Most of the time spent opening the menu for the first time goes into loading icons. This loads the ones of the
// first screen beforehand, one at a time so that nothing stutters, into the icon cache Plasma keeps in memory.
Loader {
    id: preloader

    required property QtObject menu
    property int row: 0

    active: false
    enabled: false
    opacity: 0

    sourceComponent: ApplicationButton { // loads the icon at the very size the grid needs
        iconSize: preloader.menu.applicationIconSize
        width: preloader.menu.tileWidth
        height: preloader.menu.tileHeight
        maximumLineCountForName: Plasmoid.configuration.labelLines
        showLabel: true
        applicationName: ""
        showBackground: false
    }

    Timer { // leave the rest of the desktop alone while it starts
        interval: 4000
        running: true
        onTriggered: {
            if (preloader.menu.visible) return
            preloader.active = true
            step.start()
        }
    }

    Timer {
        id: step
        interval: 40
        repeat: true
        onTriggered: {
            const apps = rootModel.modelForRow(preloader.menu.allAppsKey)?.modelForRow(1)
            const firstScreen = preloader.menu.firstScreenCount
            if (!apps || preloader.menu.visible || preloader.row >= Math.min(apps.count, firstScreen)) {
                stop()
                preloader.active = false
                return
            }
            preloader.item.applicationIcon = apps.data(apps.index(preloader.row, 0), Qt.DecorationRole)
            preloader.row++
        }
    }
}
