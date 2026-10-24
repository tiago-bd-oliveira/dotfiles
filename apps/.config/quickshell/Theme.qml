pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Colors come from ~/.cache/wal/colors-quickshell.json, written by
// hypr/scripts/wal-engine.py. The file is watched, so a new wallpaper recolors
// the bar live. The defaults below (Catppuccin, same as waybar/theme.css) are
// used until pywal has generated the file.
Singleton {
    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property int fontSize: 12
    readonly property int barHeight: 32
    readonly property int pillHeight: barHeight - 8

    readonly property color bg: colors.bg
    readonly property color fg: colors.fg
    readonly property color tier1: colors.tier1
    readonly property color tier2: colors.tier2
    readonly property color tier3: colors.tier3
    readonly property color hover: colors.hover
    readonly property color accent: colors.accent
    readonly property color fgOnAccent: colors.fgOnAccent
    readonly property color good: colors.good
    readonly property color warning: colors.warning
    readonly property color critical: colors.critical
    readonly property color dim: Qt.alpha(colors.fg, 0.5)

    FileView {
        path: Quickshell.env("HOME") + "/.cache/wal/colors-quickshell.json"
        watchChanges: true
        onFileChanged: reload()

        JsonAdapter {
            id: colors

            property string bg: "#11111b"
            property string fg: "#cdd6f4"
            property string tier1: "#181825"
            property string tier2: "#1e1e2e"
            property string tier3: "#313244"
            property string hover: "#45475a"
            property string accent: "#9399b2"
            property string fgOnAccent: "#11111b"
            property string good: "#a6e3a1"
            property string warning: "#f9e2af"
            property string critical: "#f38ba8"
        }
    }
}
