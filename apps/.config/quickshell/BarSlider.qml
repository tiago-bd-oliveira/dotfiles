import QtQuick

// Horizontal slider. `value` is only read; drags and scrolls emit moved(v) and
// the owner writes the new value back, so external updates never fight a drag.
Item {
    id: root

    property real from: 0
    property real to: 1
    property real stepSize: 0
    property real value: 0
    // Optional track fill, e.g. a color ramp; otherwise the filled part is accent
    property Gradient trackGradient: null

    readonly property bool pressed: mouse.pressed
    property real dragValue: 0
    readonly property real shown: pressed ? dragValue : value
    readonly property real position: Math.max(0, Math.min(1, (shown - from) / (to - from)))

    signal moved(real value)

    implicitWidth: 200
    implicitHeight: 20

    function snap(v) {
        v = Math.max(from, Math.min(to, v));
        return stepSize > 0 ? from + Math.round((v - from) / stepSize) * stepSize : v;
    }

    function moveTo(v) {
        v = snap(v);
        dragValue = v;
        if (v !== value)
            moved(v);
    }

    Rectangle {
        id: track

        anchors.verticalCenter: parent.verticalCenter
        width: parent.width
        height: 6
        radius: 3
        color: Theme.tier3
        gradient: root.trackGradient
    }

    Rectangle {
        visible: root.trackGradient === null
        anchors.verticalCenter: parent.verticalCenter
        width: handle.x + handle.width / 2
        height: 6
        radius: 3
        color: Theme.accent
    }

    Rectangle {
        id: handle

        anchors.verticalCenter: parent.verticalCenter
        x: root.position * (root.width - width)
        width: root.pressed ? 18 : 16
        height: width
        radius: width / 2
        color: Theme.fg
        border.width: 3
        border.color: Theme.bg

        Behavior on width {
            NumberAnimation {
                duration: 100
            }
        }
    }

    MouseArea {
        id: mouse

        anchors.fill: parent
        preventStealing: true
        cursorShape: Qt.PointingHandCursor

        function valueAt(x) {
            return root.from + (x - handle.width / 2) / (root.width - handle.width) * (root.to - root.from);
        }

        onPressed: mouse => root.moveTo(valueAt(mouse.x))
        onPositionChanged: mouse => root.moveTo(valueAt(mouse.x))
        onWheel: wheel => {
            const step = root.stepSize > 0 ? root.stepSize : (root.to - root.from) / 20;
            root.dragValue = root.value;
            root.moveTo(root.value + (wheel.angleDelta.y > 0 ? step : -step));
        }
    }
}
