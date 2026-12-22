import QtQuick 2.15
import "../components"

Item {
    id: flipRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property int cardCount: clockState.showSeconds ? 3 : 2
    readonly property real cardWidth: Math.min((width * 0.90) / cardCount, height * (compactMode ? 0.50 : 0.55)) * clockState.clockScale
    readonly property real cardHeight: cardWidth * 1.14

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 8 : 12, flipRoot.height * (compactMode ? 0.035 : 0.05))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (flipRoot.width * 0.94) / Math.max(1, implicitWidth), (flipRoot.height * 0.94) / Math.max(1, implicitHeight))

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.max(8, flipRoot.cardWidth * 0.09)

            FlipCard {
                width: flipRoot.cardWidth
                height: flipRoot.cardHeight
                text: parts.hourStr
                cardStyle: clockState.flipStyle
                fgColor: clockState.effectiveFg
                accentColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                digitPixelSize: flipRoot.cardHeight * 0.62
                cornerBadge: clockState.use24h ? "" : parts.ampm
            }

            FlipCard {
                width: flipRoot.cardWidth
                height: flipRoot.cardHeight
                text: parts.minStr
                cardStyle: clockState.flipStyle
                fgColor: clockState.effectiveMin
                accentColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                digitPixelSize: flipRoot.cardHeight * 0.62
            }

            FlipCard {
                visible: clockState.showSeconds
                width: flipRoot.cardWidth * 0.78
                height: flipRoot.cardHeight * 0.78
                anchors.bottom: parent.bottom
                text: parts.secStr
                cardStyle: clockState.flipStyle
                fgColor: clockState.effectiveAccent
                accentColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                digitPixelSize: flipRoot.cardHeight * 0.46
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parts.dateText
            color: clockState.effectiveFg
            opacity: 0.78
            font.family: clockState.fontFamily
            font.pixelSize: Math.max(13, Math.min(22, flipRoot.height * 0.05))
            font.weight: Font.Medium
            font.letterSpacing: 1.0
        }
    }
}
