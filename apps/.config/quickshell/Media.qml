import QtQuick
import Quickshell.Services.Mpris

// Now playing, with cava bars that dance while music plays. Hidden when no
// MPRIS player is around. Left click: play/pause, right: next, middle: previous.
Pill {
    id: root

    readonly property MprisPlayer player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property bool playing: player?.isPlaying ?? false

    visible: player !== null
    spacing: 8

    BarText {
        text: root.playing ? "󰎆" : "󰏤"
        color: root.playing ? Theme.accent : Theme.dim
        scale: 1 + Cava.bass * 0.35

        Behavior on scale {
            NumberAnimation {
                duration: 80
            }
        }
    }

    Visualizer {
        anchors.verticalCenter: parent.verticalCenter
        visible: root.playing
    }

    BarText {
        width: Math.min(implicitWidth, 240)
        elide: Text.ElideRight
        color: root.playing ? Theme.fg : Theme.dim
        text: {
            const p = root.player;
            if (!p)
                return "";
            return p.trackArtist ? `${p.trackArtist} - ${p.trackTitle}` : p.trackTitle || p.identity;
        }
    }

    MouseArea {
        parent: root
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => {
            if (mouse.button === Qt.LeftButton)
                root.player.togglePlaying();
            else if (mouse.button === Qt.RightButton)
                root.player.next();
            else
                root.player.previous();
        }
    }
}
