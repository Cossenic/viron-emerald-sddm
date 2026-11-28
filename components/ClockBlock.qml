import QtQuick 2.15

// Time and date. `now` is supplied by Main so the whole screen shares one clock timer.
Item {
    id: clock

    property Theme theme
    property date now: new Date()
    property bool compact: false          // compact: time and date side by side in a short block
    property int align: Text.AlignHCenter
    property bool showDate: true

    implicitWidth: compact ? row.implicitWidth : col.implicitWidth
    implicitHeight: compact ? row.implicitHeight : col.implicitHeight

    readonly property string timeText: Qt.formatTime(now, "hh:mm")
    readonly property string dateText: Qt.formatDate(now, "dddd, d MMMM yyyy")

    // big layout
    Column {
        id: col
        visible: !clock.compact
        width: parent.width
        spacing: theme ? theme.s(2) : 2

        Text {
            width: parent.width
            horizontalAlignment: clock.align
            text: clock.timeText
            color: theme ? theme.accentBright : "white"
            font.pixelSize: theme ? theme.fontClock : 80
            font.weight: Font.Light
            fontSizeMode: Text.HorizontalFit
            minimumPixelSize: 20
            renderType: Text.NativeRendering
        }
        Text {
            width: parent.width
            horizontalAlignment: clock.align
            text: clock.dateText
            color: theme ? theme.textSecondary : "white"
            font.pixelSize: theme ? theme.fontBody : 15
            elide: Text.ElideRight
        }
    }

    // compact layout (top bar)
    Row {
        id: row
        visible: clock.compact
        spacing: theme ? theme.s(14) : 14
        anchors.verticalCenter: parent.verticalCenter

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: clock.timeText
            color: theme ? theme.accentBright : "white"
            font.pixelSize: theme ? theme.px(40, 26) : 40
            font.weight: Font.Light
        }
        Text {
            visible: clock.showDate
            anchors.verticalCenter: parent.verticalCenter
            text: clock.dateText
            color: theme ? theme.textSecondary : "white"
            font.pixelSize: theme ? theme.fontSmall : 13
        }
    }
}
