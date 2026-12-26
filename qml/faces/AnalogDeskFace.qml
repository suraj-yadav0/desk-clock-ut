import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: analogRoot
    property var clockState
    property bool compactMode: false

    readonly property bool hideFooterDate: compactMode && clockState.analogShowDateWindow && height < width * 0.85
    readonly property real maxDialSize: Math.min(width * 0.94, height * (hideFooterDate ? 0.94 : 0.82))
    readonly property real dialSize: Math.max(Math.min(120, maxDialSize), Math.min(maxDialSize, Math.min(width * 0.84, height * (hideFooterDate ? 0.84 : 0.74)) * clockState.clockScale))

    Column {
        anchors.centerIn: parent
        spacing: Math.max(6, analogRoot.height * (analogRoot.compactMode ? 0.02 : 0.03))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (analogRoot.width * 0.96) / Math.max(1, implicitWidth), (analogRoot.height * 0.95) / Math.max(1, implicitHeight))

        Canvas {
            id: dialCanvas
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(80, analogRoot.dialSize)
            height: width

            Connections {
                target: clockState
                function onNowChanged() { dialCanvas.requestPaint(); }
                function onEffectiveFgChanged() { dialCanvas.requestPaint(); }
                function onEffectiveMinChanged() { dialCanvas.requestPaint(); }
                function onEffectiveAccentChanged() { dialCanvas.requestPaint(); }
                function onAnalogDialStyleChanged() { dialCanvas.requestPaint(); }
                function onAnalogSecondsModeChanged() { dialCanvas.requestPaint(); }
                function onAnalogHandStyleChanged() { dialCanvas.requestPaint(); }
                function onAnalogShowDateWindowChanged() { dialCanvas.requestPaint(); }
            }
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            Component.onCompleted: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                var cx = width / 2;
                var cy = height / 2;
                var r = Math.min(cx, cy) * 0.92;
                var fgHex = clockState.effectiveFg;
                var minColHex = clockState.effectiveMin;
                var accentHex = clockState.effectiveAccent;
                var style = clockState.analogDialStyle;

                // Dial outer ring
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.fillStyle = Helpers.rgbaCss(fgHex, 0.04);
                ctx.fill();
                ctx.strokeStyle = Helpers.rgbaCss(fgHex, 0.22);
                ctx.lineWidth = Math.max(1.5, r * 0.02);
                ctx.stroke();

                // Tick marks or dots
                for (var i = 0; i < 60; i++) {
                    var angle = (i * Math.PI) / 30 - Math.PI / 2;
                    var isHour = (i % 5 === 0);
                    if (style === "dots") {
                        if (!isHour) continue;
                        var dr = (i % 15 === 0) ? r * 0.036 : r * 0.02;
                        ctx.beginPath();
                        ctx.arc(cx + Math.cos(angle) * r * 0.85, cy + Math.sin(angle) * r * 0.85, dr, 0, Math.PI * 2);
                        ctx.fillStyle = (i % 15 === 0) ? accentHex : Helpers.rgbaCss(fgHex, 0.72);
                        ctx.fill();
                    } else if (style === "index") {
                        if (isHour) {
                            ctx.beginPath();
                            ctx.moveTo(cx + Math.cos(angle) * r * 0.74, cy + Math.sin(angle) * r * 0.74);
                            ctx.lineTo(cx + Math.cos(angle) * r * 0.91, cy + Math.sin(angle) * r * 0.91);
                            ctx.strokeStyle = (i % 15 === 0) ? accentHex : fgHex;
                            ctx.lineWidth = (i % 15 === 0) ? Math.max(4, r * 0.048) : Math.max(2.5, r * 0.03);
                            ctx.lineCap = "butt";
                            ctx.stroke();
                        } else {
                            ctx.beginPath();
                            ctx.arc(cx + Math.cos(angle) * r * 0.88, cy + Math.sin(angle) * r * 0.88, Math.max(1, r * 0.008), 0, Math.PI * 2);
                            ctx.fillStyle = Helpers.rgbaCss(fgHex, 0.32);
                            ctx.fill();
                        }
                    } else {
                        var inner = isHour ? r * 0.78 : r * 0.86;
                        var outer = r * 0.92;
                        ctx.beginPath();
                        ctx.moveTo(cx + Math.cos(angle) * inner, cy + Math.sin(angle) * inner);
                        ctx.lineTo(cx + Math.cos(angle) * outer, cy + Math.sin(angle) * outer);
                        ctx.strokeStyle = isHour ? fgHex : Helpers.rgbaCss(fgHex, 0.35);
                        ctx.lineWidth = isHour ? Math.max(2, r * 0.028) : Math.max(1, r * 0.012);
                        ctx.lineCap = "round";
                        ctx.stroke();
                    }
                }

                // Bauhaus or Roman numerals
                if (style === "bauhaus" || style === "roman") {
                    ctx.fillStyle = fgHex;
                    ctx.font = "bold " + Math.round(r * (style === "roman" ? 0.14 : 0.16)) + "px \"" + clockState.fontFamily + "\"";
                    ctx.textAlign = "center";
                    ctx.textBaseline = "middle";
                    var nums = style === "roman" ? ["XII", "III", "VI", "IX"] : ["12", "3", "6", "9"];
                    for (var n = 0; n < nums.length; n++) {
                        if (clockState.analogShowDateWindow && n === 1) continue;
                        var na = (n * Math.PI) / 2 - Math.PI / 2;
                        ctx.fillText(nums[n], cx + Math.cos(na) * r * 0.62, cy + Math.sin(na) * r * 0.62);
                    }
                }

                // 3 o'clock Date aperture window
                if (clockState.analogShowDateWindow) {
                    var boxW = r * 0.24;
                    var boxH = r * 0.16;
                    var bx = cx + r * 0.44 - boxW / 2;
                    var by = cy - boxH / 2;
                    ctx.fillStyle = Helpers.rgbaCss(fgHex, 0.1);
                    ctx.strokeStyle = Helpers.rgbaCss(accentHex, 0.55);
                    ctx.lineWidth = Math.max(1, r * 0.012);
                    ctx.fillRect(bx, by, boxW, boxH);
                    ctx.strokeRect(bx, by, boxW, boxH);
                    ctx.fillStyle = fgHex;
                    ctx.font = "bold " + Math.round(r * 0.1) + "px \"" + clockState.fontFamily + "\"";
                    ctx.textAlign = "center";
                    ctx.textBaseline = "middle";
                    ctx.fillText(String(clockState.now.getDate()), bx + boxW / 2, by + boxH / 2);
                }

                var now = clockState.now;
                var ms = clockState.analogSecondsMode === "smooth" ? now.getMilliseconds() : 0;
                var sec = now.getSeconds() + ms / 1000.0;
                var min = now.getMinutes() + sec / 60.0;
                var hr = (now.getHours() % 12) + min / 60.0;
                var handStyle = clockState.analogHandStyle;

                function drawHand(angle, len, tail, baseW, colorHex) {
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(angle);
                    if (handStyle === "baton") {
                        ctx.beginPath();
                        ctx.moveTo(0, -baseW * 0.65);
                        ctx.lineTo(len * 0.85, -baseW * 0.28);
                        ctx.lineTo(len, 0);
                        ctx.lineTo(len * 0.85, baseW * 0.28);
                        ctx.lineTo(0, baseW * 0.65);
                        ctx.lineTo(-tail, 0);
                        ctx.closePath();
                        ctx.fillStyle = colorHex;
                        ctx.fill();
                    } else if (handStyle === "skeleton") {
                        ctx.beginPath();
                        ctx.moveTo(-tail, 0);
                        ctx.lineTo(len, 0);
                        ctx.strokeStyle = colorHex;
                        ctx.lineWidth = Math.max(2.5, baseW * 0.9);
                        ctx.lineCap = "round";
                        ctx.stroke();
                        ctx.beginPath();
                        ctx.moveTo(len * 0.25, 0);
                        ctx.lineTo(len * 0.72, 0);
                        ctx.strokeStyle = clockState.effectiveBg;
                        ctx.lineWidth = Math.max(1, baseW * 0.36);
                        ctx.stroke();
                    } else {
                        ctx.beginPath();
                        ctx.moveTo(-tail, 0);
                        ctx.lineTo(len, 0);
                        ctx.strokeStyle = colorHex;
                        ctx.lineWidth = baseW;
                        ctx.lineCap = "round";
                        ctx.stroke();
                    }
                    ctx.restore();
                }

                // Hour hand
                var ha = (hr * Math.PI) / 6 - Math.PI / 2;
                drawHand(ha, r * 0.54, r * 0.12, Math.max(4, r * 0.064), fgHex);

                // Minute hand
                var ma = (min * Math.PI) / 30 - Math.PI / 2;
                drawHand(ma, r * 0.78, r * 0.16, Math.max(3, r * 0.044), minColHex);

                // Second hand (Swiss railway lollipop style)
                if (clockState.analogSecondsMode !== "hidden") {
                    var sa = (sec * Math.PI) / 30 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.moveTo(cx - Math.cos(sa) * r * 0.22, cy - Math.sin(sa) * r * 0.22);
                    ctx.lineTo(cx + Math.cos(sa) * r * 0.84, cy + Math.sin(sa) * r * 0.84);
                    ctx.strokeStyle = accentHex;
                    ctx.lineWidth = Math.max(1.5, r * 0.02);
                    ctx.lineCap = "round";
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.arc(cx + Math.cos(sa) * r * 0.68, cy + Math.sin(sa) * r * 0.68, r * 0.045, 0, Math.PI * 2);
                    ctx.fillStyle = accentHex;
                    ctx.fill();
                }

                // Center pin
                ctx.beginPath();
                ctx.arc(cx, cy, Math.max(4, r * 0.052), 0, Math.PI * 2);
                ctx.fillStyle = accentHex;
                ctx.fill();
            }
        }

        Text {
            visible: !analogRoot.hideFooterDate
            anchors.horizontalCenter: parent.horizontalCenter
            text: clockState.clockParts.dateText
            color: clockState.effectiveFg
            opacity: 0.8
            font.family: clockState.fontFamily
            font.pixelSize: Math.max(12, Math.min(20, analogRoot.height * 0.048))
            font.weight: Font.Medium
        }
    }
}
