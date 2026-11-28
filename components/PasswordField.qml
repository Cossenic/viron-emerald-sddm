import QtQuick 2.15

// Password entry with show/hide toggle and Caps Lock indicator.
FocusScope {
    id: field

    property Theme theme
    property alias text: input.text
    property bool busy: false
    property bool capsOn: false
    property bool hasError: false
    property bool reveal: false
    readonly property alias input: input

    signal accepted()

    focus: true                      // initial keyboard focus lands here
    implicitHeight: theme ? theme.s(54) : 54
    opacity: busy ? 0.7 : 1

    function selectAll() { input.selectAll() }
    function clear() { input.text = "" }
    function insertText(t) { input.insert(input.length, t) }

    Rectangle {
        id: glow
        anchors.fill: parent
        anchors.margins: theme ? -theme.s(4) : -4
        radius: box.radius + (theme ? theme.s(4) : 4)
        color: theme ? theme.alpha(field.hasError ? theme.danger : theme.accent, 0.16) : "transparent"
        opacity: input.activeFocus ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
    }

    Rectangle {
        id: box
        anchors.fill: parent
        radius: theme ? theme.s(16) : 16
        color: theme ? theme.fieldFill : "black"
        border.width: 1
        border.color: !theme ? "white"
                      : field.hasError ? theme.danger
                      : input.activeFocus ? theme.accent
                      : mouseBox.containsMouse ? theme.alpha(theme.accent, 0.5) : theme.hairline
        Behavior on border.color { ColorAnimation { duration: 140 } }
    }

    MouseArea {
        id: mouseBox
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.IBeamCursor
        onClicked: input.forceActiveFocus()
    }

    Icon {
        id: lockIcon
        anchors.left: parent.left
        anchors.leftMargin: theme ? theme.s(16) : 16
        anchors.verticalCenter: parent.verticalCenter
        name: "lock"
        size: theme ? theme.s(20) : 20
        color: input.activeFocus ? theme.accentBright : theme.textMuted
    }

    TextInput {
        id: input
        objectName: "passwordInput"
        anchors.left: lockIcon.right
        anchors.leftMargin: theme ? theme.s(12) : 12
        anchors.right: tools.left
        anchors.rightMargin: theme ? theme.s(8) : 8
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        echoMode: field.reveal ? TextInput.Normal : TextInput.Password
        passwordCharacter: "\u2022"
        color: theme ? theme.textPrimary : "white"
        selectionColor: theme ? theme.accent : "green"
        selectedTextColor: theme ? theme.textOnAccent : "black"
        selectByMouse: true
        focus: true
        font.pixelSize: theme ? theme.fontLead : 17
        enabled: !field.busy
        activeFocusOnTab: true
        onAccepted: field.accepted()
        Keys.onEscapePressed: if (text.length > 0) text = ""; else event.accepted = false
    }

    Text {
        anchors.left: input.left
        anchors.verticalCenter: parent.verticalCenter
        visible: input.text.length === 0
        text: "Password"
        color: theme ? theme.textMuted : "gray"
        font.pixelSize: theme ? theme.fontLead : 17
    }

    Row {
        id: tools
        anchors.right: parent.right
        anchors.rightMargin: theme ? theme.s(10) : 10
        anchors.verticalCenter: parent.verticalCenter
        spacing: theme ? theme.s(4) : 4

        Icon {
            visible: field.capsOn
            anchors.verticalCenter: parent.verticalCenter
            name: "caps"
            size: theme ? theme.s(20) : 20
            color: theme ? theme.warning : "yellow"
        }

        Item {
            objectName: "revealToggle"
            width: theme ? theme.s(36) : 36
            height: theme ? theme.s(36) : 36
            anchors.verticalCenter: parent.verticalCenter

            Rectangle {
                anchors.fill: parent
                radius: width / 2
                color: eyeMouse.pressed ? theme.pressFill : eyeMouse.containsMouse ? theme.hoverFill : "transparent"
                Behavior on color { ColorAnimation { duration: 120 } }
            }
            Icon {
                anchors.centerIn: parent
                name: field.reveal ? "eye-off" : "eye"
                size: theme ? theme.s(20) : 20
                color: eyeMouse.containsMouse ? theme.accentBright : theme.textSecondary
            }
            MouseArea {
                id: eyeMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: { field.reveal = !field.reveal; input.forceActiveFocus() }
            }
        }
    }
}
