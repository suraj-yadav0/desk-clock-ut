import QtQuick 2.15

Canvas {
    id: segCanvas
    property string digit: "8"
    property color onColor: "#38F5D4"
    property color offColor: Qt.rgba(onColor.r, onColor.g, onColor.b, 0.09)
    property bool slanted: true

    // Bitmask: A(top), B(top-right), C(bot-right), D(bot), E(bot-left), F(top-left), G(mid)
    readonly property var segmentMap: ({
        "0": [1, 1, 1, 1, 1, 1, 0],
        "1": [0, 1, 1, 0, 0, 0, 0],
        "2": [1, 1, 0, 1, 1, 0, 1],
        "3": [1, 1, 1, 1, 0, 0, 1],
        "4": [0, 1, 1, 0, 0, 1, 1],
        "5": [1, 0, 1, 1, 0, 1, 1],
        "6": [1, 0, 1, 1, 1, 1, 1],
        "7": [1, 1, 1, 0, 0, 0, 0],
        "8": [1, 1, 1, 1, 1, 1, 1],
        "9": [1, 1, 1, 1, 0, 1, 1],
        "-": [0, 0, 0, 0, 0, 0, 1],
        " ": [0, 0, 0, 0, 0, 0, 0]
    })

    onDigitChanged: requestPaint()
    onOnColorChanged: requestPaint()
    onSlantedChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        if (width < 12 || height < 20) return;

        var mask = segmentMap[digit] || segmentMap[" "];
        var t = Math.max(4, Math.min(width * 0.19, height * 0.105));
        var gap = Math.max(1.5, t * 0.18);
        var skew = slanted ? width * 0.08 : 0;

        var left = t * 0.6 + skew * 0.5;
        var right = width - t * 0.6 - skew * 0.5;
        var top = t * 0.5;
        var bottom = height - t * 0.5;
        var midY = height / 2;

        function pt(x, y) {
            var norm = (y - midY) / (height / 2);
            return [x - norm * skew * 0.5, y];
        }

        function drawPoly(pts, active) {
            ctx.beginPath();
            var p0 = pt(pts[0][0], pts[0][1]);
            ctx.moveTo(p0[0], p0[1]);
            for (var i = 1; i < pts.length; i++) {
                var p = pt(pts[i][0], pts[i][1]);
                ctx.lineTo(p[0], p[1]);
            }
            ctx.closePath();
            ctx.fillStyle = active ? onColor.toString() : offColor.toString();
            ctx.fill();
        }

        var ht = t * 0.5;
        // A - top
        drawPoly([
            [left + gap, top],
            [left + gap + ht, top - ht],
            [right - gap - ht, top - ht],
            [right - gap, top],
            [right - gap - ht, top + ht],
            [left + gap + ht, top + ht]
        ], mask[0]);

        // G - middle
        drawPoly([
            [left + gap, midY],
            [left + gap + ht, midY - ht],
            [right - gap - ht, midY - ht],
            [right - gap, midY],
            [right - gap - ht, midY + ht],
            [left + gap + ht, midY + ht]
        ], mask[6]);

        // D - bottom
        drawPoly([
            [left + gap, bottom],
            [left + gap + ht, bottom - ht],
            [right - gap - ht, bottom - ht],
            [right - gap, bottom],
            [right - gap - ht, bottom + ht],
            [left + gap + ht, bottom + ht]
        ], mask[3]);

        // F - top left
        drawPoly([
            [left, top + gap],
            [left + ht, top + gap + ht],
            [left + ht, midY - gap - ht],
            [left, midY - gap],
            [left - ht, midY - gap - ht],
            [left - ht, top + gap + ht]
        ], mask[5]);

        // E - bottom left
        drawPoly([
            [left, midY + gap],
            [left + ht, midY + gap + ht],
            [left + ht, bottom - gap - ht],
            [left, bottom - gap],
            [left - ht, bottom - gap - ht],
            [left - ht, midY + gap + ht]
        ], mask[4]);

        // B - top right
        drawPoly([
            [right, top + gap],
            [right + ht, top + gap + ht],
            [right + ht, midY - gap - ht],
            [right, midY - gap],
            [right - ht, midY - gap - ht],
            [right - ht, top + gap + ht]
        ], mask[1]);

        // C - bottom right
        drawPoly([
            [right, midY + gap],
            [right + ht, midY + gap + ht],
            [right + ht, bottom - gap - ht],
            [right, bottom - gap],
            [right - ht, bottom - gap - ht],
            [right - ht, midY + gap + ht]
        ], mask[2]);
    }
}
