import QtQuick
import Quickshell

Pill {
    color: Theme.accent
    spacing: 12

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    BarText {
        text: "󱑂 " + Qt.formatDateTime(clock.date, "HH:mm")
        color: Theme.fgOnAccent
    }

    BarText {
        text: "󰨳 " + Qt.formatDateTime(clock.date, "ddd dd MMM")
        color: Theme.fgOnAccent
    }
}
