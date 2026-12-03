import QtQuick 2.15

Item {
    id: brand

    property Theme theme
    property bool showTagline: true
    property real logoSize: theme ? theme.s(46) : 46

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    Row {
        id: row
        anchors.centerIn: parent
        spacing: theme ? theme.s(14) : 14

        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: brand.logoSize
            height: brand.logoSize
            source: "../assets/logo.png"
            fillMode: Image.PreserveAspectFit
            smooth: true
            mipmap: true
            sourceSize: Qt.size(256, 256)
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(titleText.implicitWidth, taglineText.implicitWidth)
            spacing: theme ? theme.s(3) : 3

            Text {
                id: titleText
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Viron OS"
                color: theme ? theme.textPrimary : "white"
                font.pixelSize: theme ? theme.fontTitle : 26
                font.weight: Font.DemiBold
            }

            Text {
                id: taglineText
                width: parent.width
                visible: brand.showTagline
                horizontalAlignment: Text.AlignHCenter
                text: "THE SECURE CHOICE FOR ENTERPRISE POWER"
                color: theme ? theme.textSecondary : "white"
                font.pixelSize: theme ? theme.fontCaption : 11
                font.letterSpacing: theme ? theme.s(1.6) : 1.6
            }
        }
    }
}
