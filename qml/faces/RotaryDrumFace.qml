import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: drumRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property bool isRingsMode: clockState.drumMode === "rings"

    Canvas {
        id: drumCanvas
        anchors.centerIn: parent
        readonly property real maxRingSide: Math.min(parent.width * 0.95, parent.height * 0.93)
        readonly property real maxTapeW: parent.width * 0.95
        readonly property real maxTapeH: parent.height * 0.92
        width: isRingsMode
            ? Math.max(100, Math.min(maxRingSide, Math.min(parent.width * 0.88, parent.height * 0.86) * clockState.clockScale))
            : Math.min(maxTapeW, (drumRoot.compactMode ? units.gu(72) : parent.width * 0.90) * clockState.clockScale)
        height: isRingsMode
            ? width
            : Math.min(maxTapeH, (drumRoot.compactMode ? units.gu(38) : parent.height * 0.86) * clockState.clockScale)

        Connections {
            target: clockState
            function onNowChanged() { drumCanvas.requestPaint(); }
            function onEffectiveFgChanged() { drumCanvas.requestPaint(); }
            function onEffectiveMinChanged() { drumCanvas.requestPaint(); }
            function onEffectiveAccentChanged() { drumCanvas.requestPaint(); }
            function onDrumModeChanged() { drumCanvas.requestPaint(); }
            function onUse24hChanged() { drumCanvas.requestPaint(); }
            function onShowSecondsChanged() { drumCanvas.requestPaint(); }
            function onAnalogSecondsModeChanged() { drumCanvas.requestPaint(); }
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
            var min = now.getMinutes() + (clockState.analogSecondsMode === "smooth" ? sec / 60.0 : 0);
            var hMax = clockState.use24h ? 24 : 12;
            var hrRaw = clockState.use24h ? now.getHours() : (now.getHours() % 12);
            var hr = hrRaw + now.getMinutes() / 60.0;

            var fg = clockState.effectiveFg;
            var minCol = clockState.effectiveMin;
            var accent = clockState.effectiveAccent;

            if (drumRoot.isRingsMode) {
                var cx = width / 2;
                var cy = height / 2;
                var maxR = Math.min(cx, cy) * 0.94;

                // Concentric rotating number discs reading at 12 o'clock (-PI/2)
                var rings = [
                    { r: maxR * 0.42, count: hMax, val: hr, color: fg, step: 1, fontRatio: 0.11, isHr: true },
                    { r: maxR * 0.68, count: 60, val: min, color: minCol, step: 5, fontRatio: 0.085, isHr: false },
                    { r: maxR * 0.9, count: 60, val: sec, color: accent, step: 5, fontRatio: 0.072, isHr: false }
                ];

                var activeCount = clockState.showSeconds ? 3 : 2;
                for (var idx = 0; idx < activeCount; idx++) {
                    var rg = rings[idx];
                    ctx.beginPath();
                    ctx.arc(cx, cy, rg.r, 0, Math.PI * 2);
                    ctx.strokeStyle = Helpers.rgbaCss(fg, 0.14);
                    ctx.lineWidth = maxR * 0.17;
                    ctx.stroke();

                    ctx.font = "bold " + Math.max(9, Math.round(maxR * rg.fontRatio)) + "px \"" + clockState.fontFamily + "\"";
                    ctx.textAlign = "center";
                    ctx.textBaseline = "middle";

                    for (var v = 0; v < rg.count; v++) {
                        var angle = ((v - rg.val) / rg.count) * Math.PI * 2 - Math.PI / 2;
                        var px = cx + Math.cos(angle) * rg.r;
                        var py = cy + Math.sin(angle) * rg.r;
                        var dist = Math.abs(((v - rg.val + rg.count * 1.5) % rg.count) - rg.count * 0.5);
                        var isMajor = (v % rg.step === 0);

                        if (dist < 0.7 || isMajor) {
                            var labelVal = v;
                            if (rg.isHr && !clockState.use24h && v === 0) labelVal = 12;
                            var str = (rg.isHr && !clockState.leadingZero) ? String(labelVal) : Helpers.pad2(labelVal);
                            ctx.fillStyle = dist < 0.6 ? rg.color : Helpers.rgbaCss(fg, Math.max(0.18, 0.7 - dist * 0.04));
                            ctx.fillText(str, px, py);
                        } else {
                            ctx.beginPath();
                            ctx.arc(px, py, Math.max(1, maxR * 0.008), 0, Math.PI * 2);
                            ctx.fillStyle = Helpers.rgbaCss(fg, 0.25);
                            ctx.fill();
                        }
                    }
                }

                // 12 o'clock fixed reading reticle window
                var retW = maxR * 0.26;
                var retTop = cy - maxR * (clockState.showSeconds ? 0.99 : 0.78);
                var retBot = cy - maxR * 0.31;
                ctx.strokeStyle = accent;
                ctx.lineWidth = Math.max(2, maxR * 0.014);
                ctx.strokeRect(cx - retW / 2, retTop, retW, retBot - retTop);

                // Center date pin
                ctx.fillStyle = Helpers.rgbaCss(fg, 0.75);
                ctx.font = "bold " + Math.max(10, Math.round(maxR * 0.08)) + "px \"" + clockState.fontFamily + "\"";
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.fillText(clockState.clockParts.dateText.split(",")[0].toUpperCase(), cx, cy - maxR * 0.04);
                if (!clockState.use24h) {
                    ctx.fillStyle = accent;
                    ctx.font = "bold " + Math.max(9, Math.round(maxR * 0.075)) + "px \"" + clockState.fontFamily + "\"";
                    ctx.fillText(clockState.clockParts.ampm, cx, cy + maxR * 0.08);
                }
                return;
            }

            // Horizontal sliding mechanical tape drums
            var bands = [
                { label: "HRS", count: hMax, val: hr, color: fg, isHr: true },
                { label: "MIN", count: 60, val: min, color: minCol, isHr: false }
            ];
            if (clockState.showSeconds) {
                bands.push({ label: "SEC", count: 60, val: sec, color: accent, isHr: false });
            }

            var pad = 8;
            var bandGap = Math.max(6, Math.min(18, height * 0.038));
            var footerH = Math.max(22, Math.min(44, height * 0.13));
            var maxBandH = (height - footerH - bandGap * (bands.length - 1)) / bands.length;
            var bandH = Math.max(24, Math.min(maxBandH, width * 0.34));
            var stackH = bands.length * bandH + (bands.length - 1) * bandGap;
            var topY = Math.max(0, (height - (stackH + footerH)) / 2);
            var midX = width / 2;

            // Keep tick spacing proportional to width and cap digit size so adjacent numbers never overlap
            var spacing = Math.max(42, Math.min(width / 5.0, bandH * 1.35));
            var centerFontPx = Math.max(14, Math.round(Math.min(bandH * 0.54, spacing * 0.52)));
            var sideFontPx = Math.max(11, Math.round(centerFontPx * 0.72));

            for (var b = 0; b < bands.length; b++) {
                var bd = bands[b];
                var by = topY + b * (bandH + bandGap);

                ctx.fillStyle = Helpers.rgbaCss(fg, 0.06);
                ctx.fillRect(0, by, width, bandH);
                ctx.strokeStyle = Helpers.rgbaCss(fg, 0.16);
                ctx.lineWidth = 1;
                ctx.strokeRect(0.5, by + 0.5, width - 1, bandH - 1);

                var centerNum = Math.floor(bd.val);
                var fracOffset = bd.val - centerNum;

                ctx.textAlign = "center";
                ctx.textBaseline = "middle";

                for (var d = -5; d <= 5; d++) {
                    var rawV = ((centerNum + d) % bd.count + bd.count) % bd.count;
                    var px = midX + (d - fracOffset) * spacing;
                    if (px < -spacing || px > width + spacing) continue;

                    var distNorm = Math.min(1.0, Math.abs(px - midX) / (width * 0.45));
                    var alpha = Math.max(0.12, 1.0 - distNorm * 0.88);
                    var displayVal = rawV;
                    if (bd.isHr && !clockState.use24h && rawV === 0) displayVal = 12;
                    var txt = (bd.isHr && !clockState.leadingZero) ? String(displayVal) : Helpers.pad2(displayVal);

                    var isCentered = Math.abs(px - midX) < spacing * 0.45;
                    var fSize = isCentered ? centerFontPx : sideFontPx;
                    ctx.font = "bold " + fSize + "px \"" + clockState.fontFamily + "\"";
                    ctx.fillStyle = isCentered ? bd.color : Helpers.rgbaCss(fg, alpha);
                    ctx.fillText(txt, px, by + bandH / 2);
                }

                // Band tag on top-left corner
                ctx.fillStyle = Helpers.rgbaCss(accent, 0.8);
                ctx.font = "bold " + Math.max(8, Math.min(13, Math.round(bandH * 0.18))) + "px \"Ubuntu Mono\"";
                ctx.textAlign = "left";
                ctx.textBaseline = "top";
                ctx.fillText(bd.label, pad, by + Math.max(4, bandH * 0.08));
            }

            // Central magnifying reticle window sized to clear 2-digit numerals cleanly
            var winW = Math.min(width * 0.40, Math.max(centerFontPx * 1.85, spacing * 0.86));
            ctx.strokeStyle = accent;
            ctx.lineWidth = 2;
            ctx.strokeRect(midX - winW / 2, topY + 1, winW, stackH - 2);

            // Bottom date strip scaled to stay inside canvas width
            var dateLine = clockState.clockParts.dateText + (clockState.use24h ? "" : "  |  " + clockState.clockParts.ampm);
            var dateFontPx = Math.max(10, Math.min(20, Math.round(footerH * 0.46)));
            ctx.font = "bold " + dateFontPx + "px \"" + clockState.fontFamily + "\"";
            var measuredW = ctx.measureText(dateLine).width;
            if (measuredW > width * 0.92 && measuredW > 0) {
                dateFontPx = Math.max(9, Math.floor(dateFontPx * ((width * 0.92) / measuredW)));
                ctx.font = "bold " + dateFontPx + "px \"" + clockState.fontFamily + "\"";
            }
            ctx.fillStyle = Helpers.rgbaCss(fg, 0.78);
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";
            ctx.fillText(dateLine, midX, topY + stackH + footerH * 0.55);
        }
    }
}
