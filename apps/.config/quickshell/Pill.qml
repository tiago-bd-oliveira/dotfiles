import QtQuick

// Rounded background that sizes itself to a row of children.
Rectangle {
    default property alias content: row.data
    property alias spacing: row.spacing
    property int padding: 10

    anchors.verticalCenter: parent?.verticalCenter
    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.pillHeight
    radius: height / 2
    color: Theme.tier1

    Behavior on implicitWidth {
        NumberAnimation {
            duration: 150
            easing.type: Easing.OutCubic
        }
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 8
    }
}
