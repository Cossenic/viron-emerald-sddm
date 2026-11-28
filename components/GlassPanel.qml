import QtQuick 2.15

// A frosted-glass surface. The blurred wallpaper is cropped to exactly the area the panel
// covers (so the frost lines up with the real wallpaper), clipped to a rounded rectangle
// and tinted. It is painted only when geometry or assets change, never per frame, and it
// works with both the OpenGL and the software scene graph.
Item {
    id: glass

    property Theme theme
    property real radius: theme ? theme.s(22) : 22
    property bool shadow: true
    property real tintStrength: 1.0

    // Final on-screen position/size of the panel and the screen size. The frost is aligned to
    // these, so entrance animations (which only transform) never force a repaint.
    property real screenX: 0
    property real screenY: 0
    property real screenW: 1
    property real screenH: 1
    property Item frost: null            // Image item holding the pre-blurred wallpaper
    readonly property bool frostReady: frost !== null && frost.status === Image.Ready

    default property alias content: contentItem.data

    // soft layered shadow
    Repeater {
        model: glass.shadow ? 3 : 0
        Rectangle {
            property real spread: (index + 1) * (theme ? theme.s(7) : 7)
            x: -spread
            y: -spread + (theme ? theme.s(10) : 10)
            width: glass.width + spread * 2
            height: glass.height + spread * 2
            radius: glass.radius + spread * 0.8
            color: Qt.rgba(0, 0.03, 0.02, 0.085)
        }
    }

    Canvas {
        id: surface
        anchors.fill: parent
        renderTarget: Canvas.Image

        Connections {
            target: glass
            function onFrostReadyChanged() { surface.requestPaint() }
            function onScreenXChanged() { surface.requestPaint() }
            function onScreenYChanged() { surface.requestPaint() }
            function onScreenWChanged() { surface.requestPaint() }
            function onScreenHChanged() { surface.requestPaint() }
            function onRadiusChanged() { surface.requestPaint() }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        // Canvas can only draw images it has loaded itself (by URL).
        readonly property url frostUrl: glass.frost ? glass.frost.source : ""
        onFrostUrlChanged: if (frostUrl.toString().length > 0) loadImage(frostUrl)
        onImageLoaded: requestPaint()
        Component.onCompleted: {
            if (frostUrl.toString().length > 0) loadImage(frostUrl)
            requestPaint()
        }

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height
            var r = Math.min(glass.radius, w / 2, h / 2)

            function path(inset) {
                var i = inset, rr = Math.max(0, r - inset)
                ctx.beginPath()
                ctx.moveTo(i + rr, i)
                ctx.arcTo(w - i, i, w - i, h - i, rr)
                ctx.arcTo(w - i, h - i, i, h - i, rr)
                ctx.arcTo(i, h - i, i, i, rr)
                ctx.arcTo(i, i, w - i, i, rr)
                ctx.closePath()
            }

            ctx.save()
            path(0)
            ctx.clip()

            // frosted backdrop: same crop as the wallpaper (PreserveAspectCrop)
            var frostOk = glass.frostReady && frostUrl.toString().length > 0 && isImageLoaded(frostUrl)
            if (frostOk) {
                var iw = glass.frost.implicitWidth, ih = glass.frost.implicitHeight
                if (iw > 0 && ih > 0) {
                    var sc = Math.max(glass.screenW / iw, glass.screenH / ih)
                    var offX = (glass.screenW - iw * sc) / 2, offY = (glass.screenH - ih * sc) / 2
                    ctx.drawImage(frostUrl, (glass.screenX - offX) / sc, (glass.screenY - offY) / sc, w / sc, h / sc, 0, 0, w, h)
                }
            }

            // forest tint: darker toward the bottom for text contrast
            var tint = ctx.createLinearGradient(0, 0, 0, h)
            var t = glass.tintStrength
            tint.addColorStop(0, Qt.rgba(0.063, 0.200, 0.165, Math.min(1, (frostOk ? 0.55 : 0.80) * t)))
            tint.addColorStop(1, Qt.rgba(0.016, 0.086, 0.071, Math.min(1, (frostOk ? 0.74 : 0.90) * t)))
            ctx.fillStyle = tint
            ctx.fillRect(0, 0, w, h)

            // top sheen
            var sheen = ctx.createLinearGradient(0, 0, 0, h * 0.5)
            sheen.addColorStop(0, "rgba(255,255,255,0.10)")
            sheen.addColorStop(1, "rgba(255,255,255,0)")
            ctx.fillStyle = sheen
            ctx.fillRect(0, 0, w, h * 0.5)

            // faint emerald bloom in the upper corner
            var bloom = ctx.createRadialGradient(w * 0.15, 0, 0, w * 0.15, 0, Math.max(w, h) * 0.8)
            bloom.addColorStop(0, "rgba(46,204,113,0.13)")
            bloom.addColorStop(1, "rgba(46,204,113,0)")
            ctx.fillStyle = bloom
            ctx.fillRect(0, 0, w, h)
            ctx.restore()

            // hairline border + inner highlight
            ctx.lineWidth = 1
            path(0.5)
            var edge = ctx.createLinearGradient(0, 0, 0, h)
            edge.addColorStop(0, "rgba(150,255,205,0.42)")
            edge.addColorStop(0.5, "rgba(120,240,185,0.20)")
            edge.addColorStop(1, "rgba(120,240,185,0.12)")
            ctx.strokeStyle = edge
            ctx.stroke()
            path(1.5)
            ctx.strokeStyle = "rgba(255,255,255,0.045)"
            ctx.stroke()
        }
    }

    Item { id: contentItem; anchors.fill: parent }
}
