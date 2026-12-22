import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "components"
import "faces"
import "widgets"
import "ClockHelpers.js" as Helpers

Lomiri.Page {
    id: deskPage
    header: Item { visible: false; height: 0 }

    property var clockState
    property var powerAndSensors
    property var weatherService
    property bool hudVisible: true

    signal openSettingsRequested(int initialTab)

    function showHudTemporarily() {
        hudVisible = true;
        hudAutoHide.restart();
    }

    Timer {
        id: hudAutoHide
        interval: 6500
        repeat: false
        running: true
        onTriggered: deskPage.hudVisible = false
    }

    // Background Layer fills physical window seamlessly
    BackgroundEngine {
        anchors.fill: parent
        clockState: deskPage.clockState
    }

    // Software-rotated desk stage (supports 0 / 90 / 180 / 270 regardless of OS lock)
    Item {
        id: stage
        anchors.centerIn: parent

        readonly property int rotAngle: clockState ? clockState.computeRotationAngle(deskPage.width, deskPage.height) : 0
        readonly property bool isQuarterTurn: Math.abs(rotAngle) === 90 || Math.abs(rotAngle) === 270
        width: isQuarterTurn ? deskPage.height : deskPage.width
        height: isQuarterTurn ? deskPage.width : deskPage.height
        rotation: rotAngle

        readonly property bool isLandscape: width > height
        readonly property real safeEdge: clockState && clockState.notchSafePadding ? units.gu(2.2) : units.gu(1)
        readonly property real safeTop: clockState && clockState.notchSafePadding && !isLandscape ? units.gu(3.5) : safeEdge
        readonly property bool showWidgets: clockState && clockState.layoutMode === "split" && clockState.enabledWidgets.length > 0

        // Tap background to wake Peek or toggle HUD
        MouseArea {
            anchors.fill: parent
            z: 0
            onClicked: {
                if (powerAndSensors) powerAndSensors.triggerPeek();
                if (clockState && clockState.touchLocked) return;
                if (deskPage.hudVisible) {
                    deskPage.hudVisible = false;
                } else {
                    deskPage.showHudTemporarily();
                }
            }
        }

        // Main Desk Container with subtle pixel-drift offset
        Item {
            id: safeBox
            anchors.fill: parent
            anchors.leftMargin: stage.safeEdge + (clockState ? clockState.pixelShiftX : 0)
            anchors.rightMargin: stage.safeEdge - (clockState ? clockState.pixelShiftX : 0)
            anchors.topMargin: stage.safeTop + (clockState ? clockState.pixelShiftY : 0)
            anchors.bottomMargin: stage.safeEdge - (clockState ? clockState.pixelShiftY : 0)

            StatusStrip {
                id: topStrip
                visible: clockState ? clockState.showStatusStrip : true
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                z: 10
                clockState: deskPage.clockState
                powerAndSensors: deskPage.powerAndSensors
                hudVisible: deskPage.hudVisible
                onOpenSettingsRequested: {
                    deskPage.showHudTemporarily();
                    deskPage.openSettingsRequested(0);
                }
            }

            // Content Area (Clock Face + Optional Widget Card)
            Item {
                id: contentArea
                anchors.top: topStrip.visible ? topStrip.bottom : parent.top
                anchors.topMargin: topStrip.visible ? units.gu(0.8) : 0
                anchors.bottom: bottomHud.top
                anchors.bottomMargin: units.gu(0.8)
                anchors.left: parent.left
                anchors.right: parent.right

                // Landscape split OR hero
                FaceContainer {
                    id: faceHost
                    clockState: deskPage.clockState
                    weatherService: deskPage.weatherService
                    powerAndSensors: deskPage.powerAndSensors
                    compactMode: stage.showWidgets

                    x: 0
                    y: 0
                    width: (stage.isLandscape && stage.showWidgets) ? (parent.width * 0.56) : parent.width
                    height: (!stage.isLandscape && stage.showWidgets) ? (parent.height * 0.53) : parent.height
                }

                WidgetSlot {
                    id: widgetHost
                    visible: stage.showWidgets
                    clockState: deskPage.clockState
                    weatherService: deskPage.weatherService
                    powerAndSensors: deskPage.powerAndSensors

                    x: stage.isLandscape ? (parent.width * 0.58) : 0
                    y: stage.isLandscape ? Math.max(units.gu(0.5), (parent.height - height) / 2) : (parent.height * 0.55)
                    width: stage.isLandscape ? (parent.width * 0.42) : parent.width
                    height: stage.isLandscape ? Math.min(parent.height * 0.92, units.gu(46)) : (parent.height * 0.45)
                }
            }

            // Bottom quick HUD (face switcher dots + quick dimmer slider)
            Item {
                id: bottomHud
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: units.gu(6)
                z: 10
                opacity: deskPage.hudVisible && !(clockState && clockState.touchLocked) ? 1.0 : 0.0
                enabled: deskPage.hudVisible && !(clockState && clockState.touchLocked)
                Behavior on opacity { NumberAnimation { duration: 220 } }

                Row {
                    anchors.centerIn: parent
                    spacing: units.gu(1.8)

                    // Scalable prev/next + active face pill switcher
                    Row {
                        id: facePager
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: units.gu(0.6)
                        readonly property var faceIds: clockState ? clockState.activeFacesList : ["editorial"]
                        readonly property int curIdx: Math.max(0, faceIds.indexOf(clockState ? clockState.faceId : "editorial"))
                        readonly property string curName: clockState ? Helpers.findFace(clockState.faceId).name : "Editorial"

                        Rectangle {
                            width: units.gu(3.8)
                            height: units.gu(3.8)
                            radius: width / 2
                            color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.12)
                            visible: facePager.faceIds.length > 1
                            Lomiri.Icon {
                                anchors.centerIn: parent
                                width: units.gu(1.9)
                                height: units.gu(1.9)
                                name: "go-previous"
                                color: clockState ? clockState.effectiveFg : "#FFFFFF"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    var ids = facePager.faceIds;
                                    if (ids.length > 1) {
                                        clockState.faceId = ids[(facePager.curIdx - 1 + ids.length) % ids.length];
                                    }
                                    deskPage.showHudTemporarily();
                                }
                            }
                        }

                        Rectangle {
                            height: units.gu(3.8)
                            width: facePillLbl.implicitWidth + units.gu(2.6)
                            radius: height / 2
                            color: Helpers.rgba(clockState ? clockState.effectiveAccent : "#FFB347", 0.2)
                            border.width: 1
                            border.color: Helpers.rgba(clockState ? clockState.effectiveAccent : "#FFB347", 0.4)

                            Text {
                                id: facePillLbl
                                anchors.centerIn: parent
                                text: facePager.curName + "  " + (facePager.curIdx + 1) + "/" + facePager.faceIds.length
                                color: clockState ? clockState.effectiveFg : "#FFFFFF"
                                font.pixelSize: units.dp(12)
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    deskPage.showHudTemporarily();
                                    deskPage.openSettingsRequested(0);
                                }
                            }
                        }

                        Rectangle {
                            width: units.gu(3.8)
                            height: units.gu(3.8)
                            radius: width / 2
                            color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.12)
                            visible: facePager.faceIds.length > 1
                            Lomiri.Icon {
                                anchors.centerIn: parent
                                width: units.gu(1.9)
                                height: units.gu(1.9)
                                name: "go-next"
                                color: clockState ? clockState.effectiveFg : "#FFFFFF"
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    var ids = facePager.faceIds;
                                    if (ids.length > 1) {
                                        clockState.faceId = ids[(facePager.curIdx + 1) % ids.length];
                                    }
                                    deskPage.showHudTemporarily();
                                }
                            }
                        }
                    }

                    // Compact quick dimmer control
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: units.gu(0.8)
                        visible: stage.width >= units.gu(52)

                        Lomiri.Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            width: units.gu(2)
                            height: units.gu(2)
                            name: "display-brightness-min"
                            color: clockState ? clockState.effectiveFg : "#FFFFFF"
                            opacity: 0.7
                        }

                        Rectangle {
                            id: dimTrack
                            anchors.verticalCenter: parent.verticalCenter
                            width: units.gu(14)
                            height: units.gu(3.2)
                            color: "transparent"

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width
                                height: units.gu(0.5)
                                radius: height / 2
                                color: Qt.rgba(1, 1, 1, 0.2)

                                Rectangle {
                                    height: parent.height
                                    radius: parent.radius
                                    width: parent.width * (1.0 - (clockState ? clockState.dimmerLevel : 0) / 0.85)
                                    color: clockState ? clockState.effectiveAccent : "#FFB347"
                                }
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                x: Math.max(0, Math.min(parent.width - width, parent.width * (1.0 - (clockState ? clockState.dimmerLevel : 0) / 0.85) - width / 2))
                                width: units.gu(2)
                                height: units.gu(2)
                                radius: width / 2
                                color: clockState ? clockState.effectiveFg : "#FFFFFF"
                            }

                            MouseArea {
                                anchors.fill: parent
                                function applyX(mx) {
                                    var norm = Math.max(0.0, Math.min(1.0, mx / width));
                                    clockState.dimmerLevel = (1.0 - norm) * 0.85;
                                    deskPage.showHudTemporarily();
                                }
                                onPressed: applyX(mouse.x)
                                onPositionChanged: if (pressed) applyX(mouse.x)
                            }
                        }

                        Lomiri.Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            width: units.gu(2)
                            height: units.gu(2)
                            name: "display-brightness-max"
                            color: clockState ? clockState.effectiveFg : "#FFFFFF"
                            opacity: 0.7
                        }
                    }

                    // Floating settings button if top status strip is hidden
                    Rectangle {
                        visible: clockState && !clockState.showStatusStrip
                        width: units.gu(4.2)
                        height: units.gu(4.2)
                        radius: width / 2
                        color: Qt.rgba(1, 1, 1, 0.14)
                        Lomiri.Icon {
                            anchors.centerIn: parent
                            width: units.gu(2.2)
                            height: units.gu(2.2)
                            name: "settings"
                            color: clockState ? clockState.effectiveFg : "#FFFFFF"
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: deskPage.openSettingsRequested(0)
                        }
                    }
                }
            }
        }
    }

    // Night Dimmer Scrim over everything (tap triggers peek + wakes HUD)
    Rectangle {
        id: dimmerOverlay
        anchors.fill: parent
        color: "#000000"
        opacity: clockState ? clockState.effectiveScrimOpacity : 0.0
        visible: opacity > 0.005
        z: 50
        Behavior on opacity { NumberAnimation { duration: 350 } }
    }
}
