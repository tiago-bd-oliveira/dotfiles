import QtQuick

// A padded row of children. Transparent by default so modules sit directly on
// the bar; set `color` to draw it as a rounded pill.
Rectangle {
    default property alias content: row.data
    property alias spacing: row.spacing
    property int padding: 10
    // Eases width changes (e.g. a new track title). Off for modules that
    // animate their own contents' width, so the two can't drift apart.
    property bool animateWidth: true

    anchors.verticalCenter: parent?.verticalCenter
    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.pillHeight
    radius: height / 2
    color: "transparent"

    Behavior on implicitWidth {
        enabled: animateWidth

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
