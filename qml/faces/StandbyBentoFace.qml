import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: bentoRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property bool compactTiles: height < units.gu(32) || (compactMode && height < units.gu(35))
    readonly property real heroSize: Math.min(width * (compactTiles ? 0.30 : 0.27), height * (compactTiles ? 0.54 : 0.40)) * clockState.clockScale
    readonly property bool ringMode: clockState.bentoPillStyle === "ring"
    readonly property var wxInfo: Helpers.wmoWeatherInfo(
        weatherService ? weatherService.weatherCode : 0,
        weatherService ? weatherService.isDay : true
    )

    component MiniRingGauge: Canvas {
        property real frac: 0.5
        property color ringColor: "#38BDF8"
        property color trackColor: Qt.rgba(1, 1, 1, 0.14)
        onFracChanged: requestPaint()
        onRingColorChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var cx = width / 2;
            var cy = height / 2;
            var r = Math.min(cx, cy) - 4;
            if (r <= 2) return;
            ctx.beginPath();
            ctx.arc(cx, cy, r, 0, Math.PI * 2);
            ctx.strokeStyle = trackColor.toString();
            ctx.lineWidth = 4;
            ctx.stroke();

            ctx.beginPath();
            ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.max(0.03, Math.min(1.0, frac)) * Math.PI * 2);
            ctx.strokeStyle = ringColor.toString();
            ctx.lineWidth = 4;
            ctx.lineCap = "round";
            ctx.stroke();
        }
    }

    Column {
        anchors.centerIn: parent
        width: bentoRoot.compactMode ? (parent.width * 0.94) : Math.min(parent.width * 0.94, units.gu(92))
        spacing: bentoRoot.compactMode ? units.gu(1.0) : units.gu(1.4)
        transformOrigin: Item.Center
        scale: Math.min(1.0, (bentoRoot.width * 0.96) / Math.max(1, implicitWidth), (bentoRoot.height * 0.94) / Math.max(1, implicitHeight))

        // Hero clock tile
        Item {
            id: heroTile
            width: parent.width
            height: bentoRoot.compactTiles
                ? Math.max(units.gu(11), bentoRoot.height * 0.70)
                : Math.max(units.gu(12), bentoRoot.height * 0.52)

            SurfaceFrame {
                anchors.fill: parent
                clockState: bentoRoot.clockState
                cornerRadius: units.gu(2.2)
            }

            Column {
                anchors.centerIn: parent
                spacing: units.gu(0.6)
                transformOrigin: Item.Center
                scale: Math.min(1.0, (heroTile.width * 0.92) / Math.max(1, implicitWidth), (heroTile.height * 0.88) / Math.max(1, implicitHeight))

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 4

                    Text {
                        id: bh
                        text: parts.hourStr
                        color: clockState.effectiveFg
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(40, bentoRoot.heroSize)
                        font.weight: Font.Black
                    }
                    Text {
                        anchors.baseline: bh.baseline
                        text: ":"
                        color: clockState.effectiveAccent
                        opacity: (!clockState.blinkColon || parts.seconds % 2 === 0) ? 1.0 : 0.2
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(36, bentoRoot.heroSize * 0.92)
                        font.weight: Font.Light
                    }
                    Text {
                        anchors.baseline: bh.baseline
                        text: parts.minStr
                        color: clockState.effectiveMin
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(40, bentoRoot.heroSize)
                        font.weight: Font.Bold
                    }
                    Text {
                        visible: clockState.showSeconds
                        anchors.baseline: bh.baseline
                        text: " " + parts.secStr
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Mono"
                        font.pixelSize: Math.max(16, bentoRoot.heroSize * 0.34)
                        font.bold: true
                    }
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parts.dateText + (clockState.use24h ? "" : "  |  " + parts.ampm)
                    color: clockState.effectiveFg
                    opacity: 0.78
                    font.family: clockState.fontFamily
                    font.pixelSize: units.dp(14)
                    font.weight: Font.Medium
                }
            }
        }

        // Compact single-line summary when short in compactMode
        Rectangle {
            visible: bentoRoot.compactTiles
            width: parent.width
            height: units.gu(3.6)
            radius: units.gu(1.2)
            color: Helpers.rgba(clockState.effectiveFg, 0.06)

            Row {
                anchors.centerIn: parent
                spacing: units.gu(1.8)
                Text {
                    text: (weatherService && weatherService.hasData) ? (clockState.weatherCity + " " + weatherService.formatTemp(weatherService.temperatureC)) : clockState.weatherCity
                    color: clockState.effectiveAccent
                    font.family: clockState.fontFamily
                    font.pixelSize: units.dp(12.5)
                    font.bold: true
                }
                Text {
                    text: "Day " + Math.round(parts.dayProgress * 100) + "%"
                    color: clockState.effectiveMin
                    font.family: "Ubuntu Mono"
                    font.pixelSize: units.dp(12.5)
                    font.bold: true
                }
                Text {
                    text: (powerAndSensors && powerAndSensors.batteryAvailable) ? (powerAndSensors.batteryLevel + "%") : (clockState.shouldKeepAwake ? "AON" : "AUTO")
                    color: clockState.effectiveFg
                    opacity: 0.8
                    font.family: "Ubuntu Mono"
                    font.pixelSize: units.dp(12.5)
                }
            }
        }

        // 3 Modular complication tiles (hidden when compactTiles switches to single-line summary)
        Row {
            visible: !bentoRoot.compactTiles
            width: parent.width
            height: Math.max(units.gu(9.5), bentoRoot.height * 0.30)
            spacing: units.gu(1.2)

            // Tile 1: Live Weather
            Item {
                width: (parent.width - units.gu(2.4)) / 3
                height: parent.height

                SurfaceFrame {
                    anchors.fill: parent
                    clockState: bentoRoot.clockState
                    cornerRadius: units.gu(1.8)
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - units.gu(1.6)
                    spacing: units.gu(0.4)

                    Lomiri.Icon {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: units.gu(2.4)
                        height: units.gu(2.4)
                        name: bentoRoot.wxInfo.icon
                        color: clockState.effectiveAccent
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: (weatherService && weatherService.hasData) ? weatherService.formatTemp(weatherService.temperatureC) : "--°"
                        color: clockState.effectiveFg
                        font.family: clockState.fontFamily
                        font.pixelSize: units.dp(18)
                        font.bold: true
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: clockState.weatherCity
                        color: clockState.effectiveFg
                        opacity: 0.68
                        font.pixelSize: units.dp(11)
                    }
                }
            }

            // Tile 2: Power & Wake Lock
            Item {
                width: (parent.width - units.gu(2.4)) / 3
                height: parent.height

                SurfaceFrame {
                    anchors.fill: parent
                    clockState: bentoRoot.clockState
                    cornerRadius: units.gu(1.8)
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - units.gu(1.6)
                    spacing: units.gu(0.4)

                    Item {
                        visible: bentoRoot.ringMode
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: units.gu(5.2)
                        height: width
                        MiniRingGauge {
                            anchors.fill: parent
                            frac: (powerAndSensors && powerAndSensors.batteryAvailable) ? (powerAndSensors.batteryLevel / 100.0) : (clockState.shouldKeepAwake ? 1.0 : 0.3)
                            ringColor: clockState.effectiveAccent
                            trackColor: Helpers.rgba(clockState.effectiveFg, 0.14)
                        }
                        Text {
                            anchors.centerIn: parent
                            text: (powerAndSensors && powerAndSensors.batteryAvailable) ? (powerAndSensors.batteryLevel + "%") : (clockState.shouldKeepAwake ? "AON" : "OFF")
                            color: clockState.effectiveAccent
                            font.family: "Ubuntu Mono"
                            font.pixelSize: units.dp(11)
                            font.bold: true
                        }
                    }

                    Text {
                        visible: !bentoRoot.ringMode
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: (powerAndSensors && powerAndSensors.batteryAvailable) ? (powerAndSensors.batteryLevel + "%") : (clockState.shouldKeepAwake ? "AON" : "AUTO")
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Mono"
                        font.pixelSize: units.dp(18)
                        font.bold: true
                    }

                    Rectangle {
                        visible: !bentoRoot.ringMode
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width * 0.78
                        height: units.gu(0.7)
                        radius: height / 2
                        color: Helpers.rgba(clockState.effectiveFg, 0.14)

                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            width: parent.width * ((powerAndSensors && powerAndSensors.batteryAvailable) ? Math.max(0.05, powerAndSensors.batteryLevel / 100.0) : (clockState.shouldKeepAwake ? 1.0 : 0.3))
                            color: clockState.effectiveAccent
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: (powerAndSensors && powerAndSensors.isCharging) ? "Charging" : (clockState.shouldKeepAwake ? "Wake Lock" : "Sleep OK")
                        color: clockState.effectiveFg
                        opacity: 0.68
                        font.pixelSize: units.dp(11)
                    }
                }
            }

            // Tile 3: Day Progress / Ring
            Item {
                width: (parent.width - units.gu(2.4)) / 3
                height: parent.height

                SurfaceFrame {
                    anchors.fill: parent
                    clockState: bentoRoot.clockState
                    cornerRadius: units.gu(1.8)
                }

                Column {
                    anchors.centerIn: parent
                    width: parent.width - units.gu(1.6)
                    spacing: units.gu(0.4)

                    Item {
                        visible: bentoRoot.ringMode
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: units.gu(5.2)
                        height: width
                        MiniRingGauge {
                            anchors.fill: parent
                            frac: parts.dayProgress
                            ringColor: clockState.effectiveMin
                            trackColor: Helpers.rgba(clockState.effectiveFg, 0.14)
                        }
                        Text {
                            anchors.centerIn: parent
                            text: Math.round(parts.dayProgress * 100) + "%"
                            color: clockState.effectiveMin
                            font.family: "Ubuntu Mono"
                            font.pixelSize: units.dp(11)
                            font.bold: true
                        }
                    }

                    Text {
                        visible: !bentoRoot.ringMode
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: Math.round(parts.dayProgress * 100) + "%"
                        color: clockState.effectiveMin
                        font.family: "Ubuntu Mono"
                        font.pixelSize: units.dp(18)
                        font.bold: true
                    }

                    Rectangle {
                        visible: !bentoRoot.ringMode
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width * 0.78
                        height: units.gu(0.7)
                        radius: height / 2
                        color: Helpers.rgba(clockState.effectiveFg, 0.14)

                        Rectangle {
                            height: parent.height
                            radius: parent.radius
                            width: parent.width * Math.max(0.05, Math.min(1.0, parts.dayProgress))
                            color: clockState.effectiveMin
                        }
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                        text: "Day " + parts.dayOfYear + "  W" + Helpers.pad2(parts.weekNum)
                        color: clockState.effectiveFg
                        opacity: 0.68
                        font.pixelSize: units.dp(11)
                    }
                }
            }
        }
    }
}
