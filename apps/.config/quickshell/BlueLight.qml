import QtQuick
import Quickshell
import Quickshell.Wayland

// Blue light filter icon. Left click opens the settings popup, right click
// toggles the filter, scrolling nudges the temperature.
BarText {
    id: root

    text: Sunset.running ? "󰅶" + (Sunset.temperature > 0 ? " " + Sunset.temperature + "K" : "") : "󰅴"
    color: Sunset.running ? Theme.warning : Theme.dim

    MouseArea {
        anchors.fill: parent
        anchors.margins: -4
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                Sunset.setRunning(!Sunset.running);
            else
                popup.toggle();
        }
        onWheel: wheel => {
            if (Sunset.running)
                Sunset.setTemperature(Math.max(Sunset.minTemperature, Math.min(Sunset.maxTemperature, Sunset.temperature + (wheel.angleDelta.y > 0 ? 100 : -100))));
        }
    }

    Connections {
        target: Sunset

        function onPopupRequested() {
            popup.toggle();
        }
    }

    // While open, the popup is a transparent full-screen overlay, so a click
    // anywhere outside the card (bar included) closes it. HyprlandFocusGrab
    // didn't fire for a popup attached to the bar, and this doesn't depend on
    // that protocol.
    PanelWindow {
        id: popup

        // Screen x of the icon's center; the bar spans the full width minus
        // its side margins, so that's the only offset from screen coordinates
        property real iconX: 0

        function toggle() {
            if (!visible)
                iconX = Theme.barMargin + root.mapToItem(null, root.width / 2, 0).x;
            visible = !visible;
        }

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        // Same monitor as the bar that was clicked
        screen: root.QsWindow.window?.screen ?? null
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "quickshell-popup"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        color: "transparent"
        visible: false
        onVisibleChanged: if (visible) Sunset.refresh()

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onClicked: popup.visible = false
        }

        Rectangle {
            x: Math.max(8, Math.min(parent.width - width - 8, popup.iconX - width / 2))
            // Below the lowest point the bottom wave can reach
            y: Theme.barMargin + Theme.waveRoomTop + Theme.barHeight + Theme.waveRoomBottom + 4
            width: 320
            height: content.implicitHeight + 32
            radius: 16
            color: Theme.bg
            border.width: 1
            border.color: Theme.tier3

            focus: true
            Keys.onEscapePressed: popup.visible = false

            // Swallows clicks on the card's empty space so they don't reach
            // the close-on-click area behind it
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
            }

            Column {
                id: content

                anchors {
                    fill: parent
                    margins: 16
                }
                spacing: 14

                // == Header: title, status and on/off switch ==
                Item {
                    width: parent.width
                    height: Math.max(heading.height, toggle.height)

                    Column {
                        id: heading

                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        PopupText {
                            text: "Blue light filter"
                            font.bold: true
                            font.pixelSize: Theme.fontSize + 2
                        }

                        PopupText {
                            color: Theme.dim
                            text: Sunset.running ? (Sunset.manual ? "On · manual" : "On · following schedule") : Sunset.paused ? "Off · back on at " + Qt.formatTime(Sunset.resumeAt, "HH:mm") : "Off"
                        }
                    }

                    Rectangle {
                        id: toggle

                        anchors {
                            right: parent.right
                            verticalCenter: parent.verticalCenter
                        }
                        width: 44
                        height: 24
                        radius: 12
                        color: Sunset.running ? Theme.accent : Theme.tier3

                        Rectangle {
                            x: Sunset.running ? parent.width - width - 3 : 3
                            anchors.verticalCenter: parent.verticalCenter
                            width: 18
                            height: 18
                            radius: 9
                            color: Sunset.running ? Theme.fgOnAccent : Theme.fg

                            Behavior on x {
                                NumberAnimation {
                                    duration: 150
                                    easing.type: Easing.OutCubic
                                }
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Sunset.setRunning(!Sunset.running)
                        }
                    }
                }

                // == Slider and presets, only usable while the daemon runs ==
                Column {
                    width: parent.width
                    spacing: 14
                    enabled: Sunset.running
                    opacity: enabled ? 1 : 0.4

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 150
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 6

                        Item {
                            width: parent.width
                            height: tempLabel.height

                            PopupText {
                                id: tempLabel

                                text: "󰖨  Temperature"
                            }

                            PopupText {
                                anchors.right: parent.right
                                text: Math.round(tempSlider.shown) + "K"
                                font.bold: true
                            }
                        }

                        BarSlider {
                            id: tempSlider

                            width: parent.width
                            from: Sunset.minTemperature
                            to: Sunset.maxTemperature
                            stepSize: 100
                            value: Sunset.temperature
                            onMoved: v => Sunset.setTemperature(v)
                            // Roughly what the screen looks like at each end
                            trackGradient: Gradient {
                                orientation: Gradient.Horizontal

                                GradientStop {
                                    position: 0
                                    color: "#ff7a2e"
                                }

                                GradientStop {
                                    position: 0.5
                                    color: "#ffc58a"
                                }

                                GradientStop {
                                    position: 1
                                    color: "#e6efff"
                                }
                            }
                        }

                        Item {
                            width: parent.width
                            height: warmLabel.height

                            PopupText {
                                id: warmLabel

                                text: "Warmer"
                                color: Theme.dim
                                font.pixelSize: Theme.fontSize - 2
                            }

                            PopupText {
                                anchors.right: parent.right
                                text: "Cooler"
                                color: Theme.dim
                                font.pixelSize: Theme.fontSize - 2
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: 6

                        Repeater {
                            model: [
                                {
                                    label: "Candle",
                                    kelvin: 2000
                                },
                                {
                                    label: "Warm",
                                    kelvin: 3000
                                },
                                {
                                    label: "Soft",
                                    kelvin: 4500
                                }
                            ]

                            Rectangle {
                                required property var modelData
                                readonly property bool current: Sunset.manual && Sunset.temperature === modelData.kelvin

                                width: (parent.width - 6 * 3) / 4
                                height: 28
                                radius: 14
                                color: current ? Theme.accent : presetMouse.containsMouse ? Theme.hover : Theme.tier2

                                PopupText {
                                    anchors.centerIn: parent
                                    text: parent.modelData.label
                                    color: parent.current ? Theme.fgOnAccent : Theme.fg
                                    font.pixelSize: Theme.fontSize - 1
                                }

                                MouseArea {
                                    id: presetMouse

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Sunset.setTemperature(parent.modelData.kelvin)
                                }
                            }
                        }

                        // Drops the manual values and goes back to hyprsunset.conf
                        Rectangle {
                            width: (parent.width - 6 * 3) / 4
                            height: 28
                            radius: 14
                            color: !Sunset.manual ? Theme.accent : scheduleMouse.containsMouse ? Theme.hover : Theme.tier2

                            PopupText {
                                anchors.centerIn: parent
                                text: "󰃰 Auto"
                                color: !Sunset.manual ? Theme.fgOnAccent : Theme.fg
                                font.pixelSize: Theme.fontSize - 1
                            }

                            MouseArea {
                                id: scheduleMouse

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Sunset.followSchedule()
                            }
                        }
                    }
                }
            }
        }
    }
}
