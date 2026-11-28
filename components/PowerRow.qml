import QtQuick 2.15

// Shutdown / Restart / Suspend / Recovery wired to the real SDDM power API.
// Suspend only appears when SDDM reports it as supported. Recovery has no backend in
// the greeter yet, so it is shown disabled and says why.
Item {
    id: row

    property Theme theme
    property bool compact: true
    property string hint: ""
    property string namePrefix: ""
    property real fillWidth: 0            // > 0: spread the buttons across this width

    readonly property bool canSuspend: typeof sddm !== "undefined" && sddm.canSuspend === true
    readonly property int visibleCount: suspend.visible ? 4 : 3
    readonly property real gap: fillWidth > 0 ? Math.max(theme.s(8), (fillWidth - visibleCount * off.implicitWidth) / (visibleCount - 1)) : theme.s(8)
    implicitWidth: buttons.implicitWidth
    implicitHeight: buttons.implicitHeight

    function updateHint() {
        var h = ""
        if (off.hovered || off.activeFocus) h = off.hint
        else if (reboot.hovered || reboot.activeFocus) h = reboot.hint
        else if (suspend.visible && (suspend.hovered || suspend.activeFocus)) h = suspend.hint
        else if (recovery.hovered || recovery.activeFocus) h = recovery.hint
        row.hint = h
    }

    Row {
        id: buttons
        anchors.centerIn: parent
        spacing: row.gap

        PowerButton {
            id: off
            objectName: row.namePrefix + "powerOff"
            theme: row.theme
            compact: row.compact
            icon: "power"; label: "Shut down"; confirm: true
            available: typeof sddm !== "undefined" && sddm.canPowerOff === true
            hint: available ? "Shut down  \u00B7  click twice to confirm" : "Shutdown is not permitted here"
            onActivated: sddm.powerOff()
            onHoveredChanged: row.updateHint()
            onActiveFocusChanged: row.updateHint()
        }
        PowerButton {
            id: reboot
            objectName: row.namePrefix + "powerReboot"
            theme: row.theme
            compact: row.compact
            icon: "restart"; label: "Restart"; confirm: true
            available: typeof sddm !== "undefined" && sddm.canReboot === true
            hint: available ? "Restart  \u00B7  click twice to confirm" : "Restart is not permitted here"
            onActivated: sddm.reboot()
            onHoveredChanged: row.updateHint()
            onActiveFocusChanged: row.updateHint()
        }
        PowerButton {
            id: suspend
            objectName: row.namePrefix + "powerSuspend"
            theme: row.theme
            compact: row.compact
            visible: row.canSuspend
            width: visible ? implicitWidth : 0
            icon: "suspend"; label: "Suspend"
            hint: "Suspend this computer"
            onActivated: sddm.suspend()
            onHoveredChanged: row.updateHint()
            onActiveFocusChanged: row.updateHint()
        }
        PowerButton {
            id: recovery
            objectName: row.namePrefix + "powerRecovery"
            theme: row.theme
            compact: row.compact
            icon: "recovery"; label: "Recovery"
            available: false
            hint: "Recovery isn't available on this system yet"
            onHoveredChanged: row.updateHint()
            onActiveFocusChanged: row.updateHint()
        }
    }
}
