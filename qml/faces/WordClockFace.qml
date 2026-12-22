import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: wordRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property var wordState: Helpers.wordClockState(parts.hours24, parts.minutes)
    readonly property real cellSize: Math.min(width * (compactMode ? 0.82 : 0.86) / 11, height * (compactMode ? 0.78 : 0.84) / 10) * clockState.clockScale
    readonly property real boardW: cellSize * 11
    readonly property real boardH: cellSize * 10

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 6 : 8, wordRoot.height * (compactMode ? 0.02 : 0.03))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (wordRoot.width * 0.94) / Math.max(1, implicitWidth), (wordRoot.height * 0.92) / Math.max(1, implicitHeight))

        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: wordRoot.boardW + (wordRoot.compactMode ? 20 : 28)
            height: wordRoot.boardH + (wordRoot.compactMode ? 20 : 28)

            Rectangle {
                anchors.fill: parent
                radius: 18
                color: Helpers.rgba(clockState.effectiveFg, 0.04)
                border.width: 1
                border.color: Helpers.rgba(clockState.effectiveFg, 0.12)
            }

            // Corner exact-minute dots (+1 .. +4 minutes)
            Repeater {
                model: clockState.wordShowExactDots ? 4 : 0
                Rectangle {
                    property bool lit: index < wordRoot.wordState.extraDots
                    width: Math.max(5, wordRoot.cellSize * 0.22)
                    height: width
                    radius: width / 2
                    x: (index === 0 || index === 3) ? 10 : parent.width - width - 10
                    y: (index === 0 || index === 1) ? 10 : parent.height - width - 10
                    color: lit ? clockState.effectiveAccent : Helpers.rgba(clockState.effectiveFg, 0.15)
                }
            }

            Grid {
                anchors.centerIn: parent
                columns: 11
                rows: 10
                width: wordRoot.boardW
                height: wordRoot.boardH

                Repeater {
                    model: 110
                    Item {
                        width: wordRoot.cellSize
                        height: wordRoot.cellSize
                        property int r: Math.floor(index / 11)
                        property int c: index % 11
                        property string ch: wordRoot.wordState.rows[r].charAt(c)
                        property bool isLit: !!wordRoot.wordState.activeMap[r + "_" + c]

                        Text {
                            anchors.centerIn: parent
                            text: ch
                            color: isLit ? (r >= 5 ? clockState.effectiveAccent : clockState.effectiveFg) : clockState.effectiveFg
                            opacity: isLit ? 1.0 : 0.14
                            font.family: "Ubuntu Sans Mono"
                            font.pixelSize: Math.max(10, wordRoot.cellSize * 0.58)
                            font.weight: isLit ? Font.Bold : Font.Normal
                        }
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: parts.dateText + (clockState.wordShowExactDots && wordRoot.wordState.extraDots > 0 ? ("  |  +" + wordRoot.wordState.extraDots + "m") : "")
            color: clockState.effectiveFg
            opacity: 0.72
            font.family: clockState.fontFamily
            font.pixelSize: Math.max(units.dp(13), Math.min(units.dp(20), wordRoot.height * 0.046))
        }
    }
}
