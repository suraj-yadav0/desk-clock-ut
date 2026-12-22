import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: binRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property int dispHour: clockState.use24h ? parts.hours24 : parts.hours12
    readonly property var cols: Helpers.binaryClockColumns(dispHour, parts.minutes, parts.seconds)
    readonly property real dotSize: Math.min(width * (compactMode ? 0.105 : 0.115), height * (compactMode ? 0.14 : 0.155)) * clockState.clockScale

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 8 : 14, binRoot.height * (compactMode ? 0.03 : 0.05))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (binRoot.width * 0.94) / Math.max(1, implicitWidth), (binRoot.height * 0.92) / Math.max(1, implicitHeight))

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.max(10, binRoot.dotSize * 0.36)

            Repeater {
                model: binRoot.cols.length
                Item {
                    id: colItem
                    property int colIdx: index
                    property var colData: binRoot.cols[index]
                    property bool isSeparatorBefore: index === 2 || index === 4
                    width: binRoot.dotSize + (isSeparatorBefore ? binRoot.dotSize * 0.45 : 0)
                    height: colColumn.implicitHeight

                    Column {
                        id: colColumn
                        anchors.right: parent.right
                        spacing: Math.max(8, binRoot.dotSize * 0.28)

                        Repeater {
                            model: 4
                            Rectangle {
                                property var bitInfo: colItem.colData.bits[index]
                                width: binRoot.dotSize
                                height: binRoot.dotSize
                                radius: clockState.matrixSquareDots ? Math.max(6, width * 0.22) : width / 2
                                opacity: bitInfo.visible ? 1.0 : 0.0
                                color: bitInfo.active
                                    ? (colItem.colIdx < 2 ? clockState.effectiveFg : (colItem.colIdx < 4 ? clockState.effectiveMin : clockState.effectiveAccent))
                                    : Helpers.rgba(clockState.effectiveFg, 0.12)
                                border.width: bitInfo.active ? 0 : 1
                                border.color: Helpers.rgba(clockState.effectiveFg, 0.22)

                                Text {
                                    anchors.centerIn: parent
                                    text: bitInfo.weight
                                    visible: bitInfo.visible
                                    color: bitInfo.active ? (clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17") : clockState.effectiveFg
                                    opacity: bitInfo.active ? 0.85 : 0.45
                                    font.family: "Ubuntu Mono"
                                    font.pixelSize: Math.max(9, parent.width * 0.34)
                                    font.bold: true
                                }
                            }
                        }

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: colItem.colData.digit
                            color: clockState.effectiveFg
                            opacity: 0.72
                            font.family: "Ubuntu Mono"
                            font.pixelSize: Math.max(12, binRoot.dotSize * 0.44)
                            font.bold: true
                        }
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: (clockState.use24h ? parts.hourStr : (parts.hourStr + " " + parts.ampm)) + ":" + parts.minStr + ":" + parts.secStr + "  |  " + parts.dateText
            color: clockState.effectiveFg
            opacity: 0.74
            font.family: "Ubuntu Mono"
            font.pixelSize: Math.max(units.dp(13), Math.min(units.dp(20), binRoot.height * 0.046))
        }
    }
}
