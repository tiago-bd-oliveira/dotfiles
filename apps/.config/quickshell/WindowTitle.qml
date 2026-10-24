import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

// Icon and title of the focused window.
Pill {
    id: root

    readonly property Toplevel window: ToplevelManager.activeToplevel
    // Reading applications.values makes this re-run once desktop entries finish
    // loading at startup; heuristicLookup alone isn't reactive to that.
    readonly property string iconName: DesktopEntries.applications.values.length && window ? DesktopEntries.heuristicLookup(window.appId)?.icon ?? "" : ""

    spacing: 6

    IconImage {
        anchors.verticalCenter: parent.verticalCenter
        implicitSize: 16
        source: Quickshell.iconPath(root.iconName, true)
        visible: root.iconName !== ""
    }

    BarText {
        width: Math.min(implicitWidth, 360)
        elide: Text.ElideRight
        text: root.window?.title || "Hyprland"
    }
}
