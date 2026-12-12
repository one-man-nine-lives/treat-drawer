import QtQuick
import QtQuick.Effects
import org.kde.plasma.plasmoid

// Shows the part of the wallpaper that lies behind "target", blurred.
Item {
    id: region

    required property Item wallpaper
    required property Item target
    property bool active: false

    readonly property rect area: {
        for (let item = target; item && item !== parent; item = item.parent) {
            item.x; item.y; // re-evaluate whenever the target or any of its ancestors moves
        }
        return target.mapToItem(wallpaper, 0, 0, target.width, target.height)
    }

    x: area.x
    y: area.y
    width: area.width
    height: area.height
    visible: active

    ShaderEffectSource {
        id: shader
        anchors.fill: parent
        sourceItem: region.active ? region.wallpaper : null
        sourceRect: region.area
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: shader
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: Plasmoid.configuration.blurRadius
    }
}
