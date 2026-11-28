import QtQuick 2.15

// Round power/system action. Optional two-step confirmation so a stray click at the
// login screen can never shut the machine down.
FocusScope {
    id: pb

    property Theme theme
    property string icon: "power"
    property string label: ""
    property string hint: ""
    property bool confirm: false
    property bool compact: false
    property bool available: true       // false = shown but not usable (still reports hover)
    property bool armed: false
    readonly property bool hovered: mouse.containsMouse

    signal activated()

    activeFocusOnTab: available
    implicitWidth: compact ? (theme ? theme.s(46) : 46) : (theme ? theme.s(72) : 72)
    implicitHeight: compact ? (theme ? theme.s(46) : 46) : (theme ? theme.s(52) + labelText.implicitHeight + theme.s(8) : 80)
    opacity: available ? 1 : 0.4

    function trigger() {
        if (!available) return
        if (confirm && !armed) { armed = true; disarm.restart(); return }
        armed = false; disarm.stop()
        activated()
    }

    Timer { id: disarm; interval: 3000; onTriggered: pb.armed = false }

    Keys.onReturnPressed: trigger()
    Keys.onEnterPressed: trigger()
    Keys.onSpacePressed: trigger()

    readonly property real chip: compact ? (theme ? theme.s(44) : 44) : (theme ? theme.s(50) : 50)

    Rectangle {
        id: disc
        width: pb.chip
        height: pb.chip
        radius: width / 2
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        color: !theme ? "gray"
               : pb.armed ? theme.alpha(theme.warning, 0.28)
               : (mouse.pressed && pb.available) ? theme.pressFill
               : (pb.hovered && pb.available) ? theme.hoverFill : Qt.rgba(1, 1, 1, 0.07)
        border.width: pb.activeFocus ? 2 : 1
        border.color: !theme ? "white"
                      : pb.activeFocus ? theme.accentBright
                      : pb.armed ? theme.warning
                      : (pb.hovered && pb.available) ? theme.alpha(theme.accent, 0.8) : theme.hairline
        scale: (mouse.pressed && pb.available) ? 0.94 : 1
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 90 } }

        Icon {
            anchors.centerIn: parent
            name: pb.icon
            size: pb.chip * 0.5
            color: !theme ? "white" : pb.armed ? theme.warning : (pb.hovered && pb.available) ? theme.accentBright : theme.textPrimary
        }
    }

    Text {
        id: labelText
        visible: !pb.compact
        anchors.top: disc.bottom
        anchors.topMargin: theme ? theme.s(8) : 8
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: pb.armed ? "Confirm" : pb.label
        color: !theme ? "white" : pb.armed ? theme.warning : theme.textSecondary
        font.pixelSize: theme ? theme.fontCaption : 11
        font.weight: Font.Medium
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: pb.available ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.LeftButton
        onClicked: { pb.forceActiveFocus(); pb.trigger() }
    }
}
