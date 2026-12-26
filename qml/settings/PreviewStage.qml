import QtQuick 2.15
import "../components"
import "../widgets"
import "../ClockHelpers.js" as Helpers

Item {
    id: stageRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool active: true
    property real targetDeskWidth: units.gu(100)
    property real targetDeskHeight: units.gu(45)
    property bool showWidgets: false
    property bool showStatusBar: false
    property bool showDimmer: false
    property bool fillAvailableSpace: false
    property real frameRadius: units.gu(1.2)

    signal stageTapped()
    signal stepFaceRequested(int delta)

    readonly property real safeBaseW: Math.max(units.gu(36), targetDeskWidth)
    readonly property real safeBaseH: Math.max(units.gu(36), targetDeskHeight)
    readonly property int rotAngle: clockState ? clockState.computeRotationAngle(safeBaseW, safeBaseH) : 0
    readonly property bool isQuarterTurn: Math.abs(rotAngle) === 90 || Math.abs(rotAngle) === 270
    readonly property real deskW: isQuarterTurn ? safeBaseH : safeBaseW
    readonly property real deskH: isQuarterTurn ? safeBaseW : safeBaseH
    readonly property bool isTargetPortrait: deskH > deskW
    readonly property real rawAspect: deskW / Math.max(1, deskH)

    // Clamp inline portrait aspect to ~3:4 so portrait faces render legibly in compact headers
    readonly property real virtualWidth: {
        if (fillAvailableSpace) return deskW;
        return isTargetPortrait ? Math.max(units.gu(54), deskW) : Math.max(units.gu(88), deskW);
    }

    readonly property real virtualHeight: {
        if (fillAvailableSpace) return deskH;
        if (isTargetPortrait) {
            var pRatio = Math.max(1.28, Math.min(1.42, 1.0 / Math.max(0.45, rawAspect)));
            return Math.round(virtualWidth * pRatio);
        }
        var lRatio = Math.max(1.38, Math.min(2.25, rawAspect));
        return Math.round(virtualWidth / lRatio);
    }

    readonly property real stageScale: Math.min(
        Math.max(1, width) / Math.max(1, virtualWidth),
        Math.max(1, height) / Math.max(1, virtualHeight)
    )

    readonly property bool widgetsActive: showWidgets && !!clockState && clockState.enabledWidgets.length > 0

    Rectangle {
        id: frameShell
        anchors.centerIn: parent
        width: Math.max(1, Math.round(stageRoot.virtualWidth * stageRoot.stageScale))
        height: Math.max(1, Math.round(stageRoot.virtualHeight * stageRoot.stageScale))
        radius: stageRoot.fillAvailableSpace ? 0 : stageRoot.frameRadius
        color: clockState ? clockState.effectiveBg : "#000000"
        border.width: stageRoot.fillAvailableSpace ? 0 : 1
        border.color: Helpers.rgba("#FFFFFF", 0.16)
        clip: true

        Item {
            id: virtualStage
            anchors.centerIn: parent
            width: stageRoot.virtualWidth
            height: stageRoot.virtualHeight
            scale: stageRoot.stageScale
            transformOrigin: Item.Center

            BackgroundEngine {
                anchors.fill: parent
                clockState: stageRoot.clockState
            }

            Item {
                id: safeBox
                anchors.fill: parent
                readonly property bool isLandscape: virtualStage.width > virtualStage.height
                readonly property real safeEdge: clockState && clockState.notchSafePadding ? units.gu(2.2) : units.gu(1)
                readonly property real safeTop: clockState && clockState.notchSafePadding && !isLandscape ? units.gu(3.5) : safeEdge
                readonly property real clockRatio: clockState ? Math.max(0.55, Math.min(0.80, clockState.splitClockRatio)) : 0.72

                anchors.leftMargin: safeEdge
                anchors.rightMargin: safeEdge
                anchors.topMargin: safeTop
                anchors.bottomMargin: safeEdge

                Item {
                    id: contentArea
                    anchors.fill: parent

                    Loader {
                        id: faceLoader
                        clip: true
                        x: 0
                        y: 0
                        width: (safeBox.isLandscape && stageRoot.widgetsActive) ? (parent.width * safeBox.clockRatio) : parent.width
                        height: (!safeBox.isLandscape && stageRoot.widgetsActive) ? (parent.height * 0.70) : parent.height

                        Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }

                        property string loadedFaceId: ""

                        function syncFace() {
                            if (!stageRoot.active || !stageRoot.clockState) {
                                source = "";
                                loadedFaceId = "";
                                return;
                            }
                            var nextId = stageRoot.clockState.faceId;
                            if (nextId === loadedFaceId && status === Loader.Ready) {
                                return;
                            }
                            var meta = Helpers.findFace(nextId);
                            loadedFaceId = nextId;
                            setSource(Qt.resolvedUrl("../faces/" + meta.source), {
                                clockState: stageRoot.clockState,
                                weatherService: stageRoot.weatherService,
                                powerAndSensors: stageRoot.powerAndSensors,
                                compactMode: stageRoot.widgetsActive
                            });
                        }

                        onItemChanged: {
                            if (item && item.hasOwnProperty("compactMode")) {
                                item.compactMode = Qt.binding(function() { return stageRoot.widgetsActive; });
                            }
                        }

                        Component.onCompleted: syncFace()
                    }

                    Loader {
                        id: widgetLoader
                        clip: true
                        enabled: false
                        readonly property real gapPx: units.gu(1.2)
                        opacity: stageRoot.widgetsActive ? 1.0 : 0.0
                        visible: opacity > 0.01

                        x: safeBox.isLandscape ? (faceLoader.width + gapPx) : 0
                        y: safeBox.isLandscape ? 0 : (faceLoader.height + gapPx)
                        width: safeBox.isLandscape ? Math.max(units.gu(18), parent.width * (1.0 - safeBox.clockRatio) - gapPx) : parent.width
                        height: safeBox.isLandscape ? parent.height : Math.max(units.gu(14), parent.height * 0.30 - gapPx)

                        function syncWidgetSlot() {
                            if (!stageRoot.active || !stageRoot.widgetsActive || !stageRoot.clockState) {
                                source = "";
                                return;
                            }
                            if (status === Loader.Null) {
                                setSource(Qt.resolvedUrl("../widgets/WidgetSlot.qml"), {
                                    clockState: stageRoot.clockState,
                                    weatherService: stageRoot.weatherService,
                                    powerAndSensors: stageRoot.powerAndSensors
                                });
                            }
                        }

                        Component.onCompleted: syncWidgetSlot()
                    }
                }

                Loader {
                    id: statusStripLoader
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    z: 10
                    enabled: false
                    readonly property bool shouldShow: stageRoot.active && stageRoot.showStatusBar && (!clockState || clockState.showStatusStrip)

                    function syncStatusStrip() {
                        if (!shouldShow || !stageRoot.clockState) {
                            source = "";
                            return;
                        }
                        if (status === Loader.Null) {
                            setSource(Qt.resolvedUrl("../components/StatusStrip.qml"), {
                                clockState: stageRoot.clockState,
                                powerAndSensors: stageRoot.powerAndSensors,
                                hudVisible: true
                            });
                        }
                    }

                    onShouldShowChanged: syncStatusStrip()
                    Component.onCompleted: syncStatusStrip()
                }
            }

            Rectangle {
                id: dimmerOverlay
                anchors.fill: parent
                color: "#000000"
                opacity: (stageRoot.showDimmer && stageRoot.clockState) ? stageRoot.clockState.effectiveScrimOpacity : 0.0
                visible: opacity > 0.005
                z: 50
                Behavior on opacity { NumberAnimation { duration: 220 } }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        property real pressX: 0
        property bool swiped: false

        onPressed: {
            pressX = mouse.x;
            swiped = false;
        }
        onPositionChanged: {
            if (!pressed || swiped) return;
            var dx = mouse.x - pressX;
            if (Math.abs(dx) >= units.gu(5)) {
                swiped = true;
                stageRoot.stepFaceRequested(dx < 0 ? 1 : -1);
            }
        }
        onReleased: {
            if (!swiped) {
                stageRoot.stageTapped();
            }
        }
    }

    onActiveChanged: {
        faceLoader.syncFace();
        widgetLoader.syncWidgetSlot();
        statusStripLoader.syncStatusStrip();
    }
    onWidgetsActiveChanged: widgetLoader.syncWidgetSlot()
    onClockStateChanged: {
        faceLoader.syncFace();
        widgetLoader.syncWidgetSlot();
        statusStripLoader.syncStatusStrip();
    }

    Connections {
        target: stageRoot.clockState || null
        function onFaceIdChanged() { faceLoader.syncFace(); }
    }
}
