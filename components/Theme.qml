import QtQuick 2.15

// Design tokens for the Emerald Glass theme. One instance lives in Main.qml and is
// handed to every component, so colours, sizes and type scale stay consistent.
QtObject {
    id: theme

    // Layout density unit. 1.0 corresponds to a ~940 px tall screen. Set by Main.qml.
    property real u: 1.0

    function s(v) { return v * u }
    function px(v, min) { return Math.max(min === undefined ? 0 : min, Math.round(v * u)) }
    function alpha(c, a) { return Qt.rgba(c.r, c.g, c.b, a) }

    // ---- palette --------------------------------------------------------------
    readonly property color accent: "#2ECC71"          // Viron green
    readonly property color accentBright: "#62E8A0"
    readonly property color accentDeep: "#18A25A"
    readonly property color teal: "#19B9A0"
    readonly property color cyan: "#52D6D0"
    readonly property color textOnAccent: "#04241A"

    readonly property color textPrimary: "#F2FFF8"
    readonly property color textSecondary: "#C6DED2"
    readonly property color textMuted: "#92B3A3"
    readonly property color danger: "#FF8A8A"
    readonly property color warning: "#F5C45E"

    // ---- glass ----------------------------------------------------------------
    readonly property color glassTop: Qt.rgba(0.063, 0.200, 0.165, 0.60)
    readonly property color glassBottom: Qt.rgba(0.016, 0.086, 0.071, 0.80)
    readonly property color glassEdge: Qt.rgba(0.46, 0.95, 0.70, 0.30)
    readonly property color glassHighlight: Qt.rgba(1, 1, 1, 0.12)
    readonly property color fieldFill: Qt.rgba(0.01, 0.07, 0.055, 0.55)
    readonly property color hairline: Qt.rgba(0.70, 1, 0.85, 0.16)
    readonly property color hoverFill: Qt.rgba(0.30, 0.85, 0.55, 0.16)
    readonly property color pressFill: Qt.rgba(0.30, 0.85, 0.55, 0.28)
    readonly property color selectFill: Qt.rgba(0.18, 0.80, 0.44, 0.24)

    // ---- type scale -------------------------------------------------------------
    readonly property int fontCaption: px(11.5, 11)
    readonly property int fontSmall: px(13, 12)
    readonly property int fontBody: px(15, 13)
    readonly property int fontLead: px(17, 14)
    readonly property int fontTitle: px(26, 17)
    readonly property int fontClock: px(72, 38)

    // ---- motion -----------------------------------------------------------------
    readonly property int fast: 120
    readonly property int normal: 200
}
