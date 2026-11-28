import QtQuick 2.15

// User list populated from SDDM's userModel. Vertical list in side-panel layouts,
// horizontal avatar strip in narrow layouts. Mouse and keyboard (arrows, Enter).
FocusScope {
    id: panel

    property Theme theme
    property int currentIndex: -1
    property bool strip: false
    readonly property int count: list.count
    readonly property string lastUserName: typeof userModel !== "undefined" ? userModel.lastUser : ""

    signal userPicked(int index, string name, string realName, string icon)
    signal delegateReady(int index, string name, string realName, string icon)
    signal confirmed()

    function pickIndex(i) {
        if (list.count === 0) return
        var n = Math.max(0, Math.min(list.count - 1, i))
        list.currentIndex = n               // used only to find the item and keep it in view
        var it = list.currentItem
        if (it) panel.userPicked(n, it.userName, it.userRealName, it.userIcon)
        list.positionViewAtIndex(n, ListView.Contain)
    }

    activeFocusOnTab: true
    Keys.onUpPressed: if (!strip) pickIndex(currentIndex - 1)
    Keys.onDownPressed: if (!strip) pickIndex(currentIndex + 1)
    Keys.onLeftPressed: if (strip) pickIndex(currentIndex - 1)
    Keys.onRightPressed: if (strip) pickIndex(currentIndex + 1)
    Keys.onReturnPressed: panel.confirmed()
    Keys.onEnterPressed: panel.confirmed()

    // ---- header (vertical layout only) -----------------------------------------
    Item {
        id: header
        visible: !panel.strip
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: visible ? (theme ? theme.s(40) : 40) : 0

        Icon {
            id: headIcon
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            name: "user"
            size: theme ? theme.s(20) : 20
            color: theme ? theme.accentBright : "white"
        }
        Text {
            anchors.left: headIcon.right
            anchors.leftMargin: theme ? theme.s(10) : 10
            anchors.verticalCenter: parent.verticalCenter
            text: "Users"
            color: theme ? theme.textPrimary : "white"
            font.pixelSize: theme ? theme.fontLead : 17
            font.weight: Font.DemiBold
        }
        Rectangle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(height, countText.implicitWidth + (theme ? theme.s(14) : 14))
            height: theme ? theme.s(22) : 22
            radius: height / 2
            color: Qt.rgba(1, 1, 1, 0.08)
            Text {
                id: countText
                anchors.centerIn: parent
                text: panel.count
                color: theme ? theme.textSecondary : "white"
                font.pixelSize: theme ? theme.fontCaption : 11
                font.weight: Font.DemiBold
            }
        }
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 1
            color: theme ? theme.hairline : "gray"
        }
    }

    ListView {
        id: list
        objectName: "usersList"
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: panel.strip ? parent.top : header.bottom
        anchors.topMargin: panel.strip ? 0 : (theme ? theme.s(10) : 10)
        anchors.bottom: parent.bottom
        orientation: panel.strip ? ListView.Horizontal : ListView.Vertical
        spacing: theme ? theme.s(panel.strip ? 8 : 8) : 8
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        cacheBuffer: 100000
        model: typeof userModel !== "undefined" ? userModel : null

        delegate: Item {
            id: row
            objectName: "userItem" + index

            readonly property string userName: model.name
            readonly property string userRealName: model.realName
            readonly property string userIcon: model.icon
            readonly property bool selected: index === panel.currentIndex
            readonly property string display: model.realName && model.realName.length > 0 ? model.realName : model.name

            width: panel.strip ? (theme ? theme.s(92) : 92) : list.width - (scroller.visible ? (theme ? theme.s(8) : 8) : 0)
            height: panel.strip ? list.height : (theme ? theme.s(58) : 58)

            Component.onCompleted: panel.delegateReady(index, model.name, model.realName, model.icon)

            Rectangle {
                id: bg
                anchors.fill: parent
                radius: theme ? theme.s(16) : 16
                color: !theme ? "gray"
                       : mouse.pressed ? theme.pressFill
                       : row.selected ? theme.selectFill
                       : mouse.containsMouse ? theme.hoverFill : "transparent"
                border.width: row.selected || (panel.activeFocus && row.selected) ? 1 : 0
                border.color: theme ? theme.alpha(theme.accent, panel.activeFocus ? 0.95 : 0.55) : "green"
                scale: mouse.pressed ? 0.985 : 1
                Behavior on color { ColorAnimation { duration: 120 } }
                Behavior on scale { NumberAnimation { duration: 90 } }
            }

            // selection accent bar (vertical layout)
            Rectangle {
                visible: !panel.strip
                anchors.left: parent.left
                anchors.leftMargin: theme ? theme.s(1) : 1
                anchors.verticalCenter: parent.verticalCenter
                width: theme ? theme.s(3) : 3
                height: row.selected ? parent.height * 0.5 : 0
                radius: width / 2
                color: theme ? theme.accent : "green"
                Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            }

            // vertical row
            Item {
                visible: !panel.strip
                anchors.fill: parent
                anchors.leftMargin: theme ? theme.s(12) : 12
                anchors.rightMargin: theme ? theme.s(12) : 12

                Avatar {
                    id: rowAvatar
                    theme: panel.theme
                    anchors.verticalCenter: parent.verticalCenter
                    width: theme ? theme.s(38) : 38
                    height: width
                    source: model.icon
                    label: row.display
                    selected: row.selected
                    ringWidth: theme ? Math.max(1, theme.s(1.5)) : 1.5
                }
                Column {
                    anchors.left: rowAvatar.right
                    anchors.leftMargin: theme ? theme.s(12) : 12
                    anchors.right: check.left
                    anchors.rightMargin: theme ? theme.s(8) : 8
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: theme ? theme.s(1) : 1
                    Text {
                        width: parent.width
                        text: row.display
                        elide: Text.ElideRight
                        color: theme ? theme.textPrimary : "white"
                        font.pixelSize: theme ? theme.fontBody : 15
                        font.weight: row.selected ? Font.DemiBold : Font.Medium
                    }
                    Text {
                        width: parent.width
                        text: (model.name === panel.lastUserName && row.width > (theme ? theme.s(235) : 235)) ? "@" + model.name + "  ·  last used" : "@" + model.name
                        elide: Text.ElideRight
                        color: theme ? theme.textMuted : "gray"
                        font.pixelSize: theme ? theme.fontCaption : 11
                    }
                }
                Icon {
                    id: check
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    size: theme ? theme.s(18) : 18
                    color: theme ? theme.accentBright : "white"
                    opacity: row.selected ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 140 } }
                }
            }

            // strip tile
            Column {
                visible: panel.strip
                anchors.centerIn: parent
                width: parent.width - (theme ? theme.s(8) : 8)
                spacing: theme ? theme.s(5) : 5
                Avatar {
                    theme: panel.theme
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: theme ? theme.s(44) : 44
                    height: width
                    source: model.icon
                    label: row.display
                    selected: row.selected
                    ringWidth: theme ? Math.max(1, theme.s(1.5)) : 1.5
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: row.display
                    elide: Text.ElideRight
                    color: row.selected && theme ? theme.textPrimary : (theme ? theme.textSecondary : "white")
                    font.pixelSize: theme ? theme.fontCaption : 11
                    font.weight: row.selected ? Font.DemiBold : Font.Medium
                }
            }

            MouseArea {
                id: mouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    panel.forceActiveFocus()
                    panel.userPicked(index, model.name, model.realName, model.icon)
                    panel.confirmed()
                }
            }
        }

        // slim scroll indicator
        Rectangle {
            id: scroller
            visible: !panel.strip && list.contentHeight > list.height + 1
            anchors.right: parent.right
            width: theme ? Math.max(3, theme.s(4)) : 4
            radius: width / 2
            color: Qt.rgba(1, 1, 1, 0.22)
            height: Math.max(width * 3, list.height * list.height / Math.max(1, list.contentHeight))
            y: list.contentHeight > list.height ? list.contentY / (list.contentHeight - list.height) * (list.height - height) : 0
        }
    }

    Text {
        visible: panel.count === 0
        anchors.centerIn: parent
        text: "No user accounts found"
        color: theme ? theme.textMuted : "gray"
        font.pixelSize: theme ? theme.fontBody : 15
    }
}
