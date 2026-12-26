import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: ultraRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property bool isWide: width >= height
    readonly property bool showCorners: !compactMode && (isWide ? (width >= height * 1.28 && width >= units.gu(58)) : (height >= width * 1.28 && height >= units.gu(56)))

    readonly property real maxDialSize: showCorners
        ? (isWide ? Math.min(width * 0.58, height * 0.94) : Math.min(width * 0.94, height * 0.58))
        : Math.min(width * 0.94, height * 0.94)
    readonly property real baseDialSize: showCorners
        ? (isWide ? Math.min(width * 0.52, height * 0.86) : Math.min(width * 0.84, height * 0.52))
        : Math.min(width * 0.86, height * 0.86)
    readonly property real dialSize: Math.max(Math.min(120, maxDialSize), Math.min(maxDialSize, baseDialSize * clockState.clockScale))

    readonly property real wingW: isWide ? Math.max(0, (width - dialSize) / 2 - units.gu(1.8)) : (width * 0.46)
    readonly property real wingH: isWide ? (height * 0.42) : Math.max(0, (height - dialSize) / 2 - units.gu(1.6))

    readonly property var wxInfo: Helpers.wmoWeatherInfo(
        weatherService ? weatherService.weatherCode : 0,
        weatherService ? weatherService.isDay : true
    )

    // Precision central instrument dial
    Item {
        id: dialBox
        anchors.centerIn: parent
        width: Math.max(80, ultraRoot.dialSize)
        height: width

        Canvas {
            id: ultraCanvas
            anchors.fill: parent

            Connections {
                target: clockState
                function onNowChanged() { ultraCanvas.requestPaint(); }
                function onEffectiveFgChanged() { ultraCanvas.requestPaint(); }
                function onEffectiveMinChanged() { ultraCanvas.requestPaint(); }
                function onEffectiveAccentChanged() { ultraCanvas.requestPaint(); }
                function onUltraDialModeChanged() { ultraCanvas.requestPaint(); }
                function onAnalogSecondsModeChanged() { ultraCanvas.requestPaint(); }
                function onUse24hChanged() { ultraCanvas.requestPaint(); }
            }
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                if (width <= 0 || height <= 0) return;

                var cx = width / 2;
                var cy = height / 2;
                var r = Math.min(cx, cy) * 0.95;
                var fg = clockState.effectiveFg;
                var minCol = clockState.effectiveMin;
                var accent = clockState.effectiveAccent;
                var isHybrid = clockState.ultraDialMode === "hybrid";

                // Outer titanium-inspired ring & dial backing
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.fillStyle = Helpers.rgbaCss(fg, 0.045);
                ctx.fill();
                ctx.strokeStyle = Helpers.rgbaCss(fg, 0.28);
                ctx.lineWidth = Math.max(2, r * 0.022);
                ctx.stroke();

                // Inner precision track ring
                ctx.beginPath();
                ctx.arc(cx, cy, r * 0.85, 0, Math.PI * 2);
                ctx.strokeStyle = Helpers.rgbaCss(accent, 0.24);
                ctx.lineWidth = Math.max(1, r * 0.008);
                ctx.stroke();

                // 60 precision ticks + 12 bold hour batons
                for (var i = 0; i < 60; i++) {
                    var a = (i * Math.PI) / 30 - Math.PI / 2;
                    var isHr = (i % 5 === 0);
                    var isCard = (i % 15 === 0);
                    var inner = isHr ? r * 0.78 : r * 0.87;
                    var outer = r * 0.93;
                    ctx.beginPath();
                    ctx.moveTo(cx + Math.cos(a) * inner, cy + Math.sin(a) * inner);
                    ctx.lineTo(cx + Math.cos(a) * outer, cy + Math.sin(a) * outer);
                    ctx.strokeStyle = isCard ? accent : (isHr ? fg : Helpers.rgbaCss(fg, 0.35));
                    ctx.lineWidth = isCard ? Math.max(3, r * 0.036) : (isHr ? Math.max(2, r * 0.024) : Math.max(1, r * 0.01));
                    ctx.lineCap = "round";
                    ctx.stroke();
                }

                // Cardinal markers
                ctx.fillStyle = Helpers.rgbaCss(fg, 0.78);
                ctx.font = "bold " + Math.max(9, Math.round(r * 0.11)) + "px \"" + clockState.fontFamily + "\"";
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                var cards = ["12", "3", "6", "9"];
                for (var c = 0; c < 4; c++) {
                    if (!isHybrid && c === 1) continue; // reserve 3 o'clock for date aperture in pure analog
                    var ca = (c * Math.PI) / 2 - Math.PI / 2;
                    ctx.fillText(cards[c], cx + Math.cos(ca) * r * 0.66, cy + Math.sin(ca) * r * 0.66);
                }

                var now = clockState.now;
                var ms = clockState.analogSecondsMode === "smooth" ? now.getMilliseconds() : 0;
                var sec = now.getSeconds() + ms / 1000.0;
                var min = now.getMinutes() + sec / 60.0;
                var hr = (now.getHours() % 12) + min / 60.0;

                // Pure analog 3 o'clock date aperture
                if (!isHybrid) {
                    var dw = r * 0.24;
                    var dh = r * 0.16;
                    var dx = cx + r * 0.45 - dw / 2;
                    var dy = cy - dh / 2;
                    ctx.fillStyle = Helpers.rgbaCss(fg, 0.12);
                    ctx.strokeStyle = Helpers.rgbaCss(accent, 0.65);
                    ctx.lineWidth = 1.4;
                    ctx.fillRect(dx, dy, dw, dh);
                    ctx.strokeRect(dx, dy, dw, dh);
                    ctx.fillStyle = fg;
                    ctx.font = "bold " + Math.max(9, Math.round(r * 0.1)) + "px \"" + clockState.fontFamily + "\"";
                    ctx.fillText(Helpers.pad2(now.getDate()), dx + dw / 2, dy + dh / 2);
                }

                // Skeleton / tactical hour & minute hands
                function drawTacticalHand(angle, len, widthPx, colorHex, alphaFill) {
                    ctx.save();
                    ctx.translate(cx, cy);
                    ctx.rotate(angle);
                    ctx.beginPath();
                    ctx.moveTo(-len * 0.16, 0);
                    ctx.lineTo(0, -widthPx * 0.65);
                    ctx.lineTo(len * 0.86, -widthPx * 0.34);
                    ctx.lineTo(len, 0);
                    ctx.lineTo(len * 0.86, widthPx * 0.34);
                    ctx.lineTo(0, widthPx * 0.65);
                    ctx.closePath();
                    ctx.fillStyle = Helpers.rgbaCss(colorHex, alphaFill);
                    ctx.fill();
                    ctx.strokeStyle = colorHex;
                    ctx.lineWidth = Math.max(1.5, widthPx * 0.2);
                    ctx.stroke();
                    ctx.restore();
                }

                var handAlpha = isHybrid ? 0.26 : 0.92;
                drawTacticalHand((hr * Math.PI) / 6 - Math.PI / 2, r * 0.54, Math.max(5, r * 0.068), fg, handAlpha);
                drawTacticalHand((min * Math.PI) / 30 - Math.PI / 2, r * 0.78, Math.max(4, r * 0.05), minCol, handAlpha);

                if (clockState.analogSecondsMode !== "hidden") {
                    var sa = (sec * Math.PI) / 30 - Math.PI / 2;
                    ctx.beginPath();
                    ctx.moveTo(cx - Math.cos(sa) * r * 0.22, cy - Math.sin(sa) * r * 0.22);
                    ctx.lineTo(cx + Math.cos(sa) * r * 0.88, cy + Math.sin(sa) * r * 0.88);
                    ctx.strokeStyle = accent;
                    ctx.lineWidth = Math.max(1.6, r * 0.018);
                    ctx.lineCap = "round";
                    ctx.stroke();
                }

                ctx.beginPath();
                ctx.arc(cx, cy, Math.max(4, r * 0.044), 0, Math.PI * 2);
                ctx.fillStyle = accent;
                ctx.fill();
            }
        }

        // Hybrid inner digital badge (clears cleanly when pure analog)
        Rectangle {
            visible: clockState.ultraDialMode === "hybrid"
            anchors.centerIn: parent
            anchors.verticalCenterOffset: dialBox.height * 0.21
            width: hybridRow.implicitWidth + units.gu(2.2)
            height: hybridRow.implicitHeight + units.gu(0.9)
            radius: height / 2
            color: Helpers.rgba(clockState.effectiveBg, 0.72)
            border.width: 1
            border.color: Helpers.rgba(clockState.effectiveAccent, 0.45)

            Row {
                id: hybridRow
                anchors.centerIn: parent
                spacing: units.gu(0.6)
                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.hourStr + ":" + parts.minStr
                    color: clockState.effectiveFg
                    font.family: "Ubuntu Mono"
                    font.pixelSize: Math.max(13, dialBox.width * 0.095)
                    font.bold: true
                }
                Text {
                    visible: clockState.showSeconds || !clockState.use24h
                    anchors.verticalCenter: parent.verticalCenter
                    text: clockState.showSeconds ? (":" + parts.secStr) : parts.ampm
                    color: clockState.effectiveAccent
                    font.family: "Ubuntu Mono"
                    font.pixelSize: Math.max(10, dialBox.width * 0.068)
                    font.bold: true
                }
            }
        }
    }

    // Corner Complications (rendered only in Solo mode, automatically yield when external widgets appear)
    // Top-Left: Date & Week
    Item {
        visible: ultraRoot.showCorners
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: units.gu(1.2)
        width: Math.min(units.gu(22), ultraRoot.wingW)
        height: Math.min(units.gu(10.5), ultraRoot.wingH)

        SurfaceFrame {
            anchors.fill: parent
            clockState: ultraRoot.clockState
            cornerRadius: units.gu(1.6)
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - units.gu(2)
            spacing: units.gu(0.3)

            Text {
                text: "DATE  |  W" + Helpers.pad2(parts.weekNum)
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: units.dp(11)
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            Text {
                text: parts.dateText.split("|")[0].trim()
                color: clockState.effectiveFg
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(units.dp(13), Math.min(units.dp(17), parent.width * 0.11))
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            Text {
                text: "Day " + parts.dayOfYear + " of " + parts.totalYearDays
                color: clockState.effectiveMin
                opacity: 0.78
                font.pixelSize: units.dp(11)
                elide: Text.ElideRight
                width: parent.width
            }
        }
    }

    // Top-Right: Weather
    Item {
        visible: ultraRoot.showCorners
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: units.gu(1.2)
        width: Math.min(units.gu(22), ultraRoot.wingW)
        height: Math.min(units.gu(10.5), ultraRoot.wingH)

        SurfaceFrame {
            anchors.fill: parent
            clockState: ultraRoot.clockState
            cornerRadius: units.gu(1.6)
        }

        Row {
            anchors.centerIn: parent
            width: parent.width - units.gu(2)
            spacing: units.gu(0.9)

            Lomiri.Icon {
                anchors.verticalCenter: parent.verticalCenter
                width: units.gu(3.0)
                height: units.gu(3.0)
                name: ultraRoot.wxInfo.icon
                color: clockState.effectiveAccent
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - units.gu(3.9)
                spacing: 2

                Text {
                    text: (weatherService && weatherService.hasData) ? weatherService.formatTemp(weatherService.temperatureC) : "--°"
                    color: clockState.effectiveFg
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(units.dp(15), Math.min(units.dp(20), parent.width * 0.16))
                    font.bold: true
                    elide: Text.ElideRight
                    width: parent.width
                }
                Text {
                    text: (weatherService && weatherService.hasData) ? ultraRoot.wxInfo.label : clockState.weatherCity
                    color: clockState.effectiveMin
                    opacity: 0.82
                    font.pixelSize: units.dp(11)
                    elide: Text.ElideRight
                    width: parent.width
                }
            }
        }
    }

    // Bottom-Left: Power & AON Wake Lock
    Item {
        visible: ultraRoot.showCorners
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.margins: units.gu(1.2)
        width: Math.min(units.gu(22), ultraRoot.wingW)
        height: Math.min(units.gu(10.5), ultraRoot.wingH)

        SurfaceFrame {
            anchors.fill: parent
            clockState: ultraRoot.clockState
            cornerRadius: units.gu(1.6)
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - units.gu(2)
            spacing: units.gu(0.4)

            Text {
                text: clockState.shouldKeepAwake ? "ALWAYS ON" : "SLEEP OK"
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: units.dp(11)
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            Text {
                text: (powerAndSensors && powerAndSensors.batteryAvailable)
                    ? ((powerAndSensors.isCharging ? "+ " : "") + powerAndSensors.batteryLevel + "%")
                    : (clockState.isNightActive ? "Night Red" : "Desk Power")
                color: clockState.effectiveFg
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(units.dp(14), Math.min(units.dp(18), parent.width * 0.13))
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            Rectangle {
                width: parent.width
                height: units.gu(0.55)
                radius: height / 2
                color: Helpers.rgba(clockState.effectiveFg, 0.14)
                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * ((powerAndSensors && powerAndSensors.batteryAvailable) ? Math.max(0.05, powerAndSensors.batteryLevel / 100.0) : (clockState.shouldKeepAwake ? 1.0 : 0.35))
                    color: clockState.effectiveAccent
                }
            }
        }
    }

    // Bottom-Right: Day Progress & Seconds
    Item {
        visible: ultraRoot.showCorners
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: units.gu(1.2)
        width: Math.min(units.gu(22), ultraRoot.wingW)
        height: Math.min(units.gu(10.5), ultraRoot.wingH)

        SurfaceFrame {
            anchors.fill: parent
            clockState: ultraRoot.clockState
            cornerRadius: units.gu(1.6)
        }

        Column {
            anchors.centerIn: parent
            width: parent.width - units.gu(2)
            spacing: units.gu(0.4)

            Text {
                text: "DAY PROGRESS"
                color: clockState.effectiveMin
                font.family: "Ubuntu Mono"
                font.pixelSize: units.dp(11)
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            Text {
                text: Math.round(parts.dayProgress * 100) + "%  " + (clockState.showSeconds ? (":" + parts.secStr) : parts.ampm)
                color: clockState.effectiveFg
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(units.dp(14), Math.min(units.dp(18), parent.width * 0.13))
                font.bold: true
                elide: Text.ElideRight
                width: parent.width
            }
            Rectangle {
                width: parent.width
                height: units.gu(0.55)
                radius: height / 2
                color: Helpers.rgba(clockState.effectiveFg, 0.14)
                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * Math.max(0.05, Math.min(1.0, parts.dayProgress))
                    color: clockState.effectiveMin
                }
            }
        }
    }
}
