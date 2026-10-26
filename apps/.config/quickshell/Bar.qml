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
    // The window holds room above and/or below the bar's body for the waving
    // edges (Theme.waveEdge), and all of it is reserved (exclusive zone
    // defaults to the window height), so the waves never leave the screen or
    // cover windows.
    margins {
        top: Theme.barMargin
        left: Theme.barMargin
        right: Theme.barMargin
    }
    implicitHeight: Theme.waveRoomTop + Theme.barHeight + Theme.waveRoomBottom
    // The window is see-through so the wave's shape (and rounded corners) show;
    // BarWave paints the solid background
    color: "transparent"

    BarWave {
        anchors.fill: parent
    }

    Item {
        y: Theme.waveRoomTop
        width: parent.width
        height: Theme.barHeight

        Row {
            anchors {
                left: parent.left
                leftMargin: 5
                verticalCenter: parent.verticalCenter
            }
            height: parent.height
            spacing: 6

            Clock {}
            WindowTitle {}
        }

        Workspaces {
            anchors.centerIn: parent
        }

        Row {
            anchors {
                right: parent.right
                rightMargin: 8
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
}
