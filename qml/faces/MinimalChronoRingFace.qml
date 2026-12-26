import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: ringFaceRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string shapePref: clockState.chronoRingShape || "auto"
    readonly property bool isStadium: {
        if (shapePref === "stadium") return true;
        if (shapePref === "circle") return false;
        return !compactMode && width > height * 1.32;
    }

    readonly property real boxW: isStadium
        ? Math.min(width * 0.96, Math.max(120, width * 0.88 * Math.min(1.08, clockState.clockScale)))
        : Math.min(width * 0.96, height * 0.94, Math.max(120, Math.min(width * 0.86, height * 0.86) * clockState.clockScale))
    readonly property real boxH: isStadium
        ? Math.min(height * 0.94, Math.max(100, height * 0.86 * Math.min(1.08, clockState.clockScale)))
        : boxW

    readonly property real centerDigitPx: Math.min(boxW * 0.24, boxH * 0.42)

    Item {
        id: trackBox
        anchors.centerIn: parent
        width: Math.min(ringFaceRoot.width * 0.96, ringFaceRoot.boxW)
        height: Math.min(ringFaceRoot.height * 0.94, ringFaceRoot.boxH)

        Canvas {
            id: chronoRingCanvas
            anchors.fill: parent

            Connections {
                target: clockState
                function onNowChanged() { chronoRingCanvas.requestPaint(); }
                function onEffectiveFgChanged() { chronoRingCanvas.requestPaint(); }
                function onEffectiveMinChanged() { chronoRingCanvas.requestPaint(); }
                function onEffectiveAccentChanged() { chronoRingCanvas.requestPaint(); }
                function onAnalogSecondsModeChanged() { chronoRingCanvas.requestPaint(); }
                function onChronoRingShapeChanged() { chronoRingCanvas.requestPaint(); }
            }
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                if (width <= 0 || height <= 0) return;

                var now = clockState.now;
                var ms = clockState.analogSecondsMode === "smooth" ? now.getMilliseconds() : 0;
                var sec = now.getSeconds() + ms / 1000.0;
                var min = now.getMinutes() + sec / 60.0;
                var secFrac = sec / 60.0;
                var minFrac = min / 60.0;

                var fg = clockState.effectiveFg;
                var minCol = clockState.effectiveMin;
                var accent = clockState.effectiveAccent;

                var minDim = Math.min(width, height);
                var strokeW = Math.max(5, minDim * (ringFaceRoot.compactMode ? 0.042 : 0.036));
                var inset = strokeW * 1.1;

                if (!ringFaceRoot.isStadium) {
                    var cx = width / 2;
                    var cy = height / 2;
                    var r = Math.min(cx, cy) - inset;
                    if (r <= strokeW * 2) return;

                    // Outer tick ring (hidden in compactMode for clean legibility)
                    if (!ringFaceRoot.compactMode) {
                        for (var i = 0; i < 60; i++) {
                            var ta = (i * Math.PI) / 30 - Math.PI / 2;
                            var isMaj = (i % 5 === 0);
                            var r0 = r - strokeW * (isMaj ? 1.55 : 1.15);
                            var r1 = r - strokeW * 0.72;
                            ctx.beginPath();
                            ctx.moveTo(cx + Math.cos(ta) * r0, cy + Math.sin(ta) * r0);
                            ctx.lineTo(cx + Math.cos(ta) * r1, cy + Math.sin(ta) * r1);
                            ctx.strokeStyle = Helpers.rgbaCss(fg, isMaj ? 0.48 : 0.2);
                            ctx.lineWidth = isMaj ? 2 : 1;
                            ctx.stroke();
                        }
                    }

                    // Minute inner hairline track
                    var rMin = r - strokeW * 1.85;
                    ctx.beginPath();
                    ctx.arc(cx, cy, rMin, 0, Math.PI * 2);
                    ctx.strokeStyle = Helpers.rgbaCss(minCol, 0.14);
                    ctx.lineWidth = Math.max(2, strokeW * 0.36);
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.arc(cx, cy, rMin, -Math.PI / 2, -Math.PI / 2 + Math.max(0.015, minFrac) * Math.PI * 2);
                    ctx.strokeStyle = minCol;
                    ctx.lineWidth = Math.max(2, strokeW * 0.36);
                    ctx.lineCap = "round";
                    ctx.stroke();

                    // Main seconds progress track
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.strokeStyle = Helpers.rgbaCss(fg, 0.12);
                    ctx.lineWidth = strokeW;
                    ctx.stroke();

                    var endA = -Math.PI / 2 + Math.max(0.01, secFrac) * Math.PI * 2;
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, -Math.PI / 2, endA);
                    ctx.strokeStyle = accent;
                    ctx.lineWidth = strokeW;
                    ctx.lineCap = "round";
                    ctx.stroke();

                    // Tip glow bead
                    var tx = cx + Math.cos(endA) * r;
                    var ty = cy + Math.sin(endA) * r;
                    ctx.beginPath();
                    ctx.arc(tx, ty, strokeW * 0.72, 0, Math.PI * 2);
                    ctx.fillStyle = fg;
                    ctx.fill();
                    return;
                }

                // Stadium (full-bleed rounded perimeter track for wide landscape solo mode)
                var w = width - inset * 2;
                var h = height - inset * 2;
                var rad = Math.min(w, h) / 2;
                var x0 = inset;
                var y0 = inset;

                function traceStadium(px, py, pw, ph, pr) {
                    var straightTop = pw - pr * 2;
                    var straightSide = ph - pr * 2;
                    var pts = [];
                    var segs = 120;
                    // Build clockwise perimeter starting at top-center
                    var perim = straightTop * 2 + straightSide * 2 + Math.PI * 2 * pr;
                    for (var s = 0; s <= segs; s++) {
                        var d = (s / segs) * perim;
                        var ptX = px + pw / 2;
                        var ptY = py;
                        var halfTop = straightTop / 2;
                        if (d <= halfTop) {
                            ptX = px + pw / 2 + d;
                            ptY = py;
                        } else if (d <= halfTop + (Math.PI / 2) * pr) {
                            var a1 = -Math.PI / 2 + (d - halfTop) / pr;
                            ptX = px + pw - pr + Math.cos(a1) * pr;
                            ptY = py + pr + Math.sin(a1) * pr;
                        } else if (d <= halfTop + (Math.PI / 2) * pr + straightSide) {
                            ptX = px + pw;
                            ptY = py + pr + (d - halfTop - (Math.PI / 2) * pr);
                        } else if (d <= halfTop + Math.PI * pr + straightSide) {
                            var a2 = (d - halfTop - (Math.PI / 2) * pr - straightSide) / pr;
                            ptX = px + pw - pr + Math.cos(a2) * pr;
                            ptY = py + ph - pr + Math.sin(a2) * pr;
                        } else if (d <= halfTop + Math.PI * pr + straightSide + straightTop) {
                            ptX = px + pw - pr - (d - halfTop - Math.PI * pr - straightSide);
                            ptY = py + ph;
                        } else if (d <= halfTop + Math.PI * 1.5 * pr + straightSide + straightTop) {
                            var a3 = Math.PI / 2 + (d - halfTop - Math.PI * pr - straightSide - straightTop) / pr;
                            ptX = px + pr + Math.cos(a3) * pr;
                            ptY = py + ph - pr + Math.sin(a3) * pr;
                        } else if (d <= halfTop + Math.PI * 1.5 * pr + straightSide * 2 + straightTop) {
                            ptX = px;
                            ptY = py + ph - pr - (d - halfTop - Math.PI * 1.5 * pr - straightSide - straightTop);
                        } else if (d <= halfTop + Math.PI * 2 * pr + straightSide * 2 + straightTop) {
                            var a4 = Math.PI + (d - halfTop - Math.PI * 1.5 * pr - straightSide * 2 - straightTop) / pr;
                            ptX = px + pr + Math.cos(a4) * pr;
                            ptY = py + pr + Math.sin(a4) * pr;
                        } else {
                            var rem = d - (halfTop + Math.PI * 2 * pr + straightSide * 2 + straightTop);
                            ptX = px + pr + rem;
                            ptY = py;
                        }
                        pts.push([ptX, ptY]);
                    }
                    return pts;
                }

                var outerPts = traceStadium(x0, y0, w, h, rad);
                var innerGap = strokeW * 1.4;
                var innerPts = traceStadium(x0 + innerGap, y0 + innerGap, Math.max(20, w - innerGap * 2), Math.max(20, h - innerGap * 2), Math.max(10, rad - innerGap));

                function strokePoly(pts, endIdx, col, lw) {
                    ctx.beginPath();
                    for (var i = 0; i <= endIdx; i++) {
                        if (i === 0) ctx.moveTo(pts[i][0], pts[i][1]);
                        else ctx.lineTo(pts[i][0], pts[i][1]);
                    }
                    ctx.strokeStyle = col;
                    ctx.lineWidth = lw;
                    ctx.lineCap = "round";
                    ctx.lineJoin = "round";
                    ctx.stroke();
                }

                // Minute inner stadium track
                strokePoly(innerPts, innerPts.length - 1, Helpers.rgbaCss(minCol, 0.14), Math.max(2, strokeW * 0.36));
                var minEnd = Math.max(1, Math.round(minFrac * (innerPts.length - 1)));
                strokePoly(innerPts, minEnd, minCol, Math.max(2, strokeW * 0.36));

                // Outer seconds stadium track
                strokePoly(outerPts, outerPts.length - 1, Helpers.rgbaCss(fg, 0.12), strokeW);
                var secEnd = Math.max(1, Math.round(secFrac * (outerPts.length - 1)));
                strokePoly(outerPts, secEnd, accent, strokeW);

                var tip = outerPts[secEnd];
                ctx.beginPath();
                ctx.arc(tip[0], tip[1], strokeW * 0.72, 0, Math.PI * 2);
                ctx.fillStyle = fg;
                ctx.fill();
            }
        }

        // Bold center readout
        Column {
            anchors.centerIn: parent
            width: trackBox.width * 0.76
            spacing: ringFaceRoot.compactMode ? units.gu(0.4) : units.gu(0.8)
            transformOrigin: Item.Center
            scale: Math.min(1.0, (trackBox.width * 0.78) / Math.max(1, implicitWidth), (trackBox.height * 0.76) / Math.max(1, implicitHeight))

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Math.max(4, ringFaceRoot.centerDigitPx * 0.05)

                StylizedClockText {
                    id: crHour
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.hourStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveFg
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(42, ringFaceRoot.centerDigitPx * 1.15)
                    fontWeight: Font.Black
                    letterSpacing: -ringFaceRoot.centerDigitPx * 0.03
                }

                Text {
                    anchors.verticalCenter: crHour.verticalCenter
                    text: ":"
                    color: clockState.effectiveAccent
                    opacity: (!clockState.blinkColon || parts.seconds % 2 === 0) ? 1.0 : 0.22
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(38, ringFaceRoot.centerDigitPx * 1.05)
                    font.weight: Font.Light
                }

                StylizedClockText {
                    anchors.verticalCenter: crHour.verticalCenter
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(42, ringFaceRoot.centerDigitPx * 1.15)
                    fontWeight: Font.Bold
                    letterSpacing: -ringFaceRoot.centerDigitPx * 0.03
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(1.0)

                Rectangle {
                    height: units.gu(3.0)
                    width: crDate.implicitWidth + units.gu(2.2)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveFg, 0.09)
                    Text {
                        id: crDate
                        anchors.centerIn: parent
                        text: parts.dateText + (clockState.use24h ? "" : ("  |  " + parts.ampm))
                        color: clockState.effectiveFg
                        opacity: 0.84
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(11, Math.min(16, trackBox.height * 0.048))
                        font.weight: Font.Medium
                    }
                }

                Rectangle {
                    visible: clockState.showSeconds
                    height: units.gu(3.0)
                    width: crSec.implicitWidth + units.gu(1.8)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveAccent, 0.2)
                    Text {
                        id: crSec
                        anchors.centerIn: parent
                        text: parts.secStr + "s"
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Mono"
                        font.pixelSize: Math.max(11, Math.min(16, trackBox.height * 0.048))
                        font.bold: true
                    }
                }
            }
        }
    }
}
