import QtQuick 2.15

Item {
    id: brand

    property Theme theme
    property bool showTagline: true
    property real logoSize: theme ? theme.s(46) : 46

    implicitWidth: content.implicitWidth
    implicitHeight: content.implicitHeight

    Column {
        id: content
        anchors.centerIn: parent
        spacing: theme ? theme.s(3) : 3

        width: Math.max(lockup.implicitWidth, taglineText.implicitWidth)

        // Logo and title form one horizontal brand lockup.
        Row {
            id: lockup
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: theme ? theme.s(7) : 7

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

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: "Viron OS"
                color: theme ? theme.textPrimary : "white"
                font.pixelSize: theme ? theme.fontTitle : 26
                font.weight: Font.DemiBold
            }
        }

        // Tagline is centred beneath the complete logo-and-title group.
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
