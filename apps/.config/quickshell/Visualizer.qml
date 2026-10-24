import QtQuick

// Cava bars, mirrored around the vertical center so they vibrate both ways.
Row {
    id: root

    property int maxHeight: Theme.pillHeight - 6

    height: maxHeight
    spacing: 2

    Repeater {
        model: Cava.bars

        Rectangle {
            required property int index

            anchors.verticalCenter: parent.verticalCenter
            width: 3
            height: Math.max(2, Cava.values[index] * root.maxHeight)
            radius: 1.5
            color: Theme.accent

            Behavior on height {
                NumberAnimation {
                    duration: 60
                }
            }
        }
    }
}
