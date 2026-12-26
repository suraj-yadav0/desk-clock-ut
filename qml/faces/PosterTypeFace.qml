import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: posterRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property bool stacked: clockState.posterStacked
    readonly property real digitSize: stacked
        ? Math.min(width * (compactMode ? 0.66 : 0.74), height * (compactMode ? 0.46 : 0.51)) * clockState.clockScale
        : Math.min(width * (compactMode ? 0.36 : 0.40), height * (compactMode ? 0.68 : 0.78)) * clockState.clockScale
    readonly property string displayFont: clockState.fontFamily

    Item {
        id: posterCluster
        anchors.centerIn: parent
        readonly property real railGap: posterRoot.compactMode ? units.gu(1.0) : units.gu(1.5)
        width: mainCluster.implicitWidth + sideRail.width + railGap
        height: Math.max(units.gu(14), mainCluster.implicitHeight)
        transformOrigin: Item.Center
        scale: Math.min(1.0, (posterRoot.width * 0.95) / Math.max(1, width), (posterRoot.height * 0.94) / Math.max(1, height))

        // Vertical rotated date + week rail on the right edge
        Item {
            id: sideRail
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: posterRoot.compactMode ? units.gu(3.2) : units.gu(4.2)
            height: Math.max(units.gu(14), mainCluster.implicitHeight * 0.88)

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                width: 2
                radius: 1
                color: Helpers.rgba(clockState.effectiveAccent, 0.55)
            }

            Item {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: units.gu(0.6)
                width: sideRail.height
                height: units.gu(3.2)
                rotation: -90

                Row {
                    anchors.centerIn: parent
                    spacing: units.gu(1.4)
                    transformOrigin: Item.Center
                    scale: Math.min(1.0, (sideRail.height * 0.92) / Math.max(1, implicitWidth))

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: parts.dateText.toUpperCase()
                        color: clockState.effectiveFg
                        opacity: 0.82
                        font.family: posterRoot.displayFont
                        font.pixelSize: Math.max(11, Math.min(18, posterRoot.height * 0.042))
                        font.weight: Font.Bold
                        font.letterSpacing: 1.6
                    }

                    Text {
                        visible: !clockState.use24h
                        anchors.verticalCenter: parent.verticalCenter
                        text: parts.ampm
                        color: clockState.effectiveAccent
                        font.family: posterRoot.displayFont
                        font.pixelSize: Math.max(11, Math.min(18, posterRoot.height * 0.042))
                        font.weight: Font.Black
                    }

                    Text {
                        visible: clockState.showSeconds
                        anchors.verticalCenter: parent.verticalCenter
                        text: ":" + parts.secStr
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Mono"
                        font.pixelSize: Math.max(12, Math.min(20, posterRoot.height * 0.045))
                        font.bold: true
                    }
                }
            }
        }

        // Giant poster numerals
        Item {
            id: mainCluster
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: stacked ? stackedCol.implicitWidth : splitRow.implicitWidth
            implicitHeight: stacked ? stackedCol.implicitHeight : splitRow.implicitHeight
            width: implicitWidth
            height: implicitHeight

            Column {
                id: stackedCol
                visible: posterRoot.stacked
                anchors.centerIn: parent
                spacing: -posterRoot.digitSize * 0.22

                StylizedClockText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parts.hourStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveFg
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: posterRoot.displayFont
                    pixelSize: Math.max(56, posterRoot.digitSize)
                    fontWeight: Font.Black
                    letterSpacing: -posterRoot.digitSize * 0.04
                }

                StylizedClockText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: posterRoot.displayFont
                    pixelSize: Math.max(56, posterRoot.digitSize)
                    fontWeight: Font.Black
                    letterSpacing: -posterRoot.digitSize * 0.04
                }
            }

            Row {
                id: splitRow
                visible: !posterRoot.stacked
                anchors.centerIn: parent
                spacing: Math.max(10, posterRoot.digitSize * 0.08)

                StylizedClockText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.hourStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveFg
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: posterRoot.displayFont
                    pixelSize: Math.max(52, posterRoot.digitSize)
                    fontWeight: Font.Black
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(4, posterRoot.digitSize * 0.04)
                    height: posterRoot.digitSize * 0.72
                    radius: width / 2
                    color: clockState.effectiveAccent
                    opacity: (!clockState.blinkColon || parts.seconds % 2 === 0) ? 0.9 : 0.25
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                }

                StylizedClockText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: posterRoot.displayFont
                    pixelSize: Math.max(52, posterRoot.digitSize)
                    fontWeight: Font.Black
                }
            }
        }
    }
}
