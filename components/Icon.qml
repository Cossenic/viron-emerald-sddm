import QtQuick 2.15

// Line icons drawn on a 24x24 grid. Painted once per colour/size change, resolution
// independent and recolourable for hover/disabled states, so no icon theme or SVG
// tinting support is needed in the greeter.
Canvas {
    id: icon

    property string name: ""
    property color color: "white"
    property real size: 24
    property real strokeWidth: 1.9

    width: size
    height: size
    implicitWidth: size
    implicitHeight: size
    renderTarget: Canvas.Image

    onNameChanged: requestPaint()
    onColorChanged: requestPaint()
    onWidthChanged: requestPaint()
    onStrokeWidthChanged: requestPaint()
    Component.onCompleted: requestPaint()

    onPaint: {
        var ctx = getContext("2d")
        ctx.reset()
        var k = width / 24
        ctx.scale(k, k)
        ctx.strokeStyle = color
        ctx.fillStyle = color
        ctx.lineWidth = strokeWidth
        ctx.lineCap = "round"
        ctx.lineJoin = "round"

        function line(x1, y1, x2, y2) { ctx.beginPath(); ctx.moveTo(x1, y1); ctx.lineTo(x2, y2); ctx.stroke() }
        function poly(pts) {
            ctx.beginPath(); ctx.moveTo(pts[0][0], pts[0][1])
            for (var i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1])
            ctx.stroke()
        }
        function circle(x, y, r, fill) { ctx.beginPath(); ctx.arc(x, y, r, 0, 2 * Math.PI); if (fill) ctx.fill(); else ctx.stroke() }
        function rrect(x, y, w, h, r) {
            ctx.beginPath(); ctx.moveTo(x + r, y)
            ctx.arcTo(x + w, y, x + w, y + h, r); ctx.arcTo(x + w, y + h, x, y + h, r)
            ctx.arcTo(x, y + h, x, y, r); ctx.arcTo(x, y, x + w, y, r)
            ctx.closePath(); ctx.stroke()
        }

        switch (name) {
        case "power":
            line(12, 3.5, 12, 11)
            ctx.beginPath(); ctx.arc(12, 12.5, 8, -Math.PI / 3, 4.18879, false); ctx.stroke()
            break
        case "restart":
            ctx.beginPath(); ctx.arc(12, 12, 7.5, -0.35 * Math.PI, 1.15 * Math.PI); ctx.stroke()
            poly([[19.5, 4.5], [19.5, 9.5], [14.5, 9.5]])
            break
        case "suspend":
            ctx.beginPath(); ctx.arc(12, 12, 8, 0.45 * Math.PI, 1.75 * Math.PI, false)
            ctx.arc(15.2, 8.8, 6.2, 1.55 * Math.PI, 0.5 * Math.PI, true)
            ctx.stroke()
            break
        case "recovery":
            circle(12, 12, 8.5, false); circle(12, 12, 3.6, false)
            line(6, 6, 9.4, 9.4); line(18, 6, 14.6, 9.4); line(6, 18, 9.4, 14.6); line(18, 18, 14.6, 14.6)
            break
        case "cpu":
            rrect(6.5, 6.5, 11, 11, 2); rrect(9.7, 9.7, 4.6, 4.6, 1)
            line(9.5, 3.5, 9.5, 6.5); line(14.5, 3.5, 14.5, 6.5); line(9.5, 17.5, 9.5, 20.5); line(14.5, 17.5, 14.5, 20.5)
            line(3.5, 9.5, 6.5, 9.5); line(3.5, 14.5, 6.5, 14.5); line(17.5, 9.5, 20.5, 9.5); line(17.5, 14.5, 20.5, 14.5)
            break
        case "ram":
            rrect(3, 7.5, 18, 8, 1.8)
            line(7, 10.5, 7, 12.5); line(10.5, 10.5, 10.5, 12.5); line(14, 10.5, 14, 12.5); line(17.5, 10.5, 17.5, 12.5)
            line(6, 15.5, 6, 18); line(9.5, 15.5, 9.5, 18); line(14.5, 15.5, 14.5, 18); line(18, 15.5, 18, 18)
            break
        case "disk":
            rrect(3.5, 6, 17, 12, 2.8)
            line(7, 14.2, 11, 14.2); circle(16.6, 14.2, 0.9, true); line(3.8, 10.6, 20.2, 10.6)
            break
        case "user":
            circle(12, 8.6, 3.6, false)
            ctx.beginPath(); ctx.arc(12, 19.8, 7, Math.PI * 1.08, Math.PI * 1.92, false); ctx.stroke()
            break
        case "session":
            rrect(3, 4.5, 18, 12, 2.2); line(8.5, 20, 15.5, 20); line(12, 16.5, 12, 20)
            break
        case "chevron-down": poly([[6, 9.5], [12, 15.5], [18, 9.5]]); break
        case "chevron-up": poly([[6, 14.5], [12, 8.5], [18, 14.5]]); break
        case "chevron-right": poly([[9.5, 6], [15.5, 12], [9.5, 18]]); break
        case "check": poly([[5, 12.8], [10, 17.6], [19, 7.2]]); break
        case "eye":
            ctx.beginPath(); ctx.moveTo(2.5, 12); ctx.quadraticCurveTo(12, 3.8, 21.5, 12); ctx.quadraticCurveTo(12, 20.2, 2.5, 12); ctx.stroke()
            circle(12, 12, 3, false)
            break
        case "eye-off":
            ctx.beginPath(); ctx.moveTo(2.5, 12); ctx.quadraticCurveTo(12, 3.8, 21.5, 12); ctx.quadraticCurveTo(12, 20.2, 2.5, 12); ctx.stroke()
            circle(12, 12, 3, false); line(4.5, 20, 19.5, 4)
            break
        case "lock":
            rrect(5, 10.8, 14, 9.7, 2.6)
            ctx.beginPath(); ctx.arc(12, 10.8, 4.2, Math.PI, 2 * Math.PI, false); ctx.stroke()
            circle(12, 15.6, 1.2, true)
            break
        case "caps":
            poly([[12, 4], [5, 12], [9.5, 12], [9.5, 17], [14.5, 17], [14.5, 12], [19, 12], [12, 4]]); line(8.5, 20.5, 15.5, 20.5)
            break
        case "info":
            circle(12, 12, 8.8, false); line(12, 11, 12, 16.4); circle(12, 7.8, 1, true)
            break
        case "warning":
            poly([[12, 4], [21, 19.5], [3, 19.5], [12, 4]]); line(12, 10, 12, 14); circle(12, 16.9, 0.95, true)
            break
        }
    }
}
