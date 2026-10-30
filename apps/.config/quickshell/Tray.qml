import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets

// StatusNotifierItem tray (nm-applet, blueman, udiskie, ...) plus the system
// update button, collapsed behind a chevron by default; clicking it slides the
// icons out. On an icon, left click activates (Spotify: shows/minimizes to
// tray), middle click is the secondary action, right click opens the menu.
Pill {
    id: root

    property bool expanded: false

    spacing: 0
    // The drawer below animates its own width; this pill tracks it exactly,
    // so the bar makes room for the icons in the same frame they appear
    animateWidth: false

    Item {
        id: drawer

        anchors.verticalCenter: parent.verticalCenter
        // Icons plus a gap before the chevron; 0 hides them
        width: root.expanded ? icons.implicitWidth + 8 : 0
        height: Theme.pillHeight
        visible: width > 0
        clip: true

        Behavior on width {
            NumberAnimation {
                duration: 200
                easing.type: Easing.OutCubic
            }
        }

        // Pinned to the chevron side, so the icons slide out from it
        Row {
            id: icons

            anchors {
                right: parent.right
                rightMargin: 8
                verticalCenter: parent.verticalCenter
            }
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
                        if (mouse.button === Qt.LeftButton && spotifyOpener.menu)
                            spotifyOpener.children.values.find(e => e.text === "Minimize to Tray" || e.text === "Show Spotify")?.triggered();
                        else if (mouse.button === Qt.LeftButton && !modelData.onlyMenu)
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

                    // Spotify has no Activate handler, only menu entries. Its menu
                    // lists just one of these at a time (hidden entries are
                    // skipped), so left click toggles the window and the music
                    // keeps playing
                    QsMenuOpener {
                        id: spotifyOpener

                        menu: icon.modelData.id === "spotify-client" ? icon.modelData.menu : null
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

            UpdatesIcon {}
        }
    }

    BarText {
        // Points the way the icons will move: out to the left, back to the right
        text: root.expanded ? "" : "" // nf-fa-chevron_right / chevron_left
        color: chevron.containsMouse ? Theme.fg : Theme.dim
        font.pixelSize: Theme.fontSize - 2

        MouseArea {
            id: chevron

            anchors.fill: parent
            anchors.margins: -6
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.expanded = !root.expanded
        }

        // Updates are waiting behind the collapsed drawer
        Rectangle {
            visible: !root.expanded && Updates.total > 0
            anchors {
                left: parent.right
                leftMargin: 1
                bottom: parent.top
                bottomMargin: -4
            }
            width: 5
            height: 5
            radius: 2.5
            color: Theme.accent
        }
    }
}
