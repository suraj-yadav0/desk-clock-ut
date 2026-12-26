import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: orbitalRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property real maxRingBox: Math.min(width * 0.95, height * 0.94)
    readonly property real ringBox: Math.max(Math.min(120, maxRingBox), Math.min(maxRingBox, Math.min(width * 0.86, height * 0.84) * clockState.clockScale))

    Item {
        anchors.centerIn: parent
        width: Math.max(80, orbitalRoot.ringBox)
        height: width

        Canvas {
            id: ringCanvas
            anchors.fill: parent

            Connections {
                target: clockState
                function onNowChanged() { ringCanvas.requestPaint(); }
                function onEffectiveFgChanged() { ringCanvas.requestPaint(); }
                function onEffectiveMinChanged() { ringCanvas.requestPaint(); }
                function onEffectiveAccentChanged() { ringCanvas.requestPaint(); }
                function onOrbitalThickRingChanged() { ringCanvas.requestPaint(); }
                function onAnalogSecondsModeChanged() { ringCanvas.requestPaint(); }
                function onShowSecondsChanged() { ringCanvas.requestPaint(); }
                function onUse24hChanged() { ringCanvas.requestPaint(); }
            }
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                if (width <= 0 || height <= 0) return;

                var cx = width / 2;
                var cy = height / 2;
                var maxR = Math.min(cx, cy) * 0.92;
                var lineW = Math.max(4, maxR * (clockState.orbitalThickRing ? 0.075 : 0.042));
                var gap = lineW * 1.48;

                var now = clockState.now;
                var ms = clockState.analogSecondsMode === "smooth" ? now.getMilliseconds() : 0;
                var sec = now.getSeconds() + ms / 1000.0;
                var min = now.getMinutes() + sec / 60.0;
                var hrFrac = clockState.use24h ? ((now.getHours() + min / 60.0) / 24.0) : (((now.getHours() % 12) + min / 60.0) / 12.0);

                var rings = [
                    { radius: maxR - gap * 2, frac: hrFrac, color: clockState.effectiveFg },
                    { radius: maxR - gap, frac: min / 60.0, color: clockState.effectiveMin }
                ];
                if (clockState.showSeconds) {
                    rings.push({ radius: maxR, frac: sec / 60.0, color: clockState.effectiveAccent });
                }

                for (var i = 0; i < rings.length; i++) {
                    var rg = rings[i];
                    if (rg.radius <= lineW) continue;

                    // Track
                    ctx.beginPath();
                    ctx.arc(cx, cy, rg.radius, 0, Math.PI * 2);
                    ctx.strokeStyle = Helpers.rgbaCss(rg.color, 0.14);
                    ctx.lineWidth = lineW;
                    ctx.stroke();

                    // Active arc
                    var startA = -Math.PI / 2;
                    var endA = startA + Math.max(0.015, rg.frac) * Math.PI * 2;
                    ctx.beginPath();
                    ctx.arc(cx, cy, rg.radius, startA, endA);
                    ctx.strokeStyle = rg.color;
                    ctx.lineWidth = lineW;
                    ctx.lineCap = "round";
                    ctx.stroke();

                    // Tip bead
                    var tx = cx + Math.cos(endA) * rg.radius;
                    var ty = cy + Math.sin(endA) * rg.radius;
                    ctx.beginPath();
                    ctx.arc(tx, ty, lineW * 0.62, 0, Math.PI * 2);
                    ctx.fillStyle = clockState.effectiveBg;
                    ctx.fill();
                    ctx.beginPath();
                    ctx.arc(tx, ty, lineW * 0.36, 0, Math.PI * 2);
                    ctx.fillStyle = rg.color;
                    ctx.fill();
                }
            }
        }

        Column {
            visible: clockState.orbitalShowCenter
            anchors.centerIn: parent
            spacing: 2

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: parts.hourStr + ":" + parts.minStr
                color: clockState.effectiveFg
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(20, orbitalRoot.ringBox * 0.18)
                font.weight: Font.Bold
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: (clockState.showSeconds ? parts.secStr + "s  " : "") + (clockState.use24h ? "" : parts.ampm)
                visible: clockState.showSeconds || !clockState.use24h
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(10, orbitalRoot.ringBox * 0.068)
                font.bold: true
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: parts.dateText.split(",")[0].toUpperCase()
                color: clockState.effectiveMin
                opacity: 0.85
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(10, orbitalRoot.ringBox * 0.065)
                font.weight: Font.Medium
                font.letterSpacing: 1.0
            }
        }
    }
}
