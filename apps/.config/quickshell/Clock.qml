import QtQuick
import Quickshell

// Plain time.
Pill {
    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    BarText {
        text: "󱑂 " + Qt.formatDateTime(clock.date, "HH:mm")
    }
}
