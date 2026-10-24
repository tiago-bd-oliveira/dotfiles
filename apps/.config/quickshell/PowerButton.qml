import QtQuick
import Quickshell

// Opens wleave, same command as SUPER+Q in hyprland.lua.
Pill {
    id: root

    padding: 9
    color: mouse.containsMouse ? Theme.hover : Theme.accent

    BarText {
        text: "\uf011" // nf-fa-power_off
        color: mouse.containsMouse ? Theme.fg : Theme.fgOnAccent
    }

    MouseArea {
        id: mouse

        parent: root
        anchors.fill: parent
        hoverEnabled: true
        onClicked: Quickshell.execDetached(["sh", "-c", "gdbus call --session --dest sh.natty.Wleave --object-path /sh/natty/Wleave --method org.freedesktop.Application.Activate '{}' || wleave"])
    }
}
