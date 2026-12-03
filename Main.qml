import QtQuick 2.15
import "components"

/*
 * Viron OS - Emerald Glass SDDM theme
 * Qt Quick 2.15 / SDDM 0.19+. Only core QtQuick is used (no Controls, no Layouts,
 * no GraphicalEffects), so it needs no extra QML modules on the target system.
 *
 * Responsive model
 *   wide     three panels: system + power | authentication | users
 *   compact  authentication + users, clock and power move to a top bar
 *   stacked  narrow or portrait: users become a strip above the authentication panel
 * Each mode derives its own density unit `u` from the real screen size; nothing is
 * scaled with a global transform, and panel contents are laid out from their own size.
 */
Item {
    id: root

    width: 1280
    height: 720
    focus: true

    // --------------------------------------------------------------------------------
    // configuration (theme.conf)
    // --------------------------------------------------------------------------------
    readonly property string configBackground: (typeof config !== "undefined" && config.background) ? String(config.background) : ""
    readonly property url wallpaper: Qt.resolvedUrl(configBackground.length > 0 ? configBackground : "assets/viron-wallpaper.jpg")
    // The frosted twin only matches the bundled wallpaper; a custom background still gets tinted glass.
    readonly property bool bundledWallpaper: configBackground.length === 0 || /viron-wallpaper\.jpg$/.test(configBackground)
    readonly property bool showSystemInfo: !(typeof config !== "undefined" && String(config.showSystemInfo).toLowerCase() === "false")
    readonly property url frostSource: bundledWallpaper ? Qt.resolvedUrl("assets/viron-wallpaper-frost.jpg") : ""

    // --------------------------------------------------------------------------------
    // responsive model
    // --------------------------------------------------------------------------------
    function clamp(v, lo, hi) { return Math.max(lo, Math.min(hi, v)) }

    readonly property real uWide: clamp(Math.min(height / 940, width * 0.95 / 1060), 0.5, 2.8)
    readonly property bool portrait: height > width * 1.2 && width < 1000
    readonly property string mode: portrait ? "stacked" : (uWide >= 0.76 ? "wide" : (width >= 760 ? "compact" : "stacked"))
    readonly property real u: mode === "wide" ? uWide
                            : mode === "compact" ? clamp(Math.min(height / 660, width / 900), 0.7, 1.7)
                            : clamp(Math.min(height / 820, width / 520), 0.7, 1.4)

    Theme { id: theme; u: root.u }

    readonly property int userCount: usersPanel.count
    readonly property bool showStrip: mode === "stacked" && userCount > 1

    readonly property var lay: {
        var s = theme.s
        var W = width, H = height
        var m = Math.round(s(22)), g = s(14)
        var o = {}
        o.selH = s(46)
        o.selW = Math.min(W - 2 * m, s(340))
        o.selY = H - o.selH - Math.max(s(18), H * 0.035)
        o.selX = (W - o.selW) / 2

        if (mode === "wide") {
            o.headY = Math.max(s(16), H * 0.035)
            o.headH = s(54)
            var top = o.headY + o.headH + s(10), bottom = o.selY - s(10)
            var ch = Math.min(s(520), Math.max(s(300), bottom - top - s(20)))
            var sh = ch * 0.94
            var cw = s(400), sw = s(300)
            var gx = (W - (2 * sw + cw + 2 * g)) / 2
            var cy = top + Math.max(0, (bottom - top - ch) / 2)
            o.auth = Qt.rect(gx + sw + g, cy, cw, ch)
            o.left = Qt.rect(gx, cy + (ch - sh) / 2, sw, sh)
            o.right = Qt.rect(gx + sw + g + cw + g, cy + (ch - sh) / 2, sw, sh)
        } else if (mode === "compact") {
            o.barY = Math.max(s(12), H * 0.02)
            o.barH = s(64)
            var top2 = o.barY + o.barH + s(10), bottom2 = o.selY - s(12)
            var ch2 = Math.min(s(400), Math.max(s(260), bottom2 - top2 - s(16)))
            var cw2 = Math.min(s(380), (W - 2 * m - g) * 0.6)
            var uw2 = Math.min(s(260), W - 2 * m - g - cw2)
            var gx2 = (W - (cw2 + g + uw2)) / 2
            var cy2 = top2 + Math.max(0, (bottom2 - top2 - ch2) / 2)
            o.auth = Qt.rect(gx2, cy2, cw2, ch2)
            o.right = Qt.rect(gx2 + cw2 + g, cy2, uw2, ch2)
        } else {
            o.barY = Math.max(s(12), H * 0.02)
            o.barH = s(64)
            var cursor = o.barY + o.barH + s(10)
            if (showStrip) {
                o.strip = Qt.rect(m, cursor, W - 2 * m, s(96))
                cursor += s(96) + s(12)
            }
            var bottom3 = o.selY - s(12)
            var ch3 = Math.min(s(400), Math.max(s(280), bottom3 - cursor - s(8)))
            var cw3 = Math.min(W - 2 * m, s(420))
            o.auth = Qt.rect((W - cw3) / 2, cursor + Math.max(0, (bottom3 - cursor - ch3) / 2), cw3, ch3)
        }
        return o
    }

    // --------------------------------------------------------------------------------
    // state
    // --------------------------------------------------------------------------------
    property date now: new Date()
    property int selectedIndex: (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property string selectedName: ""
    property string selectedRealName: ""
    property string selectedIcon: ""
    property int sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property bool loginBusy: false
    property string statusText: ""
    property string statusKind: ""
    property bool exiting: false
    property real exitOverlayOpacity: 0
    readonly property bool capsOn: typeof keyboard !== "undefined" && keyboard.capsLock === true
    readonly property bool hasSession: sessionSelector.count > 0

    function setStatus(kind, text) { statusKind = kind; statusText = text }

    function selectUser(index, name, realName, icon) {
        var changed = name !== selectedName
        selectedIndex = index
        selectedName = name
        selectedRealName = realName
        selectedIcon = icon
        if (changed) {
            auth.passwordField.clear()
            setStatus("", "")
            auth.pulse()
        }
    }

    function tryLogin() {
        if (loginBusy || selectedName.length === 0 || auth.passwordField.text.length === 0) return
        if (!hasSession) { setStatus("error", "No desktop session is installed."); return }
        loginBusy = true
        setStatus("", "")
        sddm.login(selectedName, auth.passwordField.text, sessionIndex)
    }

    // a caps-lock warning only while it matters
    onCapsOnChanged: {
        if (capsOn && statusKind === "") setStatus("warning", "Caps Lock is on")
        else if (!capsOn && statusKind === "warning") setStatus("", "")
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.loginBusy = false
            root.setStatus("error", "Incorrect password. Please try again.")
            auth.shake()
            auth.passwordField.selectAll()
            auth.focusPassword()
        }
        function onLoginSucceeded() {
            root.setStatus("info", "Welcome")
            panelEntrance.stop()
            panelExit.start()
        }
    }

    // one clock timer, aligned to the minute
    Timer {
        id: clockTimer
        repeat: true
        running: true
        interval: 60000 - (new Date().getTime() % 60000) + 40
        onTriggered: {
            root.now = new Date()
            interval = 60000 - (root.now.getTime() % 60000) + 40
        }
    }

    // V2 header/footer entrance remains independent.
    property real intro: 0
    NumberAnimation { id: introAnim; target: root; property: "intro"; from: 0; to: 1; duration: 1100; running: true }

    function stage(delay, span) {
        var t = clamp((intro - delay) / span, 0, 1)
        return 1 - Math.pow(1 - t, 3)
    }

    readonly property real sHead: stage(0.00, 0.50)
    readonly property real sFoot: stage(0.45, 0.50)

    // V1 entrance choreography, using V2's existing responsive geometry.
    property real centerScale: 0.035
    property real centerOpacity: 0
    property real sideProgress: 0
    property real sideOpacity: 0

    SequentialAnimation {
        id: panelEntrance
        running: true

        // Phase 1: the central authentication panel emerges from depth.
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "centerScale"
                from: 0.035
                to: 1.0
                duration: 720
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: root
                property: "centerOpacity"
                from: 0
                to: 1
                duration: 420
                easing.type: Easing.OutQuad
            }
        }

        // Phase 2: side panels emerge from behind the centre.
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "sideProgress"
                from: 0
                to: 1
                duration: 580
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: root
                property: "sideOpacity"
                from: 0
                to: 1
                duration: 420
                easing.type: Easing.OutQuad
            }
        }
    }

    // Exit choreography: reverse the existing entrance sequence.
    SequentialAnimation {
        id: panelExit

        // Phase 1: retract both side panels behind authentication.
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "sideProgress"
                to: 0
                duration: 160
                easing.type: Easing.InOutCubic
            }

            NumberAnimation {
                target: root
                property: "sideOpacity"
                to: 0
                duration: 160
                easing.type: Easing.InOutQuad
            }
        }

        // Phase 2: retreat the central authentication panel.
        ParallelAnimation {
            NumberAnimation {
                target: root
                property: "centerScale"
                to: 0.035
                duration: 190
                easing.type: Easing.InOutCubic
            }

            NumberAnimation {
                target: root
                property: "centerOpacity"
                to: 0
                duration: 190
                easing.type: Easing.InOutQuad
            }
        }

        // Phase 3: final dark transition.
        NumberAnimation {
            target: root
            property: "exitOverlayOpacity"
            to: 1
            duration: 100
            easing.type: Easing.InOutQuad
        }

        // Notify the daemon only after the complete 450ms choreography.
        onFinished: {
            if (primaryScreen)
                sddm.exitAnimationFinished()
        }
    }

    // --------------------------------------------------------------------------------
    // backdrop
    // --------------------------------------------------------------------------------
    Image {
        id: wall
        anchors.fill: parent
        source: root.wallpaper
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: false
        cache: true
    }

    Image {
        id: frostImage
        visible: false
        source: root.frostSource
        asynchronous: false
        cache: true
    }

    // legibility scrim and vignette
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.0, 0.07, 0.055, 0.58) }
            GradientStop { position: 0.45; color: Qt.rgba(0.0, 0.07, 0.055, 0.16) }
            GradientStop { position: 1.0; color: Qt.rgba(0.0, 0.05, 0.04, 0.55) }
        }
    }

    // --------------------------------------------------------------------------------
    // header (wide)
    // --------------------------------------------------------------------------------
    BrandHeader {
        objectName: "brandHeader"
        visible: root.mode === "wide"
        theme: theme
        x: (root.width - width) / 2
        y: root.lay.headY !== undefined ? root.lay.headY : 0
        width: implicitWidth
        height: root.lay.headH !== undefined ? root.lay.headH : 0
        opacity: root.sHead
        transform: Translate { y: -(1 - root.sHead) * theme.s(14) }
    }

    // --------------------------------------------------------------------------------
    // top bar (compact / stacked): clock, brand, power
    // --------------------------------------------------------------------------------
    Item {
        id: topBar
        objectName: "topBar"
        visible: root.mode !== "wide"
        x: Math.round(theme.s(22))
        y: root.lay.barY !== undefined ? root.lay.barY : 0
        width: root.width - 2 * Math.round(theme.s(22))
        height: root.lay.barH !== undefined ? root.lay.barH : 0
        opacity: root.sHead
        transform: Translate { y: -(1 - root.sHead) * theme.s(14) }

        ClockBlock {
            theme: theme
            now: root.now
            compact: true
            showDate: root.mode === "compact"
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
        }
        BrandHeader {
            visible: root.mode === "compact" || root.width > theme.s(560)
            theme: theme
            showTagline: false
            logoSize: theme.s(34)
            anchors.centerIn: parent
            // never collide with the clock or the power row
            opacity: (x > theme.s(250) && x + width < topBar.width - theme.s(230)) ? 1 : 0
        }
        PowerRow {
            theme: theme
            namePrefix: "bar_"
            compact: true
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: implicitWidth
            height: implicitHeight
        }
    }

    // --------------------------------------------------------------------------------
    // left panel: clock, system information, power (wide only)
    // --------------------------------------------------------------------------------
    GlassPanel {
        id: leftPanel
        objectName: "leftPanel"
        visible: root.mode === "wide"
        theme: theme
        frost: frostImage
        screenW: root.width; screenH: root.height
        screenX: x; screenY: y
        x: root.lay.left ? root.lay.left.x : 0
        y: root.lay.left ? root.lay.left.y : 0
        width: root.lay.left ? root.lay.left.width : 10
        height: root.lay.left ? root.lay.left.height : 10
        z: 1
        opacity: root.sideOpacity
        transform: Translate {
            x: root.mode === "wide"
               ? (1 - root.sideProgress)
                 * (root.lay.auth.x
                    + (root.lay.auth.width - leftPanel.width) / 2
                    - leftPanel.x)
               : 0
        }

        readonly property real pad: theme.s(26)

        Item {
            anchors.fill: parent
            anchors.margins: leftPanel.pad

            ClockBlock {
                id: bigClock
                theme: theme
                now: root.now
                width: parent.width
                anchors.top: parent.top
            }

            Text {
                id: hostText
                anchors.top: bigClock.bottom
                anchors.topMargin: theme.s(8)
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: typeof sddm !== "undefined" && sddm.hostName ? sddm.hostName : ""
                color: theme.textMuted
                font.pixelSize: theme.fontCaption
                font.letterSpacing: theme.s(1.2)
            }

            Rectangle {
                id: divider
                anchors.top: hostText.bottom
                anchors.topMargin: theme.s(14)
                width: parent.width
                height: 1
                color: theme.hairline
            }

            Text {
                id: powerHint
                anchors.bottom: powerRow.top
                anchors.bottomMargin: theme.s(8)
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                elide: Text.ElideRight
                text: powerRow.hint
                color: theme.textMuted
                font.pixelSize: theme.fontCaption
                opacity: powerRow.hint.length > 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 120 } }
            }

            PowerRow {
                id: powerRow
                theme: theme
                fillWidth: parent.width
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                width: parent.width
                height: implicitHeight
            }

            Item {
                id: meterArea
                visible: root.showSystemInfo
                anchors.top: divider.bottom
                anchors.topMargin: theme.s(14)
                anchors.bottom: powerHint.top
                anchors.bottomMargin: theme.s(8)
                width: parent.width
                clip: true

                SystemMeters {
                    theme: theme
                    telemetry: telemetry
                    width: parent.width
                    anchors.verticalCenter: parent.verticalCenter
                    detailed: meterArea.height > theme.s(210)
                }
            }
        }
    }

    Telemetry { id: telemetry; active: root.mode === "wide" && root.showSystemInfo }

    // --------------------------------------------------------------------------------
    // authentication panel
    // --------------------------------------------------------------------------------
    GlassPanel {
        id: authPanel
        objectName: "authPanel"
        theme: theme
        frost: frostImage
        radius: theme.s(26)
        screenW: root.width; screenH: root.height
        screenX: x; screenY: y
        x: root.lay.auth.x
        y: root.lay.auth.y
        width: root.lay.auth.width
        height: root.lay.auth.height
        z: 2
        opacity: root.centerOpacity
        scale: root.centerScale
        transformOrigin: Item.Center

        AuthPanel {
            id: auth
            anchors.fill: parent
            theme: theme
            userName: root.selectedName
            userRealName: root.selectedRealName
            userIcon: root.selectedIcon
            busy: root.loginBusy
            canSubmit: root.selectedName.length > 0 && root.hasSession
            statusText: root.statusText
            statusKind: root.statusKind
            capsOn: root.capsOn
            tabTarget: usersPanel
            onSubmit: root.tryLogin()
        }
    }

    // --------------------------------------------------------------------------------
    // users panel (wide / compact: side panel, stacked: strip)
    // --------------------------------------------------------------------------------
    GlassPanel {
        id: usersGlass
        objectName: "usersGlass"
        visible: root.mode !== "stacked" || root.showStrip
        theme: theme
        frost: frostImage
        radius: theme.s(root.mode === "stacked" ? 20 : 22)
        screenW: root.width; screenH: root.height
        screenX: x; screenY: y
        readonly property rect r: root.mode === "stacked" ? (root.lay.strip ? root.lay.strip : Qt.rect(0, 0, 10, 10)) : (root.lay.right ? root.lay.right : Qt.rect(0, 0, 10, 10))
        x: r.x; y: r.y; width: r.width; height: r.height
        z: 1
        opacity: root.sideOpacity
        transform: Translate {
            x: root.mode === "stacked" ? 0
               : (1 - root.sideProgress)
                 * (root.lay.auth.x
                    + (root.lay.auth.width - usersGlass.width) / 2
                    - usersGlass.x)

            y: root.mode === "stacked" && root.lay.strip !== undefined
               ? (1 - root.sideProgress)
                 * (root.lay.auth.y
                    + (root.lay.auth.height - usersGlass.height) / 2
                    - usersGlass.y)
               : 0
        }

        UsersPanel {
            id: usersPanel
            anchors.fill: parent
            anchors.margins: theme.s(root.mode === "stacked" ? 10 : 20)
            theme: theme
            strip: root.mode === "stacked"
            currentIndex: root.selectedIndex
            KeyNavigation.tab: sessionSelector
            KeyNavigation.backtab: auth.passwordField
            onUserPicked: root.selectUser(index, name, realName, icon)
            onDelegateReady: if (index === root.selectedIndex && root.selectedName.length === 0) root.selectUser(index, name, realName, icon)
            onConfirmed: auth.focusPassword()
        }
    }

    // --------------------------------------------------------------------------------
    // the one session selector
    // --------------------------------------------------------------------------------
    MouseArea {
        anchors.fill: parent
        z: 40
        enabled: sessionSelector.open
        onClicked: sessionSelector.open = false
    }

    SessionSelector {
        id: sessionSelector
        objectName: "sessionSelector"
        theme: theme
        x: root.lay.selX
        y: root.lay.selY
        width: root.lay.selW
        height: root.lay.selH
        z: 50
        currentIndex: root.sessionIndex
        opacity: root.sFoot
        transform: Translate { y: (1 - root.sFoot) * theme.s(14) }
        KeyNavigation.backtab: usersPanel
        onPicked: root.sessionIndex = index
        onClosed: auth.focusPassword()
    }

    // --------------------------------------------------------------------------------
    // keyboard: typing anywhere goes to the password field
    // --------------------------------------------------------------------------------
    Keys.onPressed: {
        if (sessionSelector.open || auth.passwordField.input.activeFocus) return
        var mods = event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)
        if (!mods && event.text.length === 1 && event.text.charCodeAt(0) >= 32) {
            auth.focusPassword()
            auth.passwordField.insertText(event.text)
            event.accepted = true
        }
    }

    // fade out after a successful login so the session start feels intentional
    Rectangle {
        anchors.fill: parent
        z: 200
        color: "#020b09"
        opacity: root.exitOverlayOpacity
        visible: opacity > 0
    }

    Component.onCompleted: {
        if (!hasSession) setStatus("error", "No desktop session is installed.")
        auth.focusPassword()
    }
}
