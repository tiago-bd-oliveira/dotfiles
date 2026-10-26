pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Pending package updates (official, AUR, flatpak), from
// scripts/system-update.sh. Checked at startup and hourly; the script
// re-triggers a check through IPC when an upgrade's terminal closes.
Singleton {
    id: root

    property int official: 0
    property int aur: 0
    property int flatpak: 0
    readonly property int total: official + aur + flatpak
    readonly property bool checking: check.running

    readonly property string script: Quickshell.shellPath("scripts/system-update.sh")

    function refresh() {
        check.running = true;
    }

    // Opens a terminal with the upgrade, or notifies if there's nothing to do
    function upgrade() {
        Quickshell.execDetached(["bash", script, "up"]);
    }

    Process {
        id: check

        // The script's own output is waybar JSON; the counts it caches are
        // simpler to read back: "<official> <aur> <flatpak>"
        command: ["sh", "-c", "bash \"$0\" >/dev/null; cat \"${XDG_RUNTIME_DIR:-/tmp}/quickshell-system-update.count\"", root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                const [o, a, f] = text.trim().split(/\s+/).map(Number);
                if ([o, a, f].some(isNaN))
                    return;
                root.official = o;
                root.aur = a;
                root.flatpak = f;
            }
        }
    }

    Timer {
        interval: 60 * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    // qs ipc call updates refresh
    IpcHandler {
        target: "updates"

        function refresh(): void {
            root.refresh();
        }
    }
}
