import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Item {
    id: overlayRoot
    objectName: "fullScreenPreviewOverlay"

    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool showWidgets: false
    property bool showDimmer: true

    signal closeRequested()
    signal stepFaceRequested(int delta)
    signal toggleWidgetsRequested()
    signal toggleDimmerRequested()

    readonly property var faceIds: clockState ? clockState.activeFacesList : ["editorial"]
    readonly property int curIdx: Math.max(0, faceIds.indexOf(clockState ? clockState.faceId : "editorial"))
    readonly property string curName: clockState ? Helpers.findFace(clockState.faceId).name : "Editorial"
    readonly property bool hasWidgets: !!clockState && clockState.enabledWidgets.length > 0

    Rectangle {
        anchors.fill: parent
        color: "#000000"
    }

    // Absorb stray pointer events while inspect modal is open
    MouseArea {
        anchors.fill: parent
    }

    PreviewStage {
        id: fullStage
        anchors.fill: parent
        active: overlayRoot.visible
        clockState: overlayRoot.clockState
        weatherService: overlayRoot.weatherService
        powerAndSensors: overlayRoot.powerAndSensors
        targetDeskWidth: overlayRoot.width
        targetDeskHeight: overlayRoot.height
        showWidgets: overlayRoot.showWidgets
        showStatusBar: true
        showDimmer: overlayRoot.showDimmer
        fillAvailableSpace: true

        onStageTapped: overlayRoot.closeRequested()
        onStepFaceRequested: overlayRoot.stepFaceRequested(delta)
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: units.gu(1.8)
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(parent.width - units.gu(2), pillRow.implicitWidth + units.gu(2.4))
        height: units.gu(4.8)
        radius: height / 2
        color: Helpers.rgba(clockState ? clockState.effectiveBg : "#000000", 0.82)
        border.width: 1
        border.color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.2)
        z: 80

        Row {
            id: pillRow
            anchors.centerIn: parent
            spacing: units.gu(1.0)

            Rectangle {
                visible: overlayRoot.faceIds.length > 1
                width: units.gu(3.4)
                height: units.gu(3.4)
                radius: height / 2
                color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.14)
                Icon {
                    anchors.centerIn: parent
                    width: units.gu(1.7)
                    height: units.gu(1.7)
                    name: "go-previous"
                    color: clockState ? clockState.effectiveFg : "#FFFFFF"
                }
                MouseArea { anchors.fill: parent; onClicked: overlayRoot.stepFaceRequested(-1) }
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: overlayRoot.curName + " " + (overlayRoot.curIdx + 1) + "/" + overlayRoot.faceIds.length
                color: clockState ? clockState.effectiveFg : "#FFFFFF"
                fontSize: "small"
                font.bold: true
            }

            Rectangle {
                visible: overlayRoot.faceIds.length > 1
                width: units.gu(3.4)
                height: units.gu(3.4)
                radius: height / 2
                color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.14)
                Icon {
                    anchors.centerIn: parent
                    width: units.gu(1.7)
                    height: units.gu(1.7)
                    name: "go-next"
                    color: clockState ? clockState.effectiveFg : "#FFFFFF"
                }
                MouseArea { anchors.fill: parent; onClicked: overlayRoot.stepFaceRequested(1) }
            }

            Rectangle {
                visible: overlayRoot.hasWidgets
                height: units.gu(3.4)
                width: wModeLbl.implicitWidth + units.gu(1.8)
                radius: height / 2
                color: Helpers.rgba(clockState ? clockState.effectiveAccent : "#38BDF8", overlayRoot.showWidgets ? 0.28 : 0.12)
                Label {
                    id: wModeLbl
                    anchors.centerIn: parent
                    text: overlayRoot.showWidgets ? "Widgets" : "Solo"
                    color: clockState ? clockState.effectiveFg : "#FFFFFF"
                    fontSize: "x-small"
                    font.bold: true
                }
                MouseArea { anchors.fill: parent; onClicked: overlayRoot.toggleWidgetsRequested() }
            }

            Rectangle {
                visible: !!clockState && clockState.effectiveScrimOpacity > 0.04
                height: units.gu(3.4)
                width: dModeLbl.implicitWidth + units.gu(1.8)
                radius: height / 2
                color: Helpers.rgba(clockState ? clockState.effectiveAccent : "#38BDF8", overlayRoot.showDimmer ? 0.28 : 0.12)
                Label {
                    id: dModeLbl
                    anchors.centerIn: parent
                    text: overlayRoot.showDimmer ? "Dim On" : "Dim Off"
                    color: clockState ? clockState.effectiveFg : "#FFFFFF"
                    fontSize: "x-small"
                    font.bold: true
                }
                MouseArea { anchors.fill: parent; onClicked: overlayRoot.toggleDimmerRequested() }
            }

            Rectangle {
                height: units.gu(3.4)
                width: doneLbl.implicitWidth + units.gu(2.2)
                radius: height / 2
                color: clockState ? clockState.effectiveAccent : "#38BDF8"
                Label {
                    id: doneLbl
                    anchors.centerIn: parent
                    text: "Back"
                    color: (clockState && clockState.effectiveLightTheme) ? "#FFFFFF" : "#0B0F17"
                    fontSize: "x-small"
                    font.bold: true
                }
                MouseArea { anchors.fill: parent; onClicked: overlayRoot.closeRequested() }
            }
        }
    }
}
