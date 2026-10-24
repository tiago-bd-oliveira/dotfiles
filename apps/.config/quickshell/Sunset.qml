pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// State and controls for hyprsunset, shared by the bar icon and its popup.
// "On" means the hyprsunset daemon is running; it starts on its
// hyprsunset.conf schedule, and the temperature can then be overridden over
// its IPC until `reset` (back to the schedule). Turning it off stops the
// daemon for an hour, like waybar's hyprsunset-toggle.sh did.
Singleton {
    id: root

    readonly property int minTemperature: 1500
    readonly property int maxTemperature: 6500

    property bool running: false
    property int temperature: 0
    property date resumeAt: new Date(0)
    property bool paused: false
    // Whether the temperature was set from the bar rather than following
    // hyprsunset.conf. hyprsunset can't report this, so it's tracked here;
    // a fresh daemon always starts on the schedule.
    property bool manual: false

    // Polls that land right after a change would report the old value and
    // make the sliders jump back, so they're ignored for a moment
    property real lastChange: 0

    signal popupRequested

    function refresh() {
        check.running = true;
    }

    function setRunning(on) {
        if (on) {
            Quickshell.execDetached(["hyprsunset"]);
            resume.stop();
            paused = false;
            manual = false;
        } else {
            Quickshell.execDetached(["pkill", "-x", "hyprsunset"]);
            resumeAt = new Date(Date.now() + resume.interval);
            resume.restart();
            paused = true;
        }
        running = on;
        lastChange = Date.now();
        settle.restart();
    }

    function setTemperature(kelvin) {
        temperature = kelvin;
        manual = true;
        lastChange = Date.now();
        apply.restart();
    }

    function followSchedule() {
        Quickshell.execDetached(["hyprctl", "hyprsunset", "reset"]);
        manual = false;
        lastChange = 0;
        settle.restart();
    }

    Process {
        id: check

        // Prints the temperature; exits 1 if the daemon isn't running.
        // The value is optional, as hyprsunset's IPC can be slow to answer
        // right after it starts.
        command: ["sh", "-c", "pgrep -x hyprsunset >/dev/null || exit 1; hyprctl hyprsunset temperature; true"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (Date.now() - root.lastChange < 1500)
                    return;
                const t = parseInt(text);
                if (t > 0)
                    root.temperature = t;
            }
        }
        onExited: code => {
            if (Date.now() - root.lastChange >= 1500)
                root.running = code === 0;
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    // Coalesces slider drags into at most ~20 hyprctl calls a second
    Timer {
        id: apply

        interval: 50
        onTriggered: Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(root.temperature)])
    }

    Timer {
        id: resume

        interval: 60 * 60 * 1000
        onTriggered: if (!root.running) root.setRunning(true)
    }

    // Give hyprsunset a moment to start, exit or reset before re-reading it
    Timer {
        id: settle

        interval: 700
        onTriggered: root.refresh()
    }

    // qs ipc call bluelight toggle | auto | popup | temperature <kelvin>
    IpcHandler {
        target: "bluelight"

        function toggle(): void {
            root.setRunning(!root.running);
        }

        function temperature(kelvin: int): void {
            if (root.running)
                root.setTemperature(Math.max(root.minTemperature, Math.min(root.maxTemperature, kelvin)));
        }

        function auto(): void {
            root.followSchedule();
        }

        function popup(): void {
            root.popupRequested();
        }
    }
}
