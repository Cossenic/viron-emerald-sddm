import QtQuick 2.15

// The primary authentication surface: identity, password, status and sign-in.
Item {
    id: auth

    property Theme theme
    property string userName: ""
    property string userRealName: ""
    property url userIcon: ""
    property bool busy: false
    property bool canSubmit: true
    property string statusText: ""
    property string statusKind: ""          // "", "info", "error", "warning"
    property bool capsOn: false
    property Item tabTarget: null           // where Tab goes after the password / sign-in button
    readonly property alias passwordField: pw
    readonly property string displayName: userRealName.length > 0 ? userRealName : (userName.length > 0 ? userName : "No user")

    signal submit()

    function focusPassword() { pw.forceActiveFocus() }
    function pulse() { switchAnim.restart() }
    function shake() { shakeAnim.restart() }

    // vertical rhythm scales with the panel, never with a global transform
    // The avatar takes whatever vertical space the rest of the content leaves free.
    readonly property real othersHeight: nameText.height + subText.height + pw.height + statusLine.height + signIn.height
                                         + identityColumn.spacing * 2 + stack.spacing * 4 + theme.s(2) + theme.s(6)
    readonly property real avatarSize: Math.max(theme.s(46), Math.min(theme.s(112), height - othersHeight - theme.s(40)))
    readonly property real pad: theme.s(30)

    Column {
        id: stack
        anchors.centerIn: parent
        width: parent.width - auth.pad * 2
        spacing: theme.s(14)

        Item {
            id: identity
            width: parent.width
            height: identityColumn.implicitHeight

            SequentialAnimation {
                id: switchAnim
                NumberAnimation { target: identity; property: "opacity"; to: 0.0; duration: 70 }
                NumberAnimation { target: identity; property: "opacity"; to: 1.0; duration: 200; easing.type: Easing.OutQuad }
            }

            Column {
                id: identityColumn
                width: parent.width
                spacing: theme.s(8)

                Avatar {
                    theme: auth.theme
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: auth.avatarSize
                    height: width
                    source: auth.userIcon
                    label: auth.displayName
                    selected: true
                    ringWidth: Math.max(2, theme.s(2.5))
                }
                Text {
                    id: nameText
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: auth.displayName
                    elide: Text.ElideRight
                    color: theme.textPrimary
                    font.pixelSize: theme.fontTitle
                    font.weight: Font.DemiBold
                    topPadding: theme.s(6)
                }
                Text {
                    id: subText
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: auth.userName.length > 0 ? "@" + auth.userName + "  \u00B7  enter your password" : ""
                    elide: Text.ElideRight
                    color: theme.textMuted
                    font.pixelSize: theme.fontSmall
                }
            }
        }

        Item { width: 1; height: theme.s(2) }

        PasswordField {
            id: pw
            objectName: "passwordField"
            theme: auth.theme
            width: parent.width
            busy: auth.busy
            capsOn: auth.capsOn
            hasError: auth.statusKind === "error"
            KeyNavigation.tab: signIn.enabled ? signIn : auth.tabTarget
            onAccepted: auth.submit()
            transform: Translate { id: shakeT }

            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: shakeT; property: "x"; to: -theme.s(10); duration: 50 }
                NumberAnimation { target: shakeT; property: "x"; to: theme.s(10); duration: 90 }
                NumberAnimation { target: shakeT; property: "x"; to: -theme.s(6); duration: 80 }
                NumberAnimation { target: shakeT; property: "x"; to: theme.s(4); duration: 70 }
                NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 60 }
            }
        }

        // reserved status line: messages appear without moving anything
        Item {
            id: statusLine
            width: parent.width
            height: Math.max(theme.s(22), statusText.implicitHeight)

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: theme.s(8)
                opacity: auth.statusText.length > 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 140 } }

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: auth.statusKind === "error" || auth.statusKind === "warning"
                    name: auth.statusKind === "warning" ? "caps" : "warning"
                    size: theme.s(17)
                    color: auth.statusKind === "error" ? theme.danger : theme.warning
                }
                Text {
                    id: statusText
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, statusLine.width - theme.s(30))
                    text: auth.statusText
                    elide: Text.ElideRight
                    wrapMode: Text.NoWrap
                    color: auth.statusKind === "error" ? theme.danger
                           : auth.statusKind === "warning" ? theme.warning : theme.textSecondary
                    font.pixelSize: theme.fontSmall
                    font.weight: Font.Medium
                }
            }
        }

        PrimaryButton {
            id: signIn
            objectName: "signInButton"
            theme: auth.theme
            width: parent.width
            text: auth.busy ? "Signing in\u2026" : "Sign in"
            busy: auth.busy
            enabled: auth.canSubmit && !auth.busy && pw.text.length > 0
            KeyNavigation.tab: auth.tabTarget
            onClicked: auth.submit()
        }
    }
}
