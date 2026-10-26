import QtQuick

// Tray-style update button, shown among the tray icons. Accent with a count
// when updates are waiting; click opens the upgrade terminal, right click
// re-checks.
MouseArea {
    id: root

    anchors.verticalCenter: parent?.verticalCenter
    implicitWidth: label.implicitWidth
    implicitHeight: 16
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Updates.refresh();
        else
            Updates.upgrade();
    }

    BarText {
        id: label

        anchors.centerIn: parent
        // nf-md-package_up when there's something to do, nf-md-package_check otherwise
        text: Updates.checking && Updates.total === 0 ? "󰇘" : Updates.total > 0 ? "󰞒 " + Updates.total : "󰸟"
        color: root.containsMouse ? Theme.fg : Updates.total > 0 ? Theme.accent : Theme.dim
        font.pixelSize: Theme.fontSize + 2
    }
}
