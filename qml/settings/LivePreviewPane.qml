import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Item {
    id: paneRoot
    objectName: "livePreviewPane"

    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property int activeTab: 0
    property string activeSubTab: ""
    property bool isLandscapeStudio: false
    property bool collapsed: false
    property bool forceCollapsed: false
    property real targetDeskWidth: units.gu(100)
    property real targetDeskHeight: units.gu(45)
    property bool suspendRender: false

    // Transient preview-only modes so testing preview layouts never alters user preferences
    property string previewLayoutMode: "auto" // "auto" | "full" | "split"
    property string previewDimmerMode: "auto" // "auto" | "on" | "off"

    signal toggleCollapsedRequested()
    signal fullScreenRequested()

    readonly property bool effectiveCollapsed: !isLandscapeStudio && (collapsed || forceCollapsed)
    readonly property var faceIds: clockState ? clockState.activeFacesList : ["editorial"]
    readonly property int currentFaceIdx: Math.max(0, faceIds.indexOf(clockState ? clockState.faceId : "editorial"))
    readonly property string currentFaceName: clockState ? Helpers.findFace(clockState.faceId).name : "Editorial"
    readonly property var currentParts: clockState ? clockState.clockParts : ({ hourStr: "00", minStr: "00", secStr: "00" })

    readonly property bool isWidgetsContext: activeTab === 2
    readonly property bool isDimmerContext: activeTab === 3 && activeSubTab === "night"
    readonly property bool isScreenContext: activeTab === 3 && activeSubTab === "screen"

    readonly property bool hasEnabledWidgets: !!clockState && clockState.enabledWidgets.length > 0
    readonly property bool deskHasWidgets: hasEnabledWidgets && clockState.layoutMode === "split" && !clockState.widgetsCollapsed
    readonly property bool effectiveShowWidgets: {
        if (!hasEnabledWidgets) return false;
        if (previewLayoutMode === "full") return false;
        if (previewLayoutMode === "split") return true;
        if (isWidgetsContext) return true;
        return deskHasWidgets;
    }

    readonly property bool hasVisibleDimmer: !!clockState && clockState.effectiveScrimOpacity > 0.04
    readonly property bool effectiveShowDimmer: {
        if (previewDimmerMode === "on") return true;
        if (previewDimmerMode === "off") return false;
        return isDimmerContext;
    }

    readonly property real safeBaseW: Math.max(units.gu(36), targetDeskWidth)
    readonly property real safeBaseH: Math.max(units.gu(36), targetDeskHeight)
    readonly property int targetRotAngle: clockState ? clockState.computeRotationAngle(safeBaseW, safeBaseH) : 0
    readonly property bool isTargetPortrait: {
        var quarterTurn = Math.abs(targetRotAngle) === 90 || Math.abs(targetRotAngle) === 270;
        var w = quarterTurn ? safeBaseH : safeBaseW;
        var h = quarterTurn ? safeBaseW : safeBaseH;
        return h > w;
    }

    function stepFace(delta) {
        if (!clockState || faceIds.length <= 1) return;
        var nextIdx = (currentFaceIdx + delta + faceIds.length) % faceIds.length;
        clockState.activePresetId = "";
        clockState.faceId = faceIds[nextIdx];
    }

    function cycleLayoutPreview() {
        if (!hasEnabledWidgets) return;
        if (previewLayoutMode === "auto") {
            previewLayoutMode = effectiveShowWidgets ? "full" : "split";
        } else {
            previewLayoutMode = (previewLayoutMode === "split") ? "full" : "split";
        }
    }

    function toggleDimmerPreview() {
        if (previewDimmerMode === "auto") {
            previewDimmerMode = effectiveShowDimmer ? "off" : "on";
        } else {
            previewDimmerMode = (previewDimmerMode === "on") ? "off" : "on";
        }
    }

    function syncContextOverrides() {
        if (isDimmerContext && previewDimmerMode === "off") previewDimmerMode = "auto";
        if (isWidgetsContext && previewLayoutMode === "full") previewLayoutMode = "auto";
    }

    onActiveTabChanged: syncContextOverrides()
    onActiveSubTabChanged: syncContextOverrides()

    // Collapsed slim bar (portrait & OSK mode)
    Rectangle {
        id: collapsedBar
        objectName: "collapsedPreviewBar"
        visible: paneRoot.effectiveCollapsed
        anchors.fill: parent
        radius: units.gu(1.2)
        color: Helpers.STUDIO.surface
        border.width: 1
        border.color: Helpers.STUDIO.border

        Row {
            anchors.left: parent.left
            anchors.right: collapsedRightRow.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: units.gu(1.2)
            anchors.rightMargin: units.gu(0.8)
            spacing: units.gu(1.0)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: paneRoot.currentParts.hourStr + ":" + paneRoot.currentParts.minStr
                color: Helpers.STUDIO.textPrimary
                font.family: clockState ? clockState.fontFamily : "Ubuntu Sans"
                font.pixelSize: units.dp(17)
                font.bold: true
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                Rectangle { width: 8; height: 8; radius: 4; color: clockState ? clockState.effectiveFg : "#FFFFFF" }
                Rectangle { width: 8; height: 8; radius: 4; color: clockState ? clockState.effectiveMin : "#94A3B8" }
                Rectangle { width: 8; height: 8; radius: 4; color: clockState ? clockState.effectiveAccent : Helpers.STUDIO.accent }
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - units.gu(12))
                text: paneRoot.currentFaceName
                color: Helpers.STUDIO.textSecondary
                fontSize: "small"
                elide: Text.ElideRight
            }
        }

        Row {
            id: collapsedRightRow
            anchors.right: parent.right
            anchors.rightMargin: units.gu(0.8)
            anchors.verticalCenter: parent.verticalCenter
            spacing: units.gu(0.6)

            StudioPillButton {
                iconName: "view-fullscreen"
                onTriggered: paneRoot.fullScreenRequested()
            }

            StudioPillButton {
                visible: !paneRoot.forceCollapsed
                labelText: "Preview"
                active: true
                onTriggered: paneRoot.toggleCollapsedRequested()
            }
        }
    }

    // Expanded studio preview frame
    Rectangle {
        id: expandedShell
        visible: !paneRoot.effectiveCollapsed
        anchors.fill: parent
        radius: units.gu(1.4)
        color: Helpers.STUDIO.surface
        border.width: 1
        border.color: Helpers.STUDIO.border
        clip: true

        // Centered preview stage well with flanking prev/next buttons
        Rectangle {
            id: stageWell
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: bottomControlBar.top
            anchors.topMargin: units.gu(0.7)
            anchors.leftMargin: units.gu(0.7)
            anchors.rightMargin: units.gu(0.7)
            anchors.bottomMargin: units.gu(0.5)
            radius: units.gu(1.0)
            color: "#090B10"
            border.width: 1
            border.color: Helpers.STUDIO.borderSubtle
            clip: true

            PreviewStage {
                id: stage
                objectName: "previewStage"
                active: !paneRoot.effectiveCollapsed && !paneRoot.suspendRender
                clockState: paneRoot.clockState
                weatherService: paneRoot.weatherService
                powerAndSensors: paneRoot.powerAndSensors
                targetDeskWidth: paneRoot.targetDeskWidth
                targetDeskHeight: paneRoot.targetDeskHeight
                showWidgets: paneRoot.effectiveShowWidgets
                showStatusBar: paneRoot.isScreenContext
                showDimmer: paneRoot.effectiveShowDimmer

                anchors.fill: parent
                anchors.leftMargin: paneRoot.faceIds.length > 1 ? units.gu(4.2) : units.gu(0.6)
                anchors.rightMargin: paneRoot.faceIds.length > 1 ? units.gu(4.2) : units.gu(0.6)
                anchors.topMargin: units.gu(0.5)
                anchors.bottomMargin: units.gu(0.5)

                onStageTapped: paneRoot.fullScreenRequested()
                onStepFaceRequested: paneRoot.stepFace(delta)
            }

            StudioPillButton {
                visible: paneRoot.faceIds.length > 1
                anchors.left: parent.left
                anchors.leftMargin: units.gu(0.6)
                anchors.verticalCenter: parent.verticalCenter
                iconName: "go-previous"
                onTriggered: paneRoot.stepFace(-1)
            }

            StudioPillButton {
                visible: paneRoot.faceIds.length > 1
                anchors.right: parent.right
                anchors.rightMargin: units.gu(0.6)
                anchors.verticalCenter: parent.verticalCenter
                iconName: "go-next"
                onTriggered: paneRoot.stepFace(1)
            }
        }

        // Single clean bottom caption & action bar
        Item {
            id: bottomControlBar
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: units.gu(0.9)
            anchors.rightMargin: units.gu(0.8)
            anchors.bottomMargin: units.gu(0.6)
            height: units.gu(3.6)

            Row {
                anchors.left: parent.left
                anchors.right: rightBarActions.left
                anchors.rightMargin: units.gu(0.8)
                anchors.verticalCenter: parent.verticalCenter
                spacing: units.gu(0.7)

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, Math.max(units.gu(6), parent.width - idxTag.width - parent.spacing))
                    text: paneRoot.currentFaceName
                    color: Helpers.STUDIO.textPrimary
                    fontSize: "small"
                    font.bold: true
                    elide: Text.ElideRight
                }

                Label {
                    id: idxTag
                    anchors.verticalCenter: parent.verticalCenter
                    text: (paneRoot.currentFaceIdx + 1) + "/" + paneRoot.faceIds.length + (paneRoot.isTargetPortrait ? "  Portrait" : "")
                    color: Helpers.STUDIO.textSecondary
                    fontSize: "x-small"
                }
            }

            Row {
                id: rightBarActions
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: units.gu(0.5)

                StudioPillButton {
                    visible: paneRoot.hasVisibleDimmer || paneRoot.isDimmerContext
                    labelText: paneRoot.effectiveShowDimmer ? "Dim On" : "Dim Off"
                    active: paneRoot.effectiveShowDimmer
                    onTriggered: paneRoot.toggleDimmerPreview()
                }

                StudioPillButton {
                    visible: paneRoot.hasEnabledWidgets
                    labelText: paneRoot.effectiveShowWidgets ? "Widgets" : "Solo"
                    active: paneRoot.effectiveShowWidgets
                    onTriggered: paneRoot.cycleLayoutPreview()
                }

                StudioPillButton {
                    iconName: "view-fullscreen"
                    onTriggered: paneRoot.fullScreenRequested()
                }

                StudioPillButton {
                    visible: !paneRoot.isLandscapeStudio
                    iconName: "go-up"
                    onTriggered: paneRoot.toggleCollapsedRequested()
                }
            }
        }
    }
}
