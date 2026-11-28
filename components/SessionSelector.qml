import QtQuick 2.15

// The single session selector. A real control populated from SDDM's sessionModel; the
// chosen index is what Main passes to sddm.login(). Opens upward, closes on selection,
// Escape or an outside click.
FocusScope {
    id: sel

    property Theme theme
    property int currentIndex: 0
    property bool open: false
    // SDDM's SessionModel has no `count` property, so count rows through a Repeater.
    readonly property int count: harvest.count
    property var names: []
    readonly property string currentName: count > 0 && names[currentIndex] ? names[currentIndex] : (count > 0 ? "Session" : "No session available")

    signal picked(int index)
    signal closed()

    activeFocusOnTab: count > 0
    implicitWidth: theme ? theme.s(320) : 320
    implicitHeight: theme ? theme.s(46) : 46

    function toggle() { if (count > 0) { open = !open } }
    onOpenChanged: {
        if (open) { list.currentIndex = Math.max(0, currentIndex); list.forceActiveFocus() }
        else { sel.forceActiveFocus(); sel.closed() }
    }

    Keys.onReturnPressed: toggle()
    Keys.onEnterPressed: toggle()
    Keys.onSpacePressed: toggle()
    Keys.onUpPressed: if (count > 0) sel.picked(Math.max(0, currentIndex - 1))
    Keys.onDownPressed: if (count > 0) sel.picked(Math.min(count - 1, currentIndex + 1))

    // collects session names from the model once
    Repeater {
        id: harvest
        model: typeof sessionModel !== "undefined" ? sessionModel : null
        delegate: Item {
            visible: false
            Component.onCompleted: {
                var n = sel.names.slice()
                n[index] = model.name
                sel.names = n
            }
        }
    }

    // ---- pill ---------------------------------------------------------------------
    Rectangle {
        id: pill
        anchors.fill: parent
        radius: height / 2
        color: !theme ? "gray"
               : pillMouse.pressed ? Qt.rgba(0.05, 0.16, 0.13, 0.9)
               : (pillMouse.containsMouse || sel.open) ? Qt.rgba(0.07, 0.22, 0.17, 0.82) : Qt.rgba(0.03, 0.12, 0.095, 0.66)
        border.width: sel.activeFocus ? 2 : 1
        border.color: !theme ? "white"
                      : sel.activeFocus ? theme.accentBright
                      : (pillMouse.containsMouse || sel.open) ? theme.alpha(theme.accent, 0.7) : theme.glassEdge
        opacity: sel.count > 0 ? 1 : 0.6
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on border.color { ColorAnimation { duration: 120 } }

        Row {
            anchors.centerIn: parent
            spacing: theme ? theme.s(10) : 10
            Icon { anchors.verticalCenter: parent.verticalCenter; name: "session"; size: theme ? theme.s(19) : 19; color: theme ? theme.accentBright : "white" }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, sel.width - (theme ? theme.s(90) : 90))
                text: sel.currentName
                elide: Text.ElideRight
                color: theme ? theme.textPrimary : "white"
                font.pixelSize: theme ? theme.fontBody : 15
                font.weight: Font.Medium
            }
            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: sel.open ? "chevron-up" : "chevron-down"
                size: theme ? theme.s(16) : 16
                color: theme ? theme.textSecondary : "white"
            }
        }

        MouseArea {
            id: pillMouse
            objectName: "sessionPill"
            anchors.fill: parent
            hoverEnabled: true
            enabled: sel.count > 0
            cursorShape: Qt.PointingHandCursor
            onClicked: { sel.forceActiveFocus(); sel.toggle() }
        }
    }

    // ---- popup --------------------------------------------------------------------
    Rectangle {
        id: popup
        objectName: "sessionPopup"
        readonly property real rowH: theme ? theme.s(54) : 54
        width: Math.max(sel.width, theme ? theme.s(340) : 340)
        x: (sel.width - width) / 2
        height: Math.min(sel.count * rowH + (theme ? theme.s(12) : 12), sel.parent ? sel.parent.height * 0.5 : 400)
        y: -height - (theme ? theme.s(10) : 10)
        radius: theme ? theme.s(20) : 20
        color: Qt.rgba(0.03, 0.12, 0.10, 0.94)
        border.width: 1
        border.color: theme ? theme.glassEdge : "gray"
        opacity: sel.open ? 1 : 0
        visible: opacity > 0
        transform: Translate { y: sel.open ? 0 : (theme ? theme.s(10) : 10); Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } } }
        Behavior on opacity { NumberAnimation { duration: 150 } }

        // lift above neighbouring panels
        z: 100

        ListView {
            id: list
            anchors.fill: parent
            anchors.margins: theme ? theme.s(6) : 6
            clip: true
            model: typeof sessionModel !== "undefined" ? sessionModel : null
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: true
            highlightMoveDuration: 0

            Keys.onEscapePressed: sel.open = false
            Keys.onReturnPressed: { sel.picked(currentIndex); sel.open = false }
            Keys.onEnterPressed: { sel.picked(currentIndex); sel.open = false }

            delegate: Item {
                id: item
                objectName: "sessionItem" + index
                width: list.width
                height: popup.rowH - (theme ? theme.s(4) : 4)
                readonly property bool chosen: index === sel.currentIndex

                Rectangle {
                    anchors.fill: parent
                    radius: theme ? theme.s(14) : 14
                    color: !theme ? "gray"
                           : itemMouse.pressed ? theme.pressFill
                           : (itemMouse.containsMouse || (list.activeFocus && ListView.isCurrentItem)) ? theme.hoverFill
                           : item.chosen ? theme.selectFill : "transparent"
                    border.width: list.activeFocus && ListView.isCurrentItem ? 1 : 0
                    border.color: theme ? theme.accentBright : "white"
                    Behavior on color { ColorAnimation { duration: 110 } }
                }
                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: theme ? theme.s(16) : 16
                    anchors.right: tick.left
                    anchors.rightMargin: theme ? theme.s(8) : 8
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        width: parent.width
                        text: model.name
                        elide: Text.ElideRight
                        color: theme ? theme.textPrimary : "white"
                        font.pixelSize: theme ? theme.fontBody : 15
                        font.weight: item.chosen ? Font.DemiBold : Font.Medium
                    }
                    Text {
                        visible: model.comment && model.comment.length > 0
                        width: parent.width
                        text: model.comment
                        elide: Text.ElideRight
                        color: theme ? theme.textMuted : "gray"
                        font.pixelSize: theme ? theme.fontCaption : 11
                    }
                }
                Icon {
                    id: tick
                    anchors.right: parent.right
                    anchors.rightMargin: theme ? theme.s(14) : 14
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: theme ? theme.s(18) : 18
                    color: theme ? theme.accentBright : "white"
                    opacity: item.chosen ? 1 : 0
                }
                MouseArea {
                    id: itemMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { sel.picked(index); sel.open = false }
                }
            }
        }
    }
}
