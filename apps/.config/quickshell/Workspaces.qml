import QtQuick
import Quickshell.Hyprland

// Workspaces 1-5 are always shown (like waybar's persistent-workspaces), plus
// any higher ones that exist. hyprland.lua is a Lua config, so dispatches use
// the hl.dsp.* syntax rather than the old "workspace N" strings.
Pill {
    id: root

    readonly property int count: Math.max(5, ...Hyprland.workspaces.values.map(w => w.id))

    padding: 6
    spacing: 4

    Repeater {
        model: root.count

        Rectangle {
            id: dot

            required property int index
            readonly property int wsId: index + 1
            readonly property bool focused: Hyprland.focusedWorkspace?.id === wsId
            readonly property bool exists: Hyprland.workspaces.values.some(w => w.id === wsId)

            anchors.verticalCenter: parent.verticalCenter
            width: focused ? 28 : 16
            height: 16
            radius: 8
            color: focused ? Theme.accent : mouse.containsMouse ? Theme.hover : "transparent"

            Behavior on width {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }
            }

            BarText {
                anchors.centerIn: parent
                text: dot.wsId
                font.pixelSize: Theme.fontSize - 1
                color: dot.focused ? Theme.fgOnAccent : dot.exists ? Theme.fg : Theme.dim
            }

            MouseArea {
                id: mouse

                anchors.fill: parent
                hoverEnabled: true
                onClicked: Hyprland.dispatch(`hl.dsp.focus({ workspace = ${dot.wsId} })`)
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => Hyprland.dispatch(`hl.dsp.focus({ workspace = "${event.angleDelta.y > 0 ? "e-1" : "e+1"}" })`)
    }
}
