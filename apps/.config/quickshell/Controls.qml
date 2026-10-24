import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

// Blue light filter, volume, brightness and battery.
Pill {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property UPowerDevice battery: UPower.displayDevice
    property int brightness: -1

    color: Theme.tier2
    spacing: 12

    function icon(icons, fraction) {
        return icons[Math.min(icons.length - 1, Math.floor(fraction * icons.length))];
    }

    PwObjectTracker {
        objects: [root.sink]
    }

    BlueLight {}

    // == Volume: click mutes, scroll changes, right click opens pavucontrol ==
    BarText {
        readonly property real volume: root.sink?.audio?.volume ?? 0
        readonly property bool muted: root.sink?.audio?.muted ?? false

        visible: root.sink !== null
        text: (muted ? "󰝟" : root.icon(["󰕿", "󰖀", "󰕾"], volume)) + " " + Math.round(volume * 100) + "%"
        color: muted ? Theme.dim : Theme.fg

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: mouse => {
                if (mouse.button === Qt.RightButton)
                    Quickshell.execDetached(["pavucontrol"]);
                else
                    root.sink.audio.muted = !root.sink.audio.muted;
            }
            onWheel: wheel => {
                const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                root.sink.audio.volume = Math.max(0, Math.min(1, root.sink.audio.volume + step));
            }
        }
    }

    // == Brightness: scroll changes (same steps as the XF86 keys) ==
    Process {
        id: readBrightness

        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: root.brightness = parseInt(text.split(",")[3]) || -1
        }
    }

    Process {
        id: setBrightness

        onExited: readBrightness.running = true
    }

    Timer {
        interval: 2000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: readBrightness.running = true
    }

    BarText {
        visible: root.brightness >= 0
        text: root.icon(["󰃞", "󰃟", "󰃝", "󰃠"], root.brightness / 100) + " " + root.brightness + "%"

        MouseArea {
            anchors.fill: parent
            onWheel: wheel => {
                setBrightness.command = ["brightnessctl", "-e4", "-n2", "set", wheel.angleDelta.y > 0 ? "5%+" : "5%-"];
                setBrightness.running = true;
            }
        }
    }

    // == Battery ==
    BarText {
        readonly property real charge: root.battery?.percentage ?? 0
        readonly property bool charging: root.battery?.state === UPowerDeviceState.Charging
        readonly property bool full: root.battery?.state === UPowerDeviceState.FullyCharged

        visible: root.battery?.isLaptopBattery ?? false
        text: (charging ? "󱘖" : full ? "󱃌" : root.icon(["󰁻", "󰁼", "󰁽", "󰁾", "󰁿", "󰂀", "󰂁", "󰂂"], charge)) + " " + Math.round(charge * 100) + "%"
        color: charging ? Theme.fg : full ? Theme.good : charge <= 0.15 ? Theme.critical : charge <= 0.3 ? Theme.warning : Theme.fg
    }
}
