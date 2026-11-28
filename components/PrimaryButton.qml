import QtQuick 2.15

// Main call-to-action. Normal / hover / pressed / keyboard-focus / disabled / busy states.
FocusScope {
    id: btn

    property Theme theme
    property string text: ""
    property bool busy: false
    readonly property bool hovered: mouse.containsMouse
    readonly property bool pressed: mouse.pressed

    signal clicked()

    activeFocusOnTab: true
    implicitHeight: theme ? theme.s(52) : 52

    function activate() { if (enabled && !busy) btn.clicked() }

    Keys.onReturnPressed: activate()
    Keys.onEnterPressed: activate()
    Keys.onSpacePressed: activate()

    // keyboard focus ring
    Rectangle {
        anchors.fill: parent
        anchors.margins: theme ? -theme.s(4) : -4
        radius: face.radius + (theme ? theme.s(4) : 4)
        color: "transparent"
        border.width: 2
        border.color: theme ? theme.alpha(theme.accentBright, 0.85) : "white"
        opacity: btn.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 120 } }
    }

    property color topColor: !enabled ? "#2B5144" : pressed ? "#27B866" : hovered ? "#74F2B0" : "#5CE89F"
    property color bottomColor: !enabled ? "#224236" : pressed ? "#169E57" : hovered ? "#25C97A" : "#1FBF70"
    Behavior on topColor { ColorAnimation { duration: 120 } }
    Behavior on bottomColor { ColorAnimation { duration: 120 } }

    Rectangle {
        id: face
        anchors.fill: parent
        radius: theme ? theme.s(15) : 15
        gradient: Gradient {
            GradientStop { position: 0.0; color: btn.topColor }
            GradientStop { position: 1.0; color: btn.bottomColor }
        }
        // top inner highlight
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: face.radius - 1
            color: "transparent"
            border.width: 1
            border.color: Qt.rgba(1, 1, 1, btn.pressed ? 0.10 : 0.30)
        }
    }

    Row {
        anchors.centerIn: parent
        spacing: theme ? theme.s(10) : 10
        Spinner {
            anchors.verticalCenter: parent.verticalCenter
            running: btn.busy
            size: theme ? theme.s(20) : 20
            color: theme ? theme.textOnAccent : "black"
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: btn.text
            color: !theme ? "black" : btn.enabled ? theme.textOnAccent : "#8DB4A2"
            font.pixelSize: theme ? theme.fontLead : 17
            font.weight: Font.DemiBold
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        enabled: btn.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: { btn.forceActiveFocus(); btn.activate() }
    }
}
