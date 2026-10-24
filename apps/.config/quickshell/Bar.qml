import QtQuick
import Quickshell

PanelWindow {
    id: bar

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    color: Theme.bg

    Row {
        anchors {
            left: parent.left
            leftMargin: 6
            verticalCenter: parent.verticalCenter
        }
        height: parent.height
        spacing: 6

        Workspaces {}
        WindowTitle {}
    }

    Row {
        anchors.centerIn: parent
        height: parent.height
        spacing: 6

        SysStats {}
        Clock {}
    }

    Row {
        anchors {
            right: parent.right
            rightMargin: 6
            verticalCenter: parent.verticalCenter
        }
        height: parent.height
        spacing: 6

        Media {}
        Tray {}
        Controls {}
        PowerButton {}
    }
}
