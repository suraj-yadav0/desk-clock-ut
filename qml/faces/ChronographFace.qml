import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: chronoRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property real maxDialSize: Math.min(width * 0.95, height * 0.94)
    readonly property real dialSize: Math.max(Math.min(120, maxDialSize), Math.min(maxDialSize, Math.min(width * 0.86, height * 0.84) * clockState.clockScale))

    Canvas {
        id: chronoCanvas
        anchors.centerIn: parent
        width: Math.max(80, chronoRoot.dialSize)
        height: width

        Connections {
            target: clockState
            function onNowChanged() { chronoCanvas.requestPaint(); }
            function onEffectiveFgChanged() { chronoCanvas.requestPaint(); }
            function onEffectiveMinChanged() { chronoCanvas.requestPaint(); }
            function onEffectiveAccentChanged() { chronoCanvas.requestPaint(); }
            function onChronoBezelStyleChanged() { chronoCanvas.requestPaint(); }
            function onAnalogSecondsModeChanged() { chronoCanvas.requestPaint(); }
        }
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0) return;

            var cx = width / 2;
            var cy = height / 2;
            var r = Math.min(cx, cy) * 0.94;
            var fg = clockState.effectiveFg;
            var minCol = clockState.effectiveMin;
            var accent = clockState.effectiveAccent;
            var bezelStyle = clockState.chronoBezelStyle;

            // Outer bezel & recessed dial
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.fillStyle = Helpers.rgbaCss(fg, 0.04);
            ctx.fill();
            ctx.strokeStyle = Helpers.rgbaCss(fg, 0.35);
            ctx.lineWidth = Math.max(2, r * 0.024);
            ctx.stroke();

            var innerBezelR = r * 0.83;
            ctx.beginPath();
            ctx.arc(cx, cy, innerBezelR, 0, Math.PI * 2);
            ctx.strokeStyle = Helpers.rgbaCss(accent, 0.32);
            ctx.lineWidth = Math.max(1, r * 0.01);
            ctx.stroke();

            // Outer bezel markings
            ctx.fillStyle = Helpers.rgbaCss(fg, 0.72);
            ctx.font = "bold " + Math.max(8, Math.round(r * 0.068)) + "px \"" + clockState.fontFamily + "\"";
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            if (bezelStyle === "compass") {
                var dirs = [[0,"N"],[30,"30"],[60,"60"],[90,"E"],[120,"120"],[150,"150"],[180,"S"],[210,"210"],[240,"240"],[270,"W"],[300,"300"],[330,"330"]];
                for (var d = 0; d < dirs.length; d++) {
                    var da = (dirs[d][0] * Math.PI) / 180 - Math.PI / 2;
                    ctx.fillStyle = dirs[d][0] % 90 === 0 ? accent : Helpers.rgbaCss(fg, 0.7);
                    ctx.fillText(dirs[d][1], cx + Math.cos(da) * r * 0.91, cy + Math.sin(da) * r * 0.91);
                }
            } else if (bezelStyle === "diver") {
                for (var dv = 0; dv < 60; dv += 5) {
                    var dva = (dv * Math.PI) / 30 - Math.PI / 2;
                    ctx.fillStyle = dv === 0 ? accent : Helpers.rgbaCss(fg, 0.75);
                    ctx.fillText(dv === 0 ? "60" : String(dv), cx + Math.cos(dva) * r * 0.91, cy + Math.sin(dva) * r * 0.91);
                }
            } else {
                var tachy = [[0,"500"],[6,"400"],[10,"300"],[15,"240"],[20,"180"],[30,"120"],[40,"90"],[45,"80"],[50,"72"],[55,"65"]];
                for (var t = 0; t < tachy.length; t++) {
                    var ta = (tachy[t][0] * Math.PI) / 30 - Math.PI / 2;
                    ctx.fillText(tachy[t][1], cx + Math.cos(ta) * r * 0.91, cy + Math.sin(ta) * r * 0.91);
                }
            }

            // Inner minute track + luminous baton markers
            for (var i = 0; i < 60; i++) {
                var ang = (i * Math.PI) / 30 - Math.PI / 2;
                var isHr = (i % 5 === 0);
                var i0 = isHr ? innerBezelR * 0.85 : innerBezelR * 0.93;
                var i1 = innerBezelR * 0.98;
                ctx.beginPath();
                ctx.moveTo(cx + Math.cos(ang) * i0, cy + Math.sin(ang) * i0);
                ctx.lineTo(cx + Math.cos(ang) * i1, cy + Math.sin(ang) * i1);
                ctx.strokeStyle = isHr ? (i === 0 ? accent : fg) : Helpers.rgbaCss(fg, 0.36);
                ctx.lineWidth = isHr ? Math.max(2.5, r * 0.032) : Math.max(1, r * 0.01);
                ctx.lineCap = "round";
                ctx.stroke();
            }

            var now = clockState.now;
            var ms = clockState.analogSecondsMode === "smooth" ? now.getMilliseconds() : 0;
            var sec = now.getSeconds() + ms / 1000.0;
            var min = now.getMinutes() + sec / 60.0;
            var hr24 = now.getHours() + min / 60.0;
            var hr12 = (now.getHours() % 12) + min / 60.0;

            // Helper to draw a subdial
            function drawSubdial(sx, sy, sr, frac, labelStr, handColor) {
                ctx.beginPath();
                ctx.arc(sx, sy, sr, 0, Math.PI * 2);
                ctx.fillStyle = Helpers.rgbaCss(fg, 0.06);
                ctx.fill();
                ctx.strokeStyle = Helpers.rgbaCss(fg, 0.3);
                ctx.lineWidth = Math.max(1, sr * 0.04);
                ctx.stroke();

                for (var k = 0; k < 12; k++) {
                    var ka = (k * Math.PI) / 6 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.moveTo(sx + Math.cos(ka) * sr * 0.78, sy + Math.sin(ka) * sr * 0.78);
                    ctx.lineTo(sx + Math.cos(ka) * sr * 0.94, sy + Math.sin(ka) * sr * 0.94);
                    ctx.strokeStyle = Helpers.rgbaCss(fg, k % 3 === 0 ? 0.75 : 0.3);
                    ctx.lineWidth = k % 3 === 0 ? 1.5 : 1;
                    ctx.stroke();
                }

                ctx.fillStyle = Helpers.rgbaCss(fg, 0.65);
                ctx.font = "bold " + Math.max(7, Math.round(sr * 0.28)) + "px \"" + clockState.fontFamily + "\"";
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.fillText(labelStr, sx, sy + sr * 0.36);

                var sa = frac * Math.PI * 2 - Math.PI / 2;
                ctx.beginPath();
                ctx.moveTo(sx - Math.cos(sa) * sr * 0.16, sy - Math.sin(sa) * sr * 0.16);
                ctx.lineTo(sx + Math.cos(sa) * sr * 0.78, sy + Math.sin(sa) * sr * 0.78);
                ctx.strokeStyle = handColor;
                ctx.lineWidth = Math.max(1.5, sr * 0.08);
                ctx.lineCap = "round";
                ctx.stroke();

                ctx.beginPath();
                ctx.arc(sx, sy, Math.max(2, sr * 0.1), 0, Math.PI * 2);
                ctx.fillStyle = handColor;
                ctx.fill();
            }

            // Left subdial (24H) + Bottom subdial (60S)
            drawSubdial(cx - r * 0.34, cy, r * 0.2, hr24 / 24.0, "24H", minCol);
            drawSubdial(cx, cy + r * 0.34, r * 0.2, sec / 60.0, "SEC", accent);

            // Top brand / weekday badge at 12 o'clock
            ctx.fillStyle = Helpers.rgbaCss(fg, 0.7);
            ctx.font = "bold " + Math.max(8, Math.round(r * 0.07)) + "px \"" + clockState.fontFamily + "\"";
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            ctx.fillText(clockState.clockParts.dateText.split(",")[0].toUpperCase(), cx, cy - r * 0.36);

            // Right date aperture at 3 o'clock
            var dw = r * 0.22;
            var dh = r * 0.15;
            var dx = cx + r * 0.36 - dw / 2;
            var dy = cy - dh / 2;
            ctx.fillStyle = Helpers.rgbaCss(fg, 0.12);
            ctx.strokeStyle = Helpers.rgbaCss(accent, 0.6);
            ctx.lineWidth = 1.2;
            ctx.fillRect(dx, dy, dw, dh);
            ctx.strokeRect(dx, dy, dw, dh);
            ctx.fillStyle = fg;
            ctx.font = "bold " + Math.max(9, Math.round(r * 0.09)) + "px \"" + clockState.fontFamily + "\"";
            ctx.fillText(Helpers.pad2(now.getDate()), dx + dw / 2, dy + dh / 2);

            // Sword hour & minute hands
            function drawSword(angle, len, w, fillHex) {
                ctx.save();
                ctx.translate(cx, cy);
                ctx.rotate(angle);
                ctx.beginPath();
                ctx.moveTo(-len * 0.18, 0);
                ctx.lineTo(0, -w);
                ctx.lineTo(len * 0.78, -w * 0.55);
                ctx.lineTo(len, 0);
                ctx.lineTo(len * 0.78, w * 0.55);
                ctx.lineTo(0, w);
                ctx.closePath();
                ctx.fillStyle = fillHex;
                ctx.fill();
                ctx.restore();
            }

            drawSword((hr12 * Math.PI) / 6 - Math.PI / 2, innerBezelR * 0.56, Math.max(3, r * 0.044), fg);
            drawSword((min * Math.PI) / 30 - Math.PI / 2, innerBezelR * 0.84, Math.max(2.5, r * 0.032), minCol);

            // Central sweep seconds hand
            if (clockState.analogSecondsMode !== "hidden") {
                var secA = (sec * Math.PI) / 30 - Math.PI / 2;
                ctx.beginPath();
                ctx.moveTo(cx - Math.cos(secA) * r * 0.2, cy - Math.sin(secA) * r * 0.2);
                ctx.lineTo(cx + Math.cos(secA) * innerBezelR * 0.92, cy + Math.sin(secA) * innerBezelR * 0.92);
                ctx.strokeStyle = accent;
                ctx.lineWidth = Math.max(1.5, r * 0.014);
                ctx.lineCap = "round";
                ctx.stroke();
            }

            ctx.beginPath();
            ctx.arc(cx, cy, Math.max(4, r * 0.042), 0, Math.PI * 2);
            ctx.fillStyle = accent;
            ctx.fill();
        }
    }
}
