import QtQuick 2.15
import QtQuick.Controls 2.15 as Controls
import "../ClockHelpers.js" as Helpers

Item {
    id: containerRoot
    property var clockState
    property bool compactMode: false

    readonly property var faceSources: [
        "EditorialFace.qml",
        "FlipClockFace.qml",
        "SegmentLedFace.qml",
        "NeonGlowFace.qml",
        "AnalogDeskFace.qml",
        "DotMatrixFace.qml",
        "WallpaperDepthFace.qml",
        "WordClockFace.qml",
        "BinaryLedFace.qml"
    ]

    property bool _syncingFromState: false

    function syncFromState() {
        if (!clockState) return;
        var idx = Helpers.findFaceIndex(clockState.faceId);
        if (faceSwipe.currentIndex !== idx) {
            _syncingFromState = true;
            faceSwipe.currentIndex = idx;
            _syncingFromState = false;
        }
    }

    Controls.SwipeView {
        id: faceSwipe
        anchors.fill: parent
        clip: true
        interactive: clockState ? !clockState.touchLocked : true

        onCurrentIndexChanged: {
            if (_syncingFromState || !clockState) return;
            if (currentIndex >= 0 && currentIndex < Helpers.FACES.length) {
                clockState.faceId = Helpers.FACES[currentIndex].id;
            }
        }

        Repeater {
            model: containerRoot.faceSources.length
            Item {
                Loader {
                    id: faceLoader
                    anchors.fill: parent
                    property bool shouldLoad: Math.abs(index - faceSwipe.currentIndex) <= 1
                    onShouldLoadChanged: {
                        if (shouldLoad && status === Loader.Null) {
                            setSource(containerRoot.faceSources[index], {
                                clockState: containerRoot.clockState,
                                compactMode: containerRoot.compactMode
                            });
                        } else if (!shouldLoad && status !== Loader.Null) {
                            source = "";
                        }
                    }
                    Component.onCompleted: {
                        if (shouldLoad) {
                            setSource(containerRoot.faceSources[index], {
                                clockState: containerRoot.clockState,
                                compactMode: containerRoot.compactMode
                            });
                        }
                    }
                }
            }
        }
    }

    Connections {
        target: clockState || null
        function onFaceIdChanged() { containerRoot.syncFromState(); }
    }

    Component.onCompleted: syncFromState()
}
