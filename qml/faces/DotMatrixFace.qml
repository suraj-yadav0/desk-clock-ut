import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: matrixRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string h0: parts.hourStr.length === 2 ? parts.hourStr.charAt(0) : " "
    readonly property string h1: parts.hourStr.length === 2 ? parts.hourStr.charAt(1) : parts.hourStr.charAt(0)
    readonly property string m0: parts.minStr.charAt(0)
    readonly property string m1: parts.minStr.charAt(1)
    readonly property bool colonOn: !clockState.blinkColon || (parts.seconds % 2 === 0)

    readonly property real digitW: Math.min(width * (compactMode ? 0.165 : 0.18), height * (compactMode ? 0.36 : 0.42)) * clockState.clockScale
    readonly property real digitH: digitW * 1.4

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 8 : 12, matrixRoot.height * (compactMode ? 0.032 : 0.05))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (matrixRoot.width * 0.94) / Math.max(1, implicitWidth), (matrixRoot.height * 0.92) / Math.max(1, implicitHeight))

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: matrixRow.implicitWidth + (matrixRoot.compactMode ? 22 : 32)
            height: matrixRow.implicitHeight + (matrixRoot.compactMode ? 20 : 28)
            radius: 16
            color: Qt.rgba(0, 0, 0, clockState.effectiveLightTheme ? 0.08 : 0.42)
            border.width: 1
            border.color: Helpers.rgba(clockState.effectiveAccent, 0.25)

            Row {
                id: matrixRow
                anchors.centerIn: parent
                spacing: Math.max(6, matrixRoot.digitW * 0.16)

                PixelDotDigit {
                    width: matrixRoot.digitW
                    height: matrixRoot.digitH
                    symbol: matrixRoot.h0
                    onColor: clockState.effectiveFg
                    squareDots: clockState.matrixSquareDots
                }
                PixelDotDigit {
                    width: matrixRoot.digitW
                    height: matrixRoot.digitH
                    symbol: matrixRoot.h1
                    onColor: clockState.effectiveFg
                    squareDots: clockState.matrixSquareDots
                }
                PixelDotDigit {
                    width: matrixRoot.digitW * 0.5
                    height: matrixRoot.digitH
                    symbol: matrixRoot.colonOn ? ":" : " "
                    onColor: clockState.effectiveAccent
                    squareDots: clockState.matrixSquareDots
                }
                PixelDotDigit {
                    width: matrixRoot.digitW
                    height: matrixRoot.digitH
                    symbol: matrixRoot.m0
                    onColor: clockState.effectiveMin
                    squareDots: clockState.matrixSquareDots
                }
                PixelDotDigit {
                    width: matrixRoot.digitW
                    height: matrixRoot.digitH
                    symbol: matrixRoot.m1
                    onColor: clockState.effectiveMin
                    squareDots: clockState.matrixSquareDots
                }
            }
        }

        // Retro LED ticker line
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: tickerText.implicitWidth + units.gu(3)
            height: tickerText.implicitHeight + units.gu(1.4)
            radius: units.gu(1)
            color: Helpers.rgba(clockState.effectiveAccent, 0.12)

            Text {
                id: tickerText
                anchors.centerIn: parent
                text: (clockState.use24h ? "" : parts.ampm + "  |  ") +
                      parts.dateText.toUpperCase() +
                      (clockState.showSeconds ? ("  |  " + parts.secStr + "S") : "")
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(units.dp(13), Math.min(units.dp(20), matrixRoot.height * 0.046))
                font.bold: true
                font.letterSpacing: 1.4
            }
        }
    }
}
