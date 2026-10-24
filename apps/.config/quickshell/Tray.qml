import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// StatusNotifierItem tray (nm-applet, blueman, udiskie, ...). Left click
// activates, middle click is the secondary action, right click opens the menu.
Pill {
    id: root

    visible: SystemTray.items.values.length > 0
    spacing: 8

    Repeater {
        model: SystemTray.items

        MouseArea {
            id: icon

            required property SystemTrayItem modelData

            anchors.verticalCenter: parent.verticalCenter
            width: 16
            height: 16
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && !modelData.onlyMenu)
                    modelData.activate();
                else if (mouse.button === Qt.MiddleButton)
                    modelData.secondaryActivate();
                else if (modelData.hasMenu)
                    menu.open();
            }
            onWheel: wheel => modelData.scroll(wheel.angleDelta.y, false)

            IconImage {
                anchors.fill: parent
                source: icon.modelData.icon
            }

            QsMenuAnchor {
                id: menu

                menu: icon.modelData.menu
                anchor.item: icon
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }
        }
    }
}
