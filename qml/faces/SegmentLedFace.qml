import QtQuick 2.15
import QtGraphicalEffects 1.0
import "../components"

Item {
    id: segRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string h0: parts.hourStr.length === 2 ? parts.hourStr.charAt(0) : " "
    readonly property string h1: parts.hourStr.length === 2 ? parts.hourStr.charAt(1) : parts.hourStr.charAt(0)
    readonly property string m0: parts.minStr.charAt(0)
    readonly property string m1: parts.minStr.charAt(1)
    readonly property string s0: parts.secStr.charAt(0)
    readonly property string s1: parts.secStr.charAt(1)
    readonly property bool colonLit: !clockState.blinkColon || (parts.seconds % 2 === 0)

    readonly property real digitW: Math.min(
        width * (clockState.showSeconds ? (compactMode ? 0.138 : 0.148) : (compactMode ? 0.185 : 0.20)),
        height * (compactMode ? 0.30 : 0.36)
    ) * clockState.clockScale
    readonly property real digitH: digitW * 1.72

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 8 : 14, segRoot.height * (compactMode ? 0.035 : 0.06))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (segRoot.width * 0.94) / Math.max(1, implicitWidth), (segRoot.height * 0.92) / Math.max(1, implicitHeight))

        Item {
            id: segRowWrapper
            anchors.horizontalCenter: parent.horizontalCenter
            width: segRow.width
            height: segRow.height

            Row {
                id: segRow
                spacing: Math.max(6, segRoot.digitW * 0.14)

                SevenSegmentDigit {
                    width: segRoot.digitW
                    height: segRoot.digitH
                    digit: segRoot.h0
                    onColor: clockState.effectiveFg
                    slanted: clockState.segmentSlant
                }
                SevenSegmentDigit {
                    width: segRoot.digitW
                    height: segRoot.digitH
                    digit: segRoot.h1
                    onColor: clockState.effectiveFg
                    slanted: clockState.segmentSlant
                }

                // Colon dots
                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: segRoot.digitH * 0.26
                    width: Math.max(10, segRoot.digitW * 0.26)

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.max(6, segRoot.digitW * 0.16)
                        height: width
                        radius: width / 2
                        color: clockState.effectiveAccent
                        opacity: segRoot.colonLit ? 1.0 : 0.12
                    }
                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: Math.max(6, segRoot.digitW * 0.16)
                        height: width
                        radius: width / 2
                        color: clockState.effectiveAccent
                        opacity: segRoot.colonLit ? 1.0 : 0.12
                    }
                }

                SevenSegmentDigit {
                    width: segRoot.digitW
                    height: segRoot.digitH
                    digit: segRoot.m0
                    onColor: clockState.effectiveMin
                    slanted: clockState.segmentSlant
                }
                SevenSegmentDigit {
                    width: segRoot.digitW
                    height: segRoot.digitH
                    digit: segRoot.m1
                    onColor: clockState.effectiveMin
                    slanted: clockState.segmentSlant
                }

                // Seconds + AM/PM column
                Row {
                    visible: clockState.showSeconds
                    anchors.bottom: parent.bottom
                    spacing: Math.max(4, segRoot.digitW * 0.08)

                    SevenSegmentDigit {
                        width: segRoot.digitW * 0.62
                        height: segRoot.digitH * 0.62
                        digit: segRoot.s0
                        onColor: clockState.effectiveAccent
                        slanted: clockState.segmentSlant
                    }
                    SevenSegmentDigit {
                        width: segRoot.digitW * 0.62
                        height: segRoot.digitH * 0.62
                        digit: segRoot.s1
                        onColor: clockState.effectiveAccent
                        slanted: clockState.segmentSlant
                    }
                }
            }

            Glow {
                anchors.fill: segRow
                source: segRow
                radius: 12
                samples: 17
                spread: 0.25
                color: clockState.effectiveAccent
                opacity: clockState.isNightActive ? 0.2 : 0.45
                visible: !clockState.effectiveLightTheme
            }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16

            Text {
                visible: !clockState.use24h
                text: parts.ampm
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(14, segRoot.height * 0.05)
                font.bold: true
            }

            Text {
                text: parts.dateText.toUpperCase()
                color: clockState.effectiveFg
                opacity: 0.72
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(13, Math.min(20, segRoot.height * 0.048))
                font.letterSpacing: 1.5
            }
        }
    }
}
