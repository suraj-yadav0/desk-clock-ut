import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: faceRoot
    property var clockState
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property real baseSize: Math.min(width * (clockState.editorialStacked ? 0.56 : 0.27), height * (clockState.editorialStacked ? 0.34 : 0.52)) * clockState.clockScale
    readonly property bool colonVisible: !clockState.blinkColon || (parts.seconds % 2 === 0)

    Column {
        anchors.centerIn: parent
        spacing: Math.max(8, faceRoot.height * 0.03)
        width: parent.width * 0.94

        // Stacked mode (hours over minutes)
        Column {
            visible: clockState.editorialStacked
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: -faceRoot.baseSize * 0.14

            StylizedClockText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: parts.hourStr
                finish: clockState.digitFinish
                primaryColor: clockState.effectiveFg
                secondaryColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                pixelSize: Math.max(48, faceRoot.baseSize * 1.15)
                fontWeight: Font.Black
                letterSpacing: -faceRoot.baseSize * 0.04
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: faceRoot.baseSize * 0.06

                StylizedClockText {
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(48, faceRoot.baseSize * 1.15)
                    fontWeight: Font.Bold
                    letterSpacing: -faceRoot.baseSize * 0.04
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4
                    visible: clockState.showSeconds || !clockState.use24h

                    Text {
                        visible: !clockState.use24h
                        text: parts.ampm
                        color: clockState.effectiveAccent
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(13, faceRoot.baseSize * 0.2)
                        font.weight: Font.Bold
                    }

                    Text {
                        visible: clockState.showSeconds
                        text: parts.secStr
                        color: clockState.effectiveAccent
                        font.family: clockState.fontFamily
                        font.pixelSize: Math.max(18, faceRoot.baseSize * 0.28)
                        font.weight: Font.DemiBold
                    }
                }
            }
        }

        // Inline horizontal mode
        Row {
            visible: !clockState.editorialStacked
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: faceRoot.baseSize * 0.04

            StylizedClockText {
                id: hourText
                anchors.verticalCenter: parent.verticalCenter
                text: parts.hourStr
                finish: clockState.digitFinish
                primaryColor: clockState.effectiveFg
                secondaryColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                pixelSize: Math.max(48, faceRoot.baseSize * 1.12)
                fontWeight: Font.Bold
                letterSpacing: -faceRoot.baseSize * 0.03
            }

            Text {
                anchors.verticalCenter: hourText.verticalCenter
                text: ":"
                color: clockState.effectiveAccent
                opacity: faceRoot.colonVisible ? 1.0 : 0.22
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(44, faceRoot.baseSize * 1.02)
                font.weight: Font.Light
                Behavior on opacity { NumberAnimation { duration: 180 } }
            }

            StylizedClockText {
                anchors.verticalCenter: hourText.verticalCenter
                text: parts.minStr
                finish: clockState.digitFinish
                primaryColor: clockState.effectiveMin
                secondaryColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                pixelSize: Math.max(48, faceRoot.baseSize * 1.12)
                fontWeight: Font.Medium
                letterSpacing: -faceRoot.baseSize * 0.03
            }

            Column {
                anchors.verticalCenter: hourText.verticalCenter
                spacing: 4
                visible: clockState.showSeconds || !clockState.use24h

                Text {
                    visible: !clockState.use24h
                    text: parts.ampm
                    color: clockState.effectiveAccent
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(12, faceRoot.baseSize * 0.19)
                    font.weight: Font.Bold
                }

                Text {
                    visible: clockState.showSeconds
                    text: parts.secStr
                    color: clockState.effectiveAccent
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(18, faceRoot.baseSize * 0.27)
                    font.weight: Font.DemiBold
                }
            }
        }

        // Date capsule
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            height: dateLbl.implicitHeight + units.gu(1.4)
            width: dateLbl.implicitWidth + units.gu(3.2)
            radius: height / 2
            color: Helpers.rgba(clockState.effectiveFg, 0.08)

            Text {
                id: dateLbl
                anchors.centerIn: parent
                text: parts.dateText
                color: clockState.effectiveFg
                opacity: 0.86
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(units.dp(14), Math.min(units.dp(24), faceRoot.height * 0.055))
                font.weight: Font.Medium
                font.letterSpacing: 0.6
            }
        }
    }
}
