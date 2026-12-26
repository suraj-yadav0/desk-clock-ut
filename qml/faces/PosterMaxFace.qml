import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: posterMaxRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string layoutPref: clockState.posterMaxLayout || "auto"
    readonly property bool isStacked: {
        if (layoutPref === "stacked") return true;
        if (layoutPref === "inline") return false;
        return (width / Math.max(1, height)) < 1.28;
    }

    readonly property real padX: compactMode ? width * 0.03 : width * 0.025
    readonly property real padY: compactMode ? height * 0.03 : height * 0.03
    readonly property real railW: (!compactMode && !isStacked && width > units.gu(36)) ? units.gu(4.2) : 0
    readonly property real footerH: (compactMode || isStacked) ? Math.max(units.gu(3.2), height * 0.085) : 0
    readonly property real availW: Math.max(80, width - padX * 2 - railW - (railW > 0 ? units.gu(1.2) : 0))
    readonly property real availH: Math.max(80, height - padY * 2 - footerH - (footerH > 0 ? units.gu(0.8) : 0))

    readonly property real rawDigitPx: isStacked
        ? Math.min(availW * 0.78, availH * 0.62) * clockState.clockScale
        : Math.min(availW * 0.42, availH * 0.92) * clockState.clockScale

    // Edge-to-edge numeral canvas container
    Item {
        id: heroBox
        x: posterMaxRoot.padX
        y: posterMaxRoot.padY
        width: posterMaxRoot.availW
        height: posterMaxRoot.availH

        Item {
            id: cluster
            anchors.centerIn: parent
            width: posterMaxRoot.isStacked ? stackedCol.implicitWidth : inlineRow.implicitWidth
            height: posterMaxRoot.isStacked ? stackedCol.implicitHeight : inlineRow.implicitHeight
            transformOrigin: Item.Center
            scale: Math.min(
                1.0,
                posterMaxRoot.availW / Math.max(1, width),
                posterMaxRoot.availH / Math.max(1, height)
            )

            Column {
                id: stackedCol
                visible: posterMaxRoot.isStacked
                anchors.centerIn: parent
                spacing: -posterMaxRoot.rawDigitPx * 0.24

                StylizedClockText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parts.hourStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveFg
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(56, posterMaxRoot.rawDigitPx)
                    fontWeight: Font.Black
                    letterSpacing: -posterMaxRoot.rawDigitPx * 0.04
                }

                StylizedClockText {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(56, posterMaxRoot.rawDigitPx)
                    fontWeight: Font.Black
                    letterSpacing: -posterMaxRoot.rawDigitPx * 0.04
                }
            }

            Row {
                id: inlineRow
                visible: !posterMaxRoot.isStacked
                anchors.centerIn: parent
                spacing: Math.max(6, posterMaxRoot.rawDigitPx * 0.04)

                StylizedClockText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.hourStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveFg
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(56, posterMaxRoot.rawDigitPx)
                    fontWeight: Font.Black
                    letterSpacing: -posterMaxRoot.rawDigitPx * 0.04
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(5, posterMaxRoot.rawDigitPx * 0.045)
                    height: posterMaxRoot.rawDigitPx * 0.68
                    radius: width / 2
                    color: clockState.effectiveAccent
                    opacity: (!clockState.blinkColon || parts.seconds % 2 === 0) ? 0.92 : 0.22
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                }

                StylizedClockText {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.minStr
                    finish: clockState.digitFinish
                    primaryColor: clockState.effectiveMin
                    secondaryColor: clockState.effectiveAccent
                    fontFamily: clockState.fontFamily
                    pixelSize: Math.max(56, posterMaxRoot.rawDigitPx)
                    fontWeight: Font.Black
                    letterSpacing: -posterMaxRoot.rawDigitPx * 0.04
                }
            }
        }
    }

    // Vertical right metadata rail when solo & inline landscape
    Item {
        visible: posterMaxRoot.railW > 0
        anchors.right: parent.right
        anchors.rightMargin: posterMaxRoot.padX
        anchors.verticalCenter: heroBox.verticalCenter
        width: posterMaxRoot.railW
        height: Math.min(posterMaxRoot.availH * 0.92, parent.height * 0.86)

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
            anchors.horizontalCenterOffset: units.gu(0.5)
            width: parent.height
            height: units.gu(3.2)
            rotation: -90

            Row {
                anchors.centerIn: parent
                spacing: units.gu(1.4)
                transformOrigin: Item.Center
                scale: Math.min(1.0, (parent.width * 0.92) / Math.max(1, implicitWidth))

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.dateText.toUpperCase()
                    color: clockState.effectiveFg
                    opacity: 0.84
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(11, Math.min(18, posterMaxRoot.height * 0.042))
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                }

                Text {
                    visible: !clockState.use24h
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.ampm
                    color: clockState.effectiveAccent
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(11, Math.min(18, posterMaxRoot.height * 0.042))
                    font.weight: Font.Black
                }

                Text {
                    visible: clockState.showSeconds
                    anchors.verticalCenter: parent.verticalCenter
                    text: ":" + parts.secStr
                    color: clockState.effectiveAccent
                    font.family: "Ubuntu Mono"
                    font.pixelSize: Math.max(12, Math.min(20, posterMaxRoot.height * 0.045))
                    font.bold: true
                }
            }
        }
    }

    // Compact bottom date + seconds bar (used when stacked or when widgets are present)
    Rectangle {
        visible: posterMaxRoot.footerH > 0
        anchors.bottom: parent.bottom
        anchors.bottomMargin: posterMaxRoot.padY
        anchors.horizontalCenter: parent.horizontalCenter
        height: Math.min(posterMaxRoot.footerH, units.gu(3.6))
        width: Math.min(posterMaxRoot.width * 0.92, footerRow.implicitWidth + units.gu(2.8))
        radius: height / 2
        color: Helpers.rgba(clockState.effectiveFg, 0.09)

        Row {
            id: footerRow
            anchors.centerIn: parent
            spacing: units.gu(1.2)
            transformOrigin: Item.Center
            scale: Math.min(1.0, (parent.width - units.gu(2.0)) / Math.max(1, implicitWidth))

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: parts.dateText.toUpperCase()
                color: clockState.effectiveFg
                opacity: 0.86
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(11, Math.min(16, posterMaxRoot.height * 0.038))
                font.weight: Font.Bold
                font.letterSpacing: 1.1
            }

            Text {
                visible: !clockState.use24h
                anchors.verticalCenter: parent.verticalCenter
                text: parts.ampm
                color: clockState.effectiveAccent
                font.family: clockState.fontFamily
                font.pixelSize: Math.max(11, Math.min(15, posterMaxRoot.height * 0.036))
                font.bold: true
            }

            Text {
                visible: clockState.showSeconds
                anchors.verticalCenter: parent.verticalCenter
                text: ":" + parts.secStr
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(12, Math.min(17, posterMaxRoot.height * 0.04))
                font.bold: true
            }
        }
    }
}
