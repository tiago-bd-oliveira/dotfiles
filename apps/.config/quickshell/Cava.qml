pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris

// Runs cava only while some MPRIS player is playing, and exposes its bars as
// 0..1 values. cava.conf sets raw ascii output: one line per frame, bars
// separated by ';'.
Singleton {
    id: root

    // Taken from cava's output, so changing `bars` in cava.conf just works.
    // The initial value only sizes things until the first frame arrives.
    property int bars: 12
    readonly property bool active: Mpris.players.values.some(p => p.isPlaying)
    property var values: zeros()

    function zeros() {
        return Array(bars).fill(0);
    }

    Process {
        running: root.active
        command: ["cava", "-p", Quickshell.shellPath("cava.conf")]
        onRunningChanged: if (!running) root.values = root.zeros()

        stdout: SplitParser {
            onRead: line => {
                const v = line.split(";").filter(s => s.length > 0).map(s => Number(s) / 100);
                if (v.length === 0 || v.some(isNaN))
                    return;
                if (v.length !== root.bars)
                    root.bars = v.length;
                root.values = v;
            }
        }
    }
}
