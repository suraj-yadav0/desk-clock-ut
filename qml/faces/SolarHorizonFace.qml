import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: solarRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property real heroSize: Math.min(width * (compactMode ? 0.26 : 0.28), height * (compactMode ? 0.40 : 0.44)) * clockState.clockScale

    Column {
        anchors.centerIn: parent
        width: solarRoot.compactMode ? (parent.width * 0.94) : Math.min(parent.width * 0.94, units.gu(88))
        spacing: Math.max(6, solarRoot.height * (solarRoot.compactMode ? 0.022 : 0.03))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (solarRoot.width * 0.94) / Math.max(1, implicitWidth), (solarRoot.height * 0.94) / Math.max(1, implicitHeight))

        // Circadian sun/moon arc canvas
        Canvas {
            id: solarCanvas
            visible: clockState.solarShowArc
            width: parent.width
            height: solarRoot.compactMode ? Math.max(units.gu(4.5), solarRoot.height * 0.20) : Math.max(units.gu(5.5), solarRoot.height * 0.26)

            Connections {
                target: clockState
                function onNowChanged() { solarCanvas.requestPaint(); }
                function onEffectiveFgChanged() { solarCanvas.requestPaint(); }
                function onEffectiveMinChanged() { solarCanvas.requestPaint(); }
                function onEffectiveAccentChanged() { solarCanvas.requestPaint(); }
            }
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                if (width <= 0 || height <= 0) return;

                var now = clockState.now;
                var hourFloat = now.getHours() + now.getMinutes() / 60.0 + now.getSeconds() / 3600.0;
                var isDaytime = hourFloat >= 6.0 && hourFloat < 18.0;
                var frac = isDaytime ? (hourFloat - 6.0) / 12.0 : ((hourFloat >= 18.0 ? hourFloat - 18.0 : hourFloat + 6.0) / 12.0);

                var padX = width * 0.08;
                var horizonY = height * 0.78;
                var arcW = width - padX * 2;
                var peakH = height * 0.62;
                var fg = clockState.effectiveFg;
                var accent = clockState.effectiveAccent;
                var minCol = clockState.effectiveMin;

                // Horizon rule
                ctx.beginPath();
                ctx.moveTo(padX * 0.5, horizonY);
                ctx.lineTo(width - padX * 0.5, horizonY);
                ctx.strokeStyle = Helpers.rgbaCss(fg, 0.26);
                ctx.lineWidth = 1.5;
                ctx.stroke();

                // Full arc guide
                ctx.beginPath();
                for (var i = 0; i <= 48; i++) {
                    var t = i / 48.0;
                    var px = padX + t * arcW;
                    var py = horizonY - Math.sin(t * Math.PI) * peakH;
                    if (i === 0) ctx.moveTo(px, py);
                    else ctx.lineTo(px, py);
                }
                ctx.strokeStyle = Helpers.rgbaCss(fg, 0.18);
                ctx.lineWidth = 2;
                ctx.stroke();

                // Active progress arc
                ctx.beginPath();
                var steps = Math.max(2, Math.round(frac * 48));
                for (var j = 0; j <= steps; j++) {
                    var jt = (j / steps) * frac;
                    var jx = padX + jt * arcW;
                    var jy = horizonY - Math.sin(jt * Math.PI) * peakH;
                    if (j === 0) ctx.moveTo(jx, jy);
                    else ctx.lineTo(jx, jy);
                }
                ctx.strokeStyle = isDaytime ? accent : minCol;
                ctx.lineWidth = 3;
                ctx.stroke();

                // Sun / Moon orb
                var ox = padX + frac * arcW;
                var oy = horizonY - Math.sin(frac * Math.PI) * peakH;
                var orbR = Math.max(6, height * 0.09);

                ctx.beginPath();
                ctx.arc(ox, oy, orbR * 2.1, 0, Math.PI * 2);
                ctx.fillStyle = Helpers.rgbaCss(isDaytime ? accent : minCol, 0.22);
                ctx.fill();

                ctx.beginPath();
                ctx.arc(ox, oy, orbR, 0, Math.PI * 2);
                ctx.fillStyle = isDaytime ? accent : fg;
                ctx.fill();

                // Sunrise / Sunset ticks
                ctx.fillStyle = Helpers.rgbaCss(fg, 0.55);
                ctx.font = "bold " + Math.max(9, Math.round(height * 0.11)) + "px \"Ubuntu Mono\"";
                ctx.textAlign = "left";
                ctx.textBaseline = "top";
                ctx.fillText(isDaytime ? "06:00" : "18:00", padX, horizonY + 5);
                ctx.textAlign = "right";
                ctx.fillText(isDaytime ? "18:00" : "06:00", width - padX, horizonY + 5);
            }
        }

        // Hero time
        Item {
            width: parent.width
            height: solTimeRow.implicitHeight * solTimeRow.scale

            Row {
                id: solTimeRow
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Math.max(4, solarRoot.heroSize * 0.06)
                transformOrigin: Item.Top
                scale: Math.min(1.0, parent.width / Math.max(1, implicitWidth))

                Text {
                    id: solH
                    text: parts.hourStr
                    color: clockState.effectiveFg
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(44, solarRoot.heroSize)
                    font.weight: Font.Bold
                }
                Text {
                    anchors.baseline: solH.baseline
                    text: ":"
                    color: clockState.effectiveAccent
                    opacity: (!clockState.blinkColon || parts.seconds % 2 === 0) ? 1.0 : 0.22
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(40, solarRoot.heroSize * 0.92)
                    font.weight: Font.Light
                }
                Text {
                    anchors.baseline: solH.baseline
                    text: parts.minStr
                    color: clockState.effectiveMin
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(44, solarRoot.heroSize)
                    font.weight: Font.Medium
                }
                Column {
                    anchors.verticalCenter: solH.verticalCenter
                    spacing: 2
                    visible: clockState.showSeconds || !clockState.use24h
                    Text {
                        visible: !clockState.use24h
                        text: parts.ampm
                        color: clockState.effectiveAccent
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(12, solarRoot.heroSize * 0.2)
                        font.bold: true
                    }
                    Text {
                        visible: clockState.showSeconds
                        text: parts.secStr
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Mono"
                        font.pixelSize: Math.max(15, solarRoot.heroSize * 0.28)
                        font.bold: true
                    }
                }
            }
        }

        // Date + Weather badge row
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: units.gu(1.2)

            Rectangle {
                height: units.gu(3.6)
                width: solDateLbl.implicitWidth + units.gu(2.4)
                radius: height / 2
                color: Helpers.rgba(clockState.effectiveFg, 0.08)

                Text {
                    id: solDateLbl
                    anchors.centerIn: parent
                    text: parts.dateText
                    color: clockState.effectiveFg
                    font.family: clockState.fontFamily
                    font.pixelSize: units.dp(13)
                    font.weight: Font.Medium
                }
            }

            Rectangle {
                visible: weatherService && weatherService.hasData
                height: units.gu(3.6)
                width: solWxRow.implicitWidth + units.gu(2.2)
                radius: height / 2
                color: Helpers.rgba(clockState.effectiveAccent, 0.16)

                Row {
                    id: solWxRow
                    anchors.centerIn: parent
                    spacing: units.gu(0.6)
                    Lomiri.Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        width: units.gu(1.9)
                        height: units.gu(1.9)
                        name: weatherService ? Helpers.wmoWeatherInfo(weatherService.weatherCode, weatherService.isDay).icon : "weather-clear-symbolic"
                        color: clockState.effectiveAccent
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: weatherService && weatherService.hasData ? weatherService.formatTemp(weatherService.temperatureC) : ""
                        color: clockState.effectiveFg
                        font.family: clockState.fontFamily
                        font.pixelSize: units.dp(13)
                        font.bold: true
                    }
                }
            }
        }
    }
}
