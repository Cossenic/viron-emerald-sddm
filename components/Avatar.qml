import QtQuick 2.15

// Circular avatar. The photo is clipped to a true circle (centre-crop, like
// PreserveAspectCrop) using a Canvas, which works with every scene-graph backend.
// Falls back to initials, or a user glyph, when there is no usable picture.
Item {
    id: avatar

    property Theme theme
    property url source: ""
    property string label: ""
    property bool selected: false
    property real ringWidth: theme ? theme.s(2) : 2

    // SDDM hands every user without a picture its stock silhouette (".../faces/.face.icon"),
    // a near-invisible dark shape. Treat it as "no picture" and show initials instead.
    readonly property bool isStockFace: /\/faces\/\.face\.icon$/.test(String(source))
    readonly property bool imageReady: probe.status === Image.Ready && !isStockFace
    readonly property string initials: {
        var words = label.trim().split(/\s+/).filter(function (w) { return w.length > 0 })
        if (words.length === 0) return ""
        var a = words[0].charAt(0)
        var b = words.length > 1 ? words[words.length - 1].charAt(0) : ""
        return (a + b).toUpperCase()
    }

    implicitWidth: 64
    implicitHeight: 64

    Image {
        id: probe
        visible: false
        source: avatar.isStockFace ? "" : avatar.source
        asynchronous: true
        cache: true
        sourceSize: Qt.size(512, 512)
        onStatusChanged: face.requestPaint()
    }

    // backing disc
    Rectangle {
        anchors.fill: parent
        anchors.margins: avatar.ringWidth + 1
        radius: width / 2
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#1C5C45" }
            GradientStop { position: 1.0; color: "#0B3226" }
        }
    }

    Text {
        anchors.centerIn: parent
        visible: !avatar.imageReady && avatar.initials.length > 0
        text: avatar.initials
        color: theme ? theme.accentBright : "white"
        font.pixelSize: avatar.height * 0.36
        font.weight: Font.DemiBold
    }

    Icon {
        anchors.centerIn: parent
        visible: !avatar.imageReady && avatar.initials.length === 0
        name: "user"
        size: avatar.height * 0.5
        color: theme ? theme.accentBright : "white"
    }

    Canvas {
        id: face
        anchors.fill: parent
        anchors.margins: avatar.ringWidth + 1
        // always visible: a hidden Canvas silently drops paint requests (it draws nothing until a photo exists)
        renderTarget: Canvas.Image
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        // Canvas can only draw images it has loaded itself (by URL).
        readonly property url photo: avatar.isStockFace ? "" : avatar.source
        onPhotoChanged: if (photo.toString().length > 0) loadImage(photo)
        Component.onCompleted: if (photo.toString().length > 0) loadImage(photo)
        onImageLoaded: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height
            ctx.beginPath()
            ctx.arc(w / 2, h / 2, Math.min(w, h) / 2, 0, 2 * Math.PI)
            ctx.closePath()
            ctx.clip()
            if (probe.status === Image.Ready && probe.implicitWidth > 0 && probe.implicitHeight > 0
                    && photo.toString().length > 0 && isImageLoaded(photo)) {
                var iw = probe.implicitWidth, ih = probe.implicitHeight
                var sc = Math.max(w / iw, h / ih)
                ctx.drawImage(photo, (w - iw * sc) / 2, (h - ih * sc) / 2, iw * sc, ih * sc)
            }
        }
    }

    // ring
    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: avatar.ringWidth
        border.color: theme ? (avatar.selected ? theme.accent : theme.alpha(theme.accent, 0.45)) : "green"
        Behavior on border.color { ColorAnimation { duration: 160 } }
    }
}
