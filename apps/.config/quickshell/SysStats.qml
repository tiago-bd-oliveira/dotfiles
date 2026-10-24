import QtQuick
import Quickshell.Io

// CPU temperature, memory and CPU usage, sampled every 3 seconds.
Pill {
    id: root

    property int temp: 0
    property int mem: 0
    property int cpu: 0
    property var lastCpu: null

    color: Theme.tier2
    spacing: 12

    function parse(text) {
        const lines = text.trim().split("\n");

        // /proc/stat "cpu" line: user nice system idle iowait irq softirq steal
        const t = lines[0].split(/\s+/).slice(1, 9).map(Number);
        const total = t.reduce((a, b) => a + b, 0);
        const idle = t[3] + t[4];
        if (lastCpu && total > lastCpu.total)
            cpu = Math.round(100 * (1 - (idle - lastCpu.idle) / (total - lastCpu.total)));
        lastCpu = {
            total,
            idle
        };

        const kb = name => Number(lines.find(l => l.startsWith(name))?.split(/\s+/)[1] ?? 0);
        const memTotal = kb("MemTotal:");
        if (memTotal > 0)
            mem = Math.round(100 * (1 - kb("MemAvailable:") / memTotal));

        const milli = Number(lines.find(l => /^\d+$/.test(l)));
        if (milli > 0)
            temp = Math.round(milli / 1000);
    }

    function stateColor(value, warn, crit) {
        return value >= crit ? Theme.critical : value >= warn ? Theme.warning : Theme.fg;
    }

    Process {
        id: sample

        // Package temperature from the coretemp hwmon (temp1 is "Package id 0")
        command: ["sh", "-c", "head -1 /proc/stat; grep -E '^Mem(Total|Available):' /proc/meminfo; " + "for h in /sys/class/hwmon/hwmon*; do [ \"$(cat $h/name)\" = coretemp ] && cat $h/temp1_input; done; true"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: sample.running = true
    }

    BarText {
        visible: root.temp > 0
        text: (root.temp >= 80 ? "󰸁" : root.temp >= 70 ? "󱃂" : root.temp >= 60 ? "󰔏" : "󱃃") + " " + root.temp + "°C"
        color: root.stateColor(root.temp, 70, 85)
    }

    BarText {
        text: "󰘚 " + root.mem + "%"
        color: root.stateColor(root.mem, 75, 90)
    }

    BarText {
        text: "\uf4bc " + root.cpu + "%" // nf-oct-cpu
        color: root.stateColor(root.cpu, 75, 90)
    }
}
