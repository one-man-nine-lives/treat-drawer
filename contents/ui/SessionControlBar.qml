import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.sessions as Sessions

RowLayout {

    property bool showButtonTooltips
    spacing: Kirigami.Units.iconSizes.medium

    Sessions.SessionManagement {
        id: session
    }

    SessionButton { // Shutdown Button
        actionName: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Shut Down")
        iconUrl: "system-shutdown"
        showButtonTooltip: showButtonTooltips
        visible: session.canShutdown
        onTriggered: session.requestShutdown()
    }

    SessionButton { // Restart Button
        actionName: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Restart")
        iconUrl: "system-reboot"
        showButtonTooltip: showButtonTooltips
        visible: session.canReboot
        onTriggered: session.requestReboot()
    }

    SessionButton { // Logout Button
        actionName: i18nd("plasma_lookandfeel_org.kde.lookandfeel", "Log Out")
        iconUrl: "system-log-out"
        showButtonTooltip: showButtonTooltips
        visible: session.canLogout
        onTriggered: session.requestLogout()
    }

    SessionButton { // Lock Screen Button
        actionName: i18n("Lock Screen")
        iconUrl: "system-lock-screen"
        showButtonTooltip: showButtonTooltips
        visible: session.canLock
        onTriggered: session.lock()
    }
}
