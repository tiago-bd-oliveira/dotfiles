import QtQuick
import QtQuick.Shapes

// The bar's background: a rounded rectangle whose top and/or bottom edge
// (Theme.waveEdge) waves with cava. The displacement adds up two parts:
//  - the spectrum, mirrored from the middle (bass) out to the ends (treble)
//  - a travelling ripple scaled by overall loudness, so the ends move too
// The bar's body spans ceiling..base; the room above/below it is space for
// the waves. When nothing plays the edges settle flat.
Shape {
    id: root

    property int radius: 12
    readonly property real depth: Theme.waveDepth
    readonly property real ceiling: Theme.waveRoomTop
    readonly property real base: Theme.waveRoomTop + Theme.barHeight
    // Boosts the cava levels; values above 1 are clipped
    property real gain: 1.4

    // Smoothed copy of Cava.values, eased every frame so the edges glide
    // instead of jumping at cava's frame rate and decay when playback stops
    property var levels: Array(Cava.bars).fill(0)
    property real loudness: 0
    property real phase: 0

    // The default geometry renderer, antialiased by multisampling. The curve
    // renderer left stray slivers under the edge that flickered as the path
    // was re-tessellated every frame.
    layer.enabled: true
    layer.samples: 4

    // Bar level at u in [0, 1] across the width: mirrored around the center,
    // cosine-interpolated between neighbouring bars
    function levelAt(u) {
        const n = levels.length;
        const pos = Math.abs(u - 0.5) * 2 * (n - 1);
        const i = Math.floor(pos);
        const a = levels[i];
        const b = levels[Math.min(i + 1, n - 1)];
        const t = (1 - Math.cos((pos - i) * Math.PI)) / 2;
        return a + (b - a) * t;
    }

    // Shapes where along the bar the waves happen. sin(pi * u) centers them:
    // full swell in the middle, flat at the ends and corners. Return 1 for
    // waves across the whole width instead.
    function envelope(u) {
        return 1;
    }

    // How far a waving edge is pushed out at x, 0..depth
    function swell(x) {
        const u = x / width;
        const spectrum = levelAt(u);
        const ripple = loudness * (0.5 + 0.5 * Math.sin(2 * Math.PI * (u * 3 - phase)));
        return depth * envelope(u) * Math.min(1, 0.6 * spectrum + 0.4 * ripple);
    }

    function swellTop(x) {
        return Theme.waveTop ? swell(x) : 0;
    }

    function swellBottom(x) {
        return Theme.waveBottom ? swell(x) : 0;
    }

    // Recomputed whenever levels/phase/size change. A waving edge moves up
    // (top) or down (bottom) from the body; a still one is a straight line.
    // The rounded corners ride their edge's wave.
    readonly property string outline: {
        levels;
        phase;
        const r = radius;
        // Inset by half the border so its outer half isn't clipped by the
        // window: x runs i..w, y stays within i..height - i
        const i = border.strokeWidth / 2, w = width - i;
        if (w - i <= 2 * r)
            return "";
        const up = x => Math.max(i, ceiling - swellTop(x));
        const down = x => Math.min(height - i, base + swellBottom(x));
        const tl = up(r), tr = up(w - r), br = down(w - r), bl = down(r);
        let d = `M ${i} ${tl + r} A ${r} ${r} 0 0 1 ${i + r} ${tl}`;
        for (let x = i + r + 8; x < w - r; x += 8)
            d += ` L ${x} ${up(x)}`;
        d += ` L ${w - r} ${tr} A ${r} ${r} 0 0 1 ${w} ${tr + r}`;
        d += ` L ${w} ${br - r} A ${r} ${r} 0 0 1 ${w - r} ${br}`;
        for (let x = w - r - 8; x > i + r; x -= 8)
            d += ` L ${x} ${down(x)}`;
        return d + ` L ${i + r} ${bl} A ${r} ${r} 0 0 1 ${i} ${bl - r} Z`;
    }

    FrameAnimation {
        running: Cava.active || root.loudness > 0.002
        onTriggered: {
            const k = Math.min(1, frameTime * 18);
            // sqrt lifts the quieter treble bands that drive the ends
            // Follows Cava.values' length, so a new bar count in cava.conf
            // resizes this too
            const next = Cava.values.map((t, i) => {
                const v = root.levels[i] ?? 0;
                return v + (Math.min(1, Math.sqrt(t) * root.gain) - v) * k;
            });
            root.loudness = next.reduce((a, b) => a + b, 0) / next.length;
            root.levels = next;
            root.phase = (root.phase + frameTime * 0.35) % 1;
        }
    }

    // Subtle border all the way round, following the waves
    ShapePath {
        id: border

        fillColor: Theme.bg
        strokeColor: Theme.tier3
        strokeWidth: 1.5

        PathSvg {
            path: root.outline
        }
    }
}
