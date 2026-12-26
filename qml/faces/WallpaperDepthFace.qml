import QtQuick 2.15
import QtGraphicalEffects 1.0
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: glassRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property real heroSize: Math.min(width * (compactMode ? 0.34 : 0.38), height * (compactMode ? 0.46 : 0.54)) * clockState.clockScale
    readonly property bool colonLit: !clockState.blinkColon || (parts.seconds % 2 === 0)

    Item {
        id: glassBox
        anchors.horizontalCenter: parent.horizontalCenter
        y: {
            if (clockState.wallpaperAlign === "top") return Math.max(8, parent.height * 0.04);
            if (clockState.wallpaperAlign === "bottom") return Math.max(8, parent.height - height - parent.height * 0.04);
            return (parent.height - height) / 2;
        }
        width: Math.min(parent.width * 0.94, Math.max(glassContent.implicitWidth + (glassRoot.compactMode ? 36 : 64), parent.width * (glassRoot.compactMode ? 0.72 : 0.80)))
        height: Math.min(parent.height * 0.90, glassContent.implicitHeight + (glassRoot.compactMode ? 32 : 52))

        SurfaceFrame {
            id: glassCard
            anchors.fill: parent
            clockState: glassRoot.clockState
            cornerRadius: 28
        }

        DropShadow {
            visible: clockState.surfaceStyle !== "minimal"
            anchors.fill: glassCard
            horizontalOffset: 0
            verticalOffset: 10
            radius: 24
            samples: 25
            color: Qt.rgba(0, 0, 0, 0.45)
            source: glassCard
        }

        Column {
            id: glassContent
            anchors.centerIn: parent
            spacing: Math.max(8, glassRoot.height * 0.03)
            transformOrigin: Item.Center
            scale: Math.min(
                1.0,
                (glassBox.width - (glassRoot.compactMode ? 24 : 36)) / Math.max(1, implicitWidth),
                (glassBox.height - (glassRoot.compactMode ? 20 : 32)) / Math.max(1, implicitHeight)
            )

            // Upper date bar
            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: parts.dateText.toUpperCase()
                color: clockState.effectiveAccent
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(units.dp(14), Math.min(units.dp(22), glassRoot.height * 0.048))
                font.weight: Font.DemiBold
                font.letterSpacing: 2.2
            }

            // Hero layered time
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4

                StylizedClockText {
                    id: glassH
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.hourStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveFg
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(46, glassRoot.heroSize)
                    fontWeight: Font.Black
                    letterSpacing: -glassRoot.heroSize * 0.04
                }

                Text {
                    anchors.verticalCenter: glassH.verticalCenter
                    text: ":"
                    color: clockState.effectiveAccent
                    opacity: glassRoot.colonLit ? 0.95 : 0.2
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(42, glassRoot.heroSize * 0.92)
                    font.weight: Font.Light
                }

                StylizedClockText {
                    anchors.verticalCenter: glassH.verticalCenter
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(46, glassRoot.heroSize)
                    fontWeight: Font.Bold
                    letterSpacing: -glassRoot.heroSize * 0.04
                }
            }

            // Seconds + Photo hint pill
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(1.4)
                visible: clockState.showSeconds || !clockState.use24h

                Rectangle {
                    visible: !clockState.use24h
                    height: units.gu(3.4)
                    width: ampmLbl.implicitWidth + units.gu(2.2)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveAccent, 0.2)

                    Text {
                        id: ampmLbl
                        anchors.centerIn: parent
                        text: parts.ampm
                        color: clockState.effectiveAccent
                        font.family: clockState.fontFamily
                        font.pixelSize: units.dp(13)
                        font.bold: true
                    }
                }

                Rectangle {
                    visible: clockState.showSeconds
                    height: units.gu(3.4)
                    width: secLbl.implicitWidth + units.gu(2.2)
                    radius: height / 2
                    color: Qt.rgba(1, 1, 1, 0.1)

                    Text {
                        id: secLbl
                        anchors.centerIn: parent
                        text: parts.secStr + " sec"
                        color: clockState.effectiveFg
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: units.dp(13)
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
