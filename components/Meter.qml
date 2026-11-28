import QtQuick 2.15

// One system indicator: icon, label, value and an optional usage bar.
Item {
    id: meter

    property Theme theme
    property string icon: "cpu"
    property string title: ""
    property string valueText: ""
    property string caption: ""
    property real fraction: -1            // 0..1, -1 = no bar
    property bool unavailable: false

    implicitHeight: (theme ? theme.s(34) : 34) + ((caption.length > 0 && !unavailable) ? (theme ? theme.s(19) : 19) : 0)

    readonly property color barColor: !theme ? "green"
        : fraction > 0.95 ? theme.danger : fraction > 0.85 ? theme.warning : theme.accent

    Icon {
        id: ic
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.topMargin: theme ? theme.s(2) : 2
        name: meter.icon
        size: theme ? theme.s(22) : 22
        color: meter.unavailable ? theme.textMuted : theme.accentBright
    }

    Text {
        id: titleText
        anchors.left: ic.right
        anchors.leftMargin: theme ? theme.s(10) : 10
        anchors.top: parent.top
        text: meter.title
        color: theme ? theme.textSecondary : "white"
        font.pixelSize: theme ? theme.fontSmall : 13
        font.weight: Font.Medium
    }

    Text {
        anchors.right: parent.right
        anchors.baseline: titleText.baseline
        anchors.left: titleText.right
        anchors.leftMargin: theme ? theme.s(8) : 8
        horizontalAlignment: Text.AlignRight
        elide: Text.ElideRight
        text: meter.unavailable ? "Unavailable" : meter.valueText
        color: !theme ? "white" : meter.unavailable ? theme.textMuted : theme.textPrimary
        font.pixelSize: theme ? theme.fontSmall : 13
        font.weight: Font.DemiBold
    }

    Rectangle {
        id: track
        anchors.left: titleText.left
        anchors.right: parent.right
        anchors.top: titleText.bottom
        anchors.topMargin: theme ? theme.s(7) : 7
        height: theme ? Math.max(3, theme.s(5)) : 5
        radius: height / 2
        color: Qt.rgba(1, 1, 1, 0.09)

        Rectangle {
            visible: meter.fraction >= 0 && !meter.unavailable
            width: Math.max(parent.height, parent.width * Math.min(1, meter.fraction))
            height: parent.height
            radius: height / 2
            color: meter.barColor
            Behavior on width { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 200 } }
        }
    }

    Text {
        visible: meter.caption.length > 0 && !meter.unavailable
        anchors.left: titleText.left
        anchors.right: parent.right
        anchors.top: track.bottom
        anchors.topMargin: theme ? theme.s(4) : 4
        text: meter.caption
        elide: Text.ElideRight
        color: theme ? theme.textMuted : "gray"
        font.pixelSize: theme ? theme.fontCaption : 11
    }
}
