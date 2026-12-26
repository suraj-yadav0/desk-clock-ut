import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: splitRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property bool horizontalSplit: width >= height * 1.02
    readonly property string splitStyle: clockState.giantSplitStyle || "panels"
    readonly property real gapSize: compactMode ? units.gu(1.0) : units.gu(1.6)
    readonly property real outerW: Math.max(120, width * (compactMode ? 0.94 : 0.96))
    readonly property real outerH: Math.max(120, height * (compactMode ? 0.92 : 0.93))
    readonly property real footerH: compactMode ? units.gu(3.2) : units.gu(3.8)
    readonly property real panelsH: Math.max(80, outerH - footerH - units.gu(0.8))

    readonly property real hourW: horizontalSplit ? (outerW - gapSize) * 0.53 : outerW
    readonly property real minW: horizontalSplit ? (outerW - gapSize) * 0.47 : outerW
    readonly property real hourH: horizontalSplit ? panelsH : (panelsH - gapSize) * 0.52
    readonly property real minH: horizontalSplit ? panelsH : (panelsH - gapSize) * 0.48

    readonly property real hourDigitPx: Math.min(hourW * 0.66, hourH * 0.80) * clockState.clockScale
    readonly property real minDigitPx: Math.min(minW * 0.66, minH * 0.80) * clockState.clockScale

    Item {
        anchors.centerIn: parent
        width: splitRoot.outerW
        height: splitRoot.outerH

        // Hours Panel (dominant asymmetric slab)
        Item {
            id: hourPanel
            x: 0
            y: 0
            width: splitRoot.hourW
            height: splitRoot.hourH

            SurfaceFrame {
                visible: splitRoot.splitStyle !== "minimal"
                anchors.fill: parent
                clockState: splitRoot.clockState
                styleOverride: splitRoot.splitStyle === "hairline" ? "outline" : ""
                cornerRadius: splitRoot.compactMode ? units.gu(1.8) : units.gu(2.4)
            }

            // AM/PM & label corner tag
            Text {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: splitRoot.compactMode ? units.gu(1.0) : units.gu(1.4)
                text: clockState.use24h ? "HR" : parts.ampm
                color: clockState.effectiveAccent
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(11, Math.min(15, hourPanel.height * 0.08))
                font.bold: true
                opacity: 0.85
            }

            StylizedClockText {
                anchors.centerIn: parent
                text: parts.hourStr
                finish: clockState.digitFinish
                primaryColor: clockState.effectiveFg
                secondaryColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                pixelSize: Math.max(48, splitRoot.hourDigitPx)
                fontWeight: Font.Black
                letterSpacing: -splitRoot.hourDigitPx * 0.04
                transformOrigin: Item.Center
                scale: Math.min(1.0, (hourPanel.width * 0.88) / Math.max(1, width), (hourPanel.height * 0.88) / Math.max(1, height))
            }
        }

        // Minutes Panel
        Item {
            id: minPanel
            x: splitRoot.horizontalSplit ? (hourPanel.width + splitRoot.gapSize) : 0
            y: splitRoot.horizontalSplit ? 0 : (hourPanel.height + splitRoot.gapSize)
            width: splitRoot.minW
            height: splitRoot.minH

            SurfaceFrame {
                visible: splitRoot.splitStyle !== "minimal"
                anchors.fill: parent
                clockState: splitRoot.clockState
                styleOverride: splitRoot.splitStyle === "hairline" ? "outline" : ""
                cornerRadius: splitRoot.compactMode ? units.gu(1.8) : units.gu(2.4)
            }

            Text {
                visible: !splitRoot.compactMode
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: units.gu(1.4)
                text: "MIN"
                color: clockState.effectiveMin
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(11, Math.min(14, minPanel.height * 0.08))
                font.bold: true
                opacity: 0.68
            }

            StylizedClockText {
                anchors.centerIn: parent
                text: parts.minStr
                finish: clockState.digitFinish
                primaryColor: clockState.effectiveMin
                secondaryColor: clockState.effectiveAccent
                fontFamily: clockState.fontFamily
                pixelSize: Math.max(48, splitRoot.minDigitPx)
                fontWeight: Font.Black
                letterSpacing: -splitRoot.minDigitPx * 0.04
                transformOrigin: Item.Center
                scale: Math.min(1.0, (minPanel.width * 0.88) / Math.max(1, width), (minPanel.height * 0.88) / Math.max(1, height))
            }
        }

        // Accent hairline pulse divider when borderless/minimal
        Rectangle {
            visible: splitRoot.splitStyle === "minimal"
            x: splitRoot.horizontalSplit ? (hourPanel.width + splitRoot.gapSize / 2 - width / 2) : parent.width * 0.1
            y: splitRoot.horizontalSplit ? parent.height * 0.08 : (hourPanel.height + splitRoot.gapSize / 2 - height / 2)
            width: splitRoot.horizontalSplit ? 2 : (parent.width * 0.8)
            height: splitRoot.horizontalSplit ? (splitRoot.panelsH * 0.84) : 2
            color: Helpers.rgba(clockState.effectiveAccent, (!clockState.blinkColon || parts.seconds % 2 === 0) ? 0.65 : 0.2)
            Behavior on color { ColorAnimation { duration: 180 } }
        }

        // Slim footer: live 60-second rule + Date + Seconds
        Item {
            anchors.bottom: parent.bottom
            width: parent.width
            height: splitRoot.footerH

            Rectangle {
                anchors.top: parent.top
                width: parent.width
                height: 2
                radius: 1
                color: Helpers.rgba(clockState.effectiveFg, 0.14)

                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: Math.max(6, parent.width * (parts.seconds / 59.0))
                    color: clockState.effectiveAccent
                    Behavior on width { NumberAnimation { duration: 160 } }
                }
            }

            Row {
                anchors.bottom: parent.bottom
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(1.4)
                transformOrigin: Item.Center
                scale: Math.min(1.0, (parent.width * 0.94) / Math.max(1, implicitWidth))

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.dateText.toUpperCase()
                    color: clockState.effectiveFg
                    opacity: 0.8
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(11, Math.min(16, splitRoot.height * 0.038))
                    font.weight: Font.Bold
                    font.letterSpacing: 1.0
                }

                Text {
                    visible: clockState.showSeconds
                    anchors.verticalCenter: parent.verticalCenter
                    text: parts.secStr + "s"
                    color: clockState.effectiveAccent
                    font.family: "Ubuntu Mono"
                    font.pixelSize: Math.max(12, Math.min(17, splitRoot.height * 0.04))
                    font.bold: true
                }
            }
        }
    }
}
