import QtQuick
import org.kde.kirigami as Kirigami

// Scrolls a list by whole steps with the mouse wheel or the touchpad
QtObject {
    id: scroller

    required property Flickable view
    required property int step

    property real travelled: 0

    readonly property NumberAnimation animation: NumberAnimation {
        target: scroller.view
        property: "contentY"
        duration: Kirigami.Units.longDuration
        easing.type: Easing.OutCubic
    }

    function scroll(wheel) {
        wheel.accepted = true
        if (travelled * wheel.angleDelta.y < 0) travelled = 0 // changed direction
        travelled += wheel.angleDelta.y
        const steps = Math.trunc(travelled / 120)
        if (steps === 0) return
        travelled -= steps * 120

        const from = animation.running ? animation.to : view.contentY
        const lowest = view.originY + Math.max(0, view.contentHeight - view.height)
        const target = Math.round((from - view.originY) / step) * step + view.originY - steps * step
        animation.stop()
        animation.to = Math.max(view.originY, Math.min(lowest, target))
        animation.start()
    }
}
