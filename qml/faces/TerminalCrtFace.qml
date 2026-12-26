import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: crtRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string monoFont: "Noto Mono"
    readonly property real heroSize: Math.min(width * (compactMode ? 0.19 : 0.21), height * (compactMode ? 0.38 : 0.40)) * clockState.clockScale
    readonly property bool cursorOn: parts.seconds % 2 === 0

    function asciiBar(frac, slots) {
        var n = Math.max(0, Math.min(slots, Math.round(frac * slots)));
        var out = "[";
        for (var i = 0; i < slots; i++) out += (i < n ? "#" : ".");
        return out + "] " + Math.round(frac * 100) + "%";
    }

    Item {
        id: crtBezel
        anchors.centerIn: parent
        width: crtRoot.compactMode ? (parent.width * 0.94) : Math.min(parent.width * 0.94, units.gu(88))
        height: Math.min(parent.height * 0.92, crtCol.implicitHeight + (crtRoot.compactMode ? units.gu(2.4) : units.gu(3.6)))

        SurfaceFrame {
            anchors.fill: parent
            clockState: crtRoot.clockState
            styleOverride: clockState.surfaceStyle === "minimal" ? "outline" : clockState.surfaceStyle
            cornerRadius: units.gu(1.2)
        }

        // Subtle CRT scanline overlay inside terminal frame
        Canvas {
            anchors.fill: parent
            anchors.margins: 2
            visible: clockState.terminalScanlines
            opacity: 0.35
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.fillStyle = "rgba(0,0,0,0.42)";
                for (var y = 0; y < height; y += 3) {
                    ctx.fillRect(0, y, width, 1);
                }
            }
        }

        Column {
            id: crtCol
            readonly property real pad: crtRoot.compactMode ? units.gu(1.5) : units.gu(2.2)
            anchors.centerIn: parent
            width: Math.max(80, crtBezel.width - pad * 2)
            spacing: Math.max(4, crtRoot.height * (crtRoot.compactMode ? 0.018 : 0.025))
            transformOrigin: Item.Center
            scale: Math.min(1.0, (crtBezel.height - pad * 2) / Math.max(1, implicitHeight))

            // Terminal header line
            Row {
                width: parent.width
                Text {
                    width: parent.width * 0.65
                    text: "tty1 :: desk-clock"
                    color: clockState.effectiveAccent
                    font.family: crtRoot.monoFont
                    font.pixelSize: Math.max(10, Math.min(14, crtRoot.height * 0.036))
                    font.bold: true
                    elide: Text.ElideRight
                }
                Text {
                    width: parent.width * 0.35
                    horizontalAlignment: Text.AlignRight
                    text: "W" + Helpers.pad2(parts.weekNum) + "  " + (clockState.use24h ? "24H" : parts.ampm)
                    color: clockState.effectiveMin
                    font.family: crtRoot.monoFont
                    font.pixelSize: Math.max(10, Math.min(14, crtRoot.height * 0.036))
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Helpers.rgba(clockState.effectiveAccent, 0.25)
            }

            Text {
                visible: !crtRoot.compactMode
                text: "$ clock --now --format=iso"
                color: clockState.effectiveAccent
                opacity: 0.85
                font.family: crtRoot.monoFont
                font.pixelSize: Math.max(11, Math.min(15, crtRoot.height * 0.038))
            }

            // Big monospace time + blinking cursor
            Item {
                width: parent.width
                height: crtTimeRow.implicitHeight * crtTimeRow.scale

                Row {
                    id: crtTimeRow
                    spacing: 4
                    transformOrigin: Item.TopLeft
                    scale: Math.min(1.0, crtCol.width / Math.max(1, implicitWidth))

                    Text {
                        text: parts.hourStr + ":" + parts.minStr + (clockState.showSeconds ? (":" + parts.secStr) : "")
                        color: clockState.effectiveFg
                        font.family: crtRoot.monoFont
                        font.pixelSize: Math.max(32, crtRoot.heroSize)
                        font.bold: true
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: Math.max(4, crtRoot.heroSize * 0.12)
                        width: Math.max(8, crtRoot.heroSize * 0.32)
                        height: Math.max(16, crtRoot.heroSize * 0.72)
                        color: clockState.effectiveAccent
                        opacity: crtRoot.cursorOn ? 0.9 : 0.18
                        Behavior on opacity { NumberAnimation { duration: 120 } }
                    }
                }
            }

            // Telemetry lines
            Column {
                visible: clockState.terminalShowTelemetry
                width: parent.width
                spacing: 3

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: "DATE  : " + parts.dateText
                    color: clockState.effectiveMin
                    font.family: crtRoot.monoFont
                    font.pixelSize: Math.max(11, Math.min(15, crtRoot.height * 0.038))
                }

                Text {
                    width: parent.width
                    elide: Text.ElideRight
                    text: "DAY   : " + crtRoot.asciiBar(parts.dayProgress, 12)
                    color: clockState.effectiveFg
                    opacity: 0.84
                    font.family: crtRoot.monoFont
                    font.pixelSize: Math.max(11, Math.min(15, crtRoot.height * 0.038))
                }

                Text {
                    visible: !crtRoot.compactMode && weatherService && weatherService.hasData
                    width: parent.width
                    elide: Text.ElideRight
                    text: weatherService && weatherService.hasData
                        ? ("WX    : " + weatherService.formatTemp(weatherService.temperatureC) + " " + Helpers.wmoWeatherInfo(weatherService.weatherCode, weatherService.isDay).label + " @ " + clockState.weatherCity)
                        : ""
                    color: clockState.effectiveAccent
                    font.family: crtRoot.monoFont
                    font.pixelSize: Math.max(11, Math.min(15, crtRoot.height * 0.038))
                }

                Text {
                    visible: !crtRoot.compactMode
                    width: parent.width
                    elide: Text.ElideRight
                    text: "POWER : " + (powerAndSensors && powerAndSensors.batteryAvailable ? powerAndSensors.batteryStatusLabel : (clockState.shouldKeepAwake ? "Wake Lock Active" : "Sleep Allowed"))
                    color: clockState.effectiveFg
                    opacity: 0.72
                    font.family: crtRoot.monoFont
                    font.pixelSize: Math.max(11, Math.min(15, crtRoot.height * 0.038))
                }
            }
        }
    }
}
