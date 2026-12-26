import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: braunRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property bool isLightChassis: !clockState.isNightActive && clockState.braunStyle === "light_chassis"
    readonly property color chassisBg: clockState.isNightActive ? "#0A0404" : (isLightChassis ? "#EDEAE2" : "#181A1D")
    readonly property color chassisBorder: clockState.isNightActive ? "#3A0D0D" : (isLightChassis ? "#CFC8B8" : "#2D3136")
    readonly property color textPrimary: clockState.isNightActive ? "#FF453A" : (isLightChassis ? "#1A1B1E" : "#F3F4F6")
    readonly property color textSecondary: clockState.isNightActive ? "#B91C1C" : (isLightChassis ? "#5A5D64" : "#9CA3AF")
    readonly property color braunAccent: clockState.isNightActive ? "#FF6961" : "#F59E0B"

    readonly property real digitSize: Math.min(width * (compactMode ? 0.24 : 0.26), height * (compactMode ? 0.36 : 0.44)) * clockState.clockScale

    Rectangle {
        id: braunChassis
        anchors.centerIn: parent
        width: braunRoot.compactMode ? (parent.width * 0.94) : Math.min(parent.width * 0.94, units.gu(86))
        height: Math.min(parent.height * 0.92, braunCol.implicitHeight + (braunRoot.compactMode ? units.gu(3.2) : units.gu(5)))
        radius: units.gu(1.8)
        color: braunRoot.chassisBg
        border.width: 2
        border.color: braunRoot.chassisBorder

        Column {
            id: braunCol
            anchors.centerIn: parent
            width: parent.width - (braunRoot.compactMode ? units.gu(3.6) : units.gu(5.6))
            spacing: Math.max(braunRoot.compactMode ? 7 : 10, braunRoot.height * (braunRoot.compactMode ? 0.032 : 0.045))
            transformOrigin: Item.Center
            scale: Math.min(1.0, (braunChassis.width * 0.92) / Math.max(1, implicitWidth), (braunChassis.height * 0.90) / Math.max(1, implicitHeight))

            // Top row: Dieter Rams speaker grille dot matrix + model label + AM/PM
            Row {
                width: parent.width
                height: units.gu(3.6)

                Grid {
                    anchors.verticalCenter: parent.verticalCenter
                    columns: 6
                    rows: 2
                    spacing: 4
                    Repeater {
                        model: 12
                        Rectangle {
                            width: 4
                            height: 4
                            radius: 2
                            color: braunRoot.textSecondary
                            opacity: 0.55
                        }
                    }
                }

                Item { width: units.gu(1.5); height: 1 }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "AB-24"
                    color: braunRoot.textSecondary
                    font.family: clockState.fontFamily
                    font.pixelSize: units.dp(12)
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Item {
                    width: Math.max(0, parent.width - units.gu(18))
                    height: 1
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: units.gu(1.2)
                    height: units.gu(1.2)
                    radius: width / 2
                    color: clockState.hourlyChimeEnabled ? braunRoot.braunAccent : braunRoot.textSecondary
                    opacity: clockState.hourlyChimeEnabled ? 1.0 : 0.3
                }
            }

            // Crisp geometric time row
            Item {
                width: parent.width
                height: braunTimeRow.implicitHeight * braunTimeRow.scale

                Row {
                    id: braunTimeRow
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: Math.max(4, braunRoot.digitSize * 0.06)
                    transformOrigin: Item.Top
                    scale: Math.min(1.0, parent.width / Math.max(1, implicitWidth))

                    Text {
                        id: brHour
                        text: parts.hourStr
                        color: braunRoot.textPrimary
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(40, braunRoot.digitSize)
                        font.weight: Font.Bold
                        font.letterSpacing: -2
                    }

                    Text {
                        anchors.baseline: brHour.baseline
                        text: ":"
                        color: braunRoot.braunAccent
                        opacity: (!clockState.blinkColon || parts.seconds % 2 === 0) ? 1.0 : 0.2
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(38, braunRoot.digitSize * 0.94)
                        font.weight: Font.Medium
                    }

                    Text {
                        anchors.baseline: brHour.baseline
                        text: parts.minStr
                        color: braunRoot.textPrimary
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(40, braunRoot.digitSize)
                        font.weight: Font.Normal
                        font.letterSpacing: -2
                    }

                    Column {
                        anchors.verticalCenter: brHour.verticalCenter
                        spacing: 2
                        visible: clockState.showSeconds || !clockState.use24h

                        Text {
                            visible: !clockState.use24h
                            text: parts.ampm
                            color: braunRoot.braunAccent
                            font.family: clockState.fontFamily
                            font.pixelSize: Math.max(11, braunRoot.digitSize * 0.19)
                            font.bold: true
                        }

                        Text {
                            visible: clockState.showSeconds
                            text: parts.secStr
                            color: braunRoot.textSecondary
                            font.family: "Ubuntu Mono"
                            font.pixelSize: Math.max(14, braunRoot.digitSize * 0.28)
                            font.bold: true
                        }
                    }
                }
            }

            // Linear 60-second precision rule
            Item {
                width: parent.width
                height: units.gu(2)

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    height: 2
                    color: Helpers.rgba(braunRoot.textSecondary.toString(), 0.28)
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(8, parent.width * (parts.seconds / 59.0))
                    height: 3
                    radius: 1.5
                    color: braunRoot.braunAccent
                    Behavior on width { NumberAnimation { duration: 160 } }
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    x: Math.max(0, Math.min(parent.width - width, parent.width * (parts.seconds / 59.0) - width / 2))
                    width: units.gu(1.1)
                    height: units.gu(1.1)
                    radius: width / 2
                    color: braunRoot.braunAccent
                    Behavior on x { NumberAnimation { duration: 160 } }
                }
            }

            // Bottom date + weather inline rule
            Row {
                width: parent.width

                Text {
                    width: parent.width * 0.68
                    text: parts.dateText.toUpperCase()
                    color: braunRoot.textSecondary
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(11, Math.min(16, braunRoot.height * 0.044))
                    font.weight: Font.Bold
                    font.letterSpacing: 1.1
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width * 0.32
                    horizontalAlignment: Text.AlignRight
                    text: (weatherService && weatherService.hasData) ? weatherService.formatTemp(weatherService.temperatureC) : (clockState.use24h ? "24H" : parts.ampm)
                    color: braunRoot.textPrimary
                    font.family: "Ubuntu Mono"
                    font.pixelSize: Math.max(11, Math.min(16, braunRoot.height * 0.044))
                    font.bold: true
                }
            }
        }
    }
}
