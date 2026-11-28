import QtQuick 2.15

// Small busy indicator. Only animates while `running`, so it costs nothing when idle.
Item {
    id: spinner

    property color color: "white"
    property bool running: false
    property real size: 20

    width: size
    height: size
    visible: running

    Canvas {
        id: arc
        anchors.fill: parent
        renderTarget: Canvas.Image
        onWidthChanged: requestPaint()
        Connections { target: spinner; function onColorChanged() { arc.requestPaint() } }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, lw = w * 0.13, r = w / 2 - lw
            ctx.lineWidth = lw
            ctx.lineCap = "round"
            ctx.strokeStyle = Qt.rgba(spinner.color.r, spinner.color.g, spinner.color.b, 0.25)
            ctx.beginPath(); ctx.arc(w / 2, w / 2, r, 0, 2 * Math.PI); ctx.stroke()
            ctx.strokeStyle = spinner.color
            ctx.beginPath(); ctx.arc(w / 2, w / 2, r, -Math.PI / 2, Math.PI * 0.2); ctx.stroke()
        }

        RotationAnimator on rotation {
            from: 0; to: 360; duration: 900
            loops: Animation.Infinite
            running: spinner.running
        }
    }
}
