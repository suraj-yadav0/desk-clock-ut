import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: lcdRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string h0: parts.hourStr.length === 2 ? parts.hourStr.charAt(0) : " "
    readonly property string h1: parts.hourStr.length === 2 ? parts.hourStr.charAt(1) : parts.hourStr.charAt(0)
    readonly property string m0: parts.minStr.charAt(0)
    readonly property string m1: parts.minStr.charAt(1)
    readonly property string s0: parts.secStr.charAt(0)
    readonly property string s1: parts.secStr.charAt(1)
    readonly property bool colonLit: !clockState.blinkColon || (parts.seconds % 2 === 0)

    readonly property var palette: {
        if (clockState.isNightActive) {
            return { bezel: "#110505", screen: "#140404", ink: "#FF453A", ghost: Qt.rgba(1, 0.27, 0.23, 0.1), border: "#3B0A0A" };
        }
        if (clockState.lcdStyle === "gold_lcd") {
            return { bezel: "#1F1D18", screen: "#C7B276", ink: "#211907", ghost: Qt.rgba(0.13, 0.1, 0.03, 0.1), border: "#8F7D49" };
        }
        if (clockState.lcdStyle === "negative_blue") {
            return { bezel: "#111827", screen: "#0A172B", ink: "#67E8F9", ghost: Qt.rgba(0.4, 0.91, 0.98, 0.09), border: "#1E3A5F" };
        }
        if (clockState.lcdStyle === "amber_glow") {
            return { bezel: "#17120D", screen: "#261606", ink: "#FFB347", ghost: Qt.rgba(1, 0.7, 0.28, 0.1), border: "#664016" };
        }
        return { bezel: "#1C1F22", screen: "#9CAD93", ink: "#182117", ghost: Qt.rgba(0.09, 0.13, 0.09, 0.1), border: "#667460" };
    }

    readonly property real digitW: Math.min(
        width * (clockState.showSeconds ? (compactMode ? 0.125 : 0.138) : (compactMode ? 0.165 : 0.185)),
        height * (compactMode ? 0.28 : 0.34)
    ) * clockState.clockScale
    readonly property real digitH: digitW * 1.72
    readonly property var weekDays: ["SU", "MO", "TU", "WE", "TH", "FR", "SA"]
    readonly property int curDayIdx: clockState.now.getDay()

    // Outer watch / desk module bezel
    Rectangle {
        anchors.centerIn: parent
        readonly property real bezelPad: lcdRoot.compactMode ? units.gu(2.2) : units.gu(3.6)
        width: lcdScreen.width + bezelPad
        height: lcdScreen.height + bezelPad
        radius: units.gu(2.4)
        color: lcdRoot.palette.bezel
        border.width: 2
        border.color: Helpers.rgba(clockState.effectiveFg, 0.2)
        transformOrigin: Item.Center
        scale: Math.min(1.0, (lcdRoot.width * 0.95) / Math.max(1, width), (lcdRoot.height * 0.92) / Math.max(1, height))

        // Recessed LCD glass screen
        Rectangle {
            id: lcdScreen
            anchors.centerIn: parent
            width: Math.max(lcdBody.implicitWidth + (lcdRoot.compactMode ? units.gu(2.6) : units.gu(4)), units.gu(28))
            height: lcdBody.implicitHeight + (lcdRoot.compactMode ? units.gu(2.2) : units.gu(3))
            radius: units.gu(1.4)
            color: lcdRoot.palette.screen
            border.width: 2
            border.color: lcdRoot.palette.border

            // Subtle EL backlight glow
            Rectangle {
                visible: clockState.lcdBacklight && !clockState.isNightActive
                anchors.fill: parent
                radius: parent.radius
                gradient: Gradient {
                    GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.14) }
                    GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.08) }
                }
            }

            Column {
                id: lcdBody
                anchors.centerIn: parent
                spacing: Math.max(8, lcdRoot.digitH * 0.12)

                // Top status strip: Weekday pills + Date + 24H / Chime icons
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Math.max(6, lcdRoot.digitW * 0.18)

                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        Repeater {
                            model: lcdRoot.weekDays.length
                            Rectangle {
                                property bool active: index === lcdRoot.curDayIdx
                                width: dayTxt.implicitWidth + 6
                                height: dayTxt.implicitHeight + 3
                                radius: 2
                                color: active ? lcdRoot.palette.ink : "transparent"
                                Text {
                                    id: dayTxt
                                    anchors.centerIn: parent
                                    text: lcdRoot.weekDays[index]
                                    color: active ? lcdRoot.palette.screen : lcdRoot.palette.ink
                                    opacity: active ? 1.0 : 0.35
                                    font.family: "Ubuntu Mono"
                                    font.pixelSize: Math.max(9, lcdRoot.digitW * 0.25)
                                    font.bold: true
                                }
                            }
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: (clockState.now.getMonth() + 1) + "-" + Helpers.pad2(clockState.now.getDate())
                        color: lcdRoot.palette.ink
                        font.family: "Ubuntu Mono"
                        font.pixelSize: Math.max(11, lcdRoot.digitW * 0.34)
                        font.bold: true
                    }
                }

                // Main LCD digits row with ghost 88:88:88 segments
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Math.max(4, lcdRoot.digitW * 0.14)

                    // Left flags (24H / AM / PM / CHIME)
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3
                        width: Math.max(22, lcdRoot.digitW * 0.65)

                        Text {
                            text: clockState.use24h ? "24H" : parts.ampm
                            color: lcdRoot.palette.ink
                            font.family: "Ubuntu Mono"
                            font.pixelSize: Math.max(10, lcdRoot.digitW * 0.28)
                            font.bold: true
                        }
                        Text {
                            text: "ALM"
                            color: lcdRoot.palette.ink
                            opacity: clockState.hourlyChimeEnabled ? 0.9 : 0.18
                            font.family: "Ubuntu Mono"
                            font.pixelSize: Math.max(9, lcdRoot.digitW * 0.23)
                            font.bold: true
                        }
                        Text {
                            visible: powerAndSensors && powerAndSensors.batteryAvailable
                            text: (powerAndSensors ? powerAndSensors.batteryLevel : 100) + "%"
                            color: lcdRoot.palette.ink
                            opacity: 0.78
                            font.family: "Ubuntu Mono"
                            font.pixelSize: Math.max(9, lcdRoot.digitW * 0.22)
                            font.bold: true
                        }
                    }

                    SevenSegmentDigit {
                        width: lcdRoot.digitW; height: lcdRoot.digitH
                        digit: lcdRoot.h0; onColor: lcdRoot.palette.ink; offColor: lcdRoot.palette.ghost; slanted: false
                    }
                    SevenSegmentDigit {
                        width: lcdRoot.digitW; height: lcdRoot.digitH
                        digit: lcdRoot.h1; onColor: lcdRoot.palette.ink; offColor: lcdRoot.palette.ghost; slanted: false
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: lcdRoot.digitH * 0.24
                        Rectangle {
                            width: Math.max(5, lcdRoot.digitW * 0.14); height: width; radius: 1
                            color: lcdRoot.palette.ink; opacity: lcdRoot.colonLit ? 1.0 : 0.15
                        }
                        Rectangle {
                            width: Math.max(5, lcdRoot.digitW * 0.14); height: width; radius: 1
                            color: lcdRoot.palette.ink; opacity: lcdRoot.colonLit ? 1.0 : 0.15
                        }
                    }

                    SevenSegmentDigit {
                        width: lcdRoot.digitW; height: lcdRoot.digitH
                        digit: lcdRoot.m0; onColor: lcdRoot.palette.ink; offColor: lcdRoot.palette.ghost; slanted: false
                    }
                    SevenSegmentDigit {
                        width: lcdRoot.digitW; height: lcdRoot.digitH
                        digit: lcdRoot.m1; onColor: lcdRoot.palette.ink; offColor: lcdRoot.palette.ghost; slanted: false
                    }

                    Row {
                        visible: clockState.showSeconds
                        anchors.bottom: parent.bottom
                        spacing: Math.max(3, lcdRoot.digitW * 0.08)
                        SevenSegmentDigit {
                            width: lcdRoot.digitW * 0.62; height: lcdRoot.digitH * 0.62
                            digit: lcdRoot.s0; onColor: lcdRoot.palette.ink; offColor: lcdRoot.palette.ghost; slanted: false
                        }
                        SevenSegmentDigit {
                            width: lcdRoot.digitW * 0.62; height: lcdRoot.digitH * 0.62
                            digit: lcdRoot.s1; onColor: lcdRoot.palette.ink; offColor: lcdRoot.palette.ghost; slanted: false
                        }
                    }
                }
            }
        }
    }
}
