import QtQuick 2.15
import QtQuick.Controls 2.15 as Controls
import "../ClockHelpers.js" as Helpers

Item {
    id: containerRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    property var activeIds: ["editorial"]
    property bool _syncingFromState: false

    function updateModelAndSync() {
        var next = clockState ? clockState.activeFacesList : ["editorial"];
        _syncingFromState = true;
        activeIds = next;
        syncFromState();
        _syncingFromState = false;
    }

    function snapCurrentView() {
        if (faceSwipe.contentItem && typeof faceSwipe.contentItem.positionViewAtIndex === "function" && faceSwipe.currentIndex >= 0) {
            faceSwipe.contentItem.positionViewAtIndex(faceSwipe.currentIndex, ListView.SnapPosition);
        }
    }

    function syncFromState() {
        if (!clockState) return;
        var idx = activeIds.indexOf(clockState.faceId);
        if (idx < 0) idx = 0;
        if (faceSwipe.currentIndex !== idx) {
            var bigJump = Math.abs(faceSwipe.currentIndex - idx) > 1;
            _syncingFromState = true;
            faceSwipe.currentIndex = idx;
            if (bigJump) snapCurrentView();
            _syncingFromState = false;
        }
    }

    Controls.SwipeView {
        id: faceSwipe
        anchors.fill: parent
        clip: true
        interactive: clockState ? !clockState.touchLocked : true

        onWidthChanged: if (!contentItem || !contentItem.moving) containerRoot.snapCurrentView()
        onHeightChanged: if (!contentItem || !contentItem.moving) containerRoot.snapCurrentView()

        Connections {
            target: faceSwipe.contentItem || null
            function onMovingChanged() {
                if (faceSwipe.contentItem && !faceSwipe.contentItem.moving) {
                    containerRoot.snapCurrentView();
                }
            }
        }

        onCurrentIndexChanged: {
            if (_syncingFromState || !clockState) return;
            if (currentIndex >= 0 && currentIndex < containerRoot.activeIds.length) {
                if (clockState.faceId !== containerRoot.activeIds[currentIndex]) {
                    clockState.faceId = containerRoot.activeIds[currentIndex];
                }
            }
        }

        Repeater {
            model: containerRoot.activeIds.length
            Item {
                clip: true
                property string itemFaceId: containerRoot.activeIds[index]
                Loader {
                    id: faceLoader
                    anchors.fill: parent
                    clip: true
                    property bool shouldLoad: Math.abs(index - faceSwipe.currentIndex) <= 1
                    function loadFace() {
                        var meta = Helpers.findFace(parent.itemFaceId);
                        setSource(meta.source, {
                            clockState: containerRoot.clockState,
                            weatherService: containerRoot.weatherService,
                            powerAndSensors: containerRoot.powerAndSensors,
                            compactMode: containerRoot.compactMode
                        });
                    }
                    onShouldLoadChanged: {
                        if (shouldLoad && status === Loader.Null) {
                            loadFace();
                        } else if (!shouldLoad && status !== Loader.Null) {
                            source = "";
                        }
                    }
                    onItemChanged: {
                        if (item) {
                            item.compactMode = Qt.binding(function() { return containerRoot.compactMode; });
                        }
                    }
                    Component.onCompleted: {
                        if (shouldLoad) loadFace();
                    }
                }
            }
        }
    }

    Connections {
        target: clockState || null
        function onFaceIdChanged() { containerRoot.syncFromState(); }
        function onActiveFacesListChanged() { containerRoot.updateModelAndSync(); }
    }

    Component.onCompleted: updateModelAndSync()
}
