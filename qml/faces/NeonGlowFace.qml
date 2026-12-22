import QtQuick 2.15
import QtGraphicalEffects 1.0
import "../ClockHelpers.js" as Helpers

Item {
    id: neonRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property real digitSize: Math.min(width * (compactMode ? 0.27 : 0.30), height * (compactMode ? 0.48 : 0.56)) * clockState.clockScale
    readonly property bool colonLit: !clockState.blinkColon || (parts.seconds % 2 === 0)

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 8 : 12, neonRoot.height * (compactMode ? 0.032 : 0.045))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (neonRoot.width * 0.94) / Math.max(1, implicitWidth), (neonRoot.height * 0.92) / Math.max(1, implicitHeight))

        Item {
            id: tubeFrame
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(neonRoot.width * 0.94, tubeRow.implicitWidth + (neonRoot.compactMode ? 28 : 48))
            height: tubeRow.implicitHeight + (neonRoot.compactMode ? 20 : 32)

            Rectangle {
                visible: clockState.neonStyle !== "open"
                anchors.fill: parent
                radius: 22
                color: Helpers.rgba(clockState.effectiveAccent, 0.05)
                border.width: clockState.neonStyle === "double" ? 2.5 : 1.5
                border.color: Helpers.rgba(clockState.effectiveAccent, 0.42)

                Rectangle {
                    visible: clockState.neonStyle === "double"
                    anchors.fill: parent
                    anchors.margins: 6
                    radius: 17
                    color: "transparent"
                    border.width: 1
                    border.color: Helpers.rgba(clockState.effectiveMin, 0.35)
                }
            }

            Item {
                id: tubeGlowContainer
                anchors.centerIn: parent
                width: tubeRow.implicitWidth
                height: tubeRow.implicitHeight

                Row {
                    id: tubeRow
                    anchors.centerIn: parent
                    spacing: 10

                    Text {
                        id: neonHour
                        text: parts.hourStr
                        color: clockState.effectiveFg
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(44, neonRoot.digitSize)
                        font.weight: Font.Thin
                    }

                    Text {
                        anchors.baseline: neonHour.baseline
                        text: ":"
                        color: clockState.effectiveAccent
                        opacity: neonRoot.colonLit ? 1.0 : 0.15
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(40, neonRoot.digitSize * 0.92)
                        font.weight: Font.Thin
                    }

                    Text {
                        anchors.baseline: neonHour.baseline
                        text: parts.minStr
                        color: clockState.effectiveMin
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(44, neonRoot.digitSize)
                        font.weight: Font.Thin
                    }

                    Column {
                        anchors.verticalCenter: neonHour.verticalCenter
                        spacing: 2
                        visible: clockState.showSeconds || !clockState.use24h

                        Text {
                            visible: !clockState.use24h
                            text: parts.ampm
                            color: clockState.effectiveAccent
                            font.family: "Ubuntu Sans Mono"
                            font.pixelSize: Math.max(12, neonRoot.digitSize * 0.18)
                            font.weight: Font.Bold
                        }
                        Text {
                            visible: clockState.showSeconds
                            text: parts.secStr
                            color: clockState.effectiveAccent
                            font.family: "Ubuntu Sans Mono"
                            font.pixelSize: Math.max(16, neonRoot.digitSize * 0.28)
                            font.weight: Font.Light
                        }
                    }
                }

                Glow {
                    anchors.fill: tubeRow
                    source: tubeRow
                    radius: Math.round(6 + clockState.neonGlowLevel * 18)
                    samples: 25
                    spread: 0.35
                    color: clockState.effectiveAccent
                    opacity: clockState.isNightActive ? 0.35 : (0.3 + clockState.neonGlowLevel * 0.65)
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parts.dateText
            color: clockState.effectiveFg
            opacity: 0.82
            font.family: clockState.fontFamily
            font.pixelSize: Math.max(13, Math.min(22, neonRoot.height * 0.05))
            font.letterSpacing: 1.8
        }
    }
}
