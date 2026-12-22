import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Item {
    id: stripRoot
    property var clockState
    property var powerAndSensors
    property bool hudVisible: true

    signal openSettingsRequested()
    signal openWidgetsRequested()

    height: units.gu(5.2)
    opacity: (stripRoot.hudVisible || (clockState && clockState.touchLocked)) ? 1.0 : 0.0
    enabled: stripRoot.hudVisible || (clockState && clockState.touchLocked)
    Behavior on opacity { NumberAnimation { duration: 220 } }

    Rectangle {
        id: leftBackdrop
        anchors.verticalCenter: leftInfo.verticalCenter
        anchors.left: leftInfo.left
        anchors.leftMargin: -units.gu(0.6)
        width: leftInfo.implicitWidth + units.gu(1.2)
        height: units.gu(4.4)
        radius: height / 2
        color: Helpers.rgba(clockState ? clockState.effectiveBg : "#000000", 0.72)
        border.width: 1
        border.color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.12)
        opacity: leftInfo.opacity
    }

    Row {
        id: leftInfo
        anchors.left: parent.left
        anchors.leftMargin: units.gu(0.6)
        anchors.verticalCenter: parent.verticalCenter
        spacing: units.gu(0.8)
        opacity: clockState.touchLocked ? 0.35 : 1.0

        // Face badge
        Rectangle {
            height: units.gu(3.4)
            width: faceLbl.implicitWidth + units.gu(2)
            radius: height / 2
            color: clockState.surfaceStyle === "outline" ? "transparent" : Helpers.rgba(clockState.effectiveFg, 0.1)
            border.width: clockState.surfaceStyle === "outline" ? 1 : 0
            border.color: Helpers.rgba(clockState.effectiveAccent, 0.45)

            Text {
                id: faceLbl
                anchors.centerIn: parent
                text: Helpers.findFace(clockState.faceId).name
                color: clockState.effectiveFg
                font.pixelSize: units.dp(13)
                font.weight: Font.DemiBold
            }
        }

        // Wake lock badge
        Rectangle {
            height: units.gu(3.4)
            width: wakeRow.implicitWidth + units.gu(1.8)
            radius: height / 2
            color: clockState.shouldKeepAwake
                ? Helpers.rgba(clockState.effectiveAccent, 0.2)
                : Helpers.rgba(clockState.effectiveFg, 0.08)

            Row {
                id: wakeRow
                anchors.centerIn: parent
                spacing: units.gu(0.5)

                Lomiri.Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: units.gu(1.8)
                    height: units.gu(1.8)
                    name: "display-brightness-symbolic"
                    color: clockState.shouldKeepAwake ? clockState.effectiveAccent : clockState.effectiveFg
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: clockState.shouldKeepAwake ? "AON" : "Sleep OK"
                    color: clockState.shouldKeepAwake ? clockState.effectiveAccent : clockState.effectiveFg
                    font.pixelSize: units.dp(12)
                    font.bold: true
                }
            }
        }

        // Battery badge (shown when valid on UT device)
        Rectangle {
            visible: powerAndSensors && powerAndSensors.batteryAvailable
            height: units.gu(3.4)
            width: batLbl.implicitWidth + units.gu(1.8)
            radius: height / 2
            color: Helpers.rgba(clockState.effectiveFg, 0.08)

            Text {
                id: batLbl
                anchors.centerIn: parent
                text: (powerAndSensors && powerAndSensors.isCharging ? "+ " : "") + (powerAndSensors ? powerAndSensors.batteryLevel : 0) + "%"
                color: (powerAndSensors && powerAndSensors.isCharging) ? clockState.effectiveAccent : clockState.effectiveFg
                font.family: "Ubuntu Sans Mono"
                font.pixelSize: units.dp(12)
                font.bold: true
            }
        }
    }

    Rectangle {
        id: rightBackdrop
        anchors.verticalCenter: rightActions.verticalCenter
        anchors.right: rightActions.right
        anchors.rightMargin: -units.gu(0.5)
        width: rightActions.implicitWidth + units.gu(1)
        height: units.gu(5.0)
        radius: height / 2
        color: Helpers.rgba(clockState ? clockState.effectiveBg : "#000000", 0.72)
        border.width: 1
        border.color: Helpers.rgba(clockState ? clockState.effectiveFg : "#FFFFFF", 0.12)
    }

    // Quick desk action pills
    Row {
        id: rightActions
        anchors.right: parent.right
        anchors.rightMargin: units.gu(0.5)
        anchors.verticalCenter: parent.verticalCenter
        spacing: units.gu(0.8)

        // Toggle widget rail / full-bleed clock
        Rectangle {
            visible: !clockState.touchLocked
            width: units.gu(4.2)
            height: units.gu(4.2)
            radius: width / 2
            readonly property bool widgetsShowing: clockState.layoutMode === "split" && !clockState.widgetsCollapsed && clockState.enabledWidgets.length > 0
            color: widgetsShowing ? Helpers.rgba(clockState.effectiveAccent, 0.22) : Helpers.rgba(clockState.effectiveFg, 0.12)
            Lomiri.Icon {
                anchors.centerIn: parent
                width: units.gu(2.1)
                height: units.gu(2.1)
                name: parent.widgetsShowing ? "view-fullscreen" : "view-grid-symbolic"
                color: parent.widgetsShowing ? clockState.effectiveAccent : clockState.effectiveFg
                opacity: clockState.enabledWidgets.length > 0 ? 1.0 : 0.55
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (clockState.enabledWidgets.length === 0) {
                        stripRoot.openWidgetsRequested();
                    } else if (clockState.layoutMode !== "split") {
                        clockState.layoutMode = "split";
                        clockState.widgetsCollapsed = false;
                    } else {
                        clockState.widgetsCollapsed = !clockState.widgetsCollapsed;
                    }
                }
            }
        }

        // Software orientation cycle
        Rectangle {
            visible: !clockState.touchLocked
            width: units.gu(4.4)
            height: units.gu(4.4)
            radius: width / 2
            color: clockState.orientationMode !== "auto"
                ? Helpers.rgba(clockState.effectiveAccent, 0.24)
                : Helpers.rgba(clockState.effectiveFg, 0.12)
            Lomiri.Icon {
                anchors.centerIn: parent
                width: units.gu(2.2)
                height: units.gu(2.2)
                name: "view-rotate"
                color: clockState.orientationMode !== "auto" ? clockState.effectiveAccent : clockState.effectiveFg
            }
            MouseArea {
                anchors.fill: parent
                onClicked: clockState.cycleOrientationMode()
            }
        }

        // Quick Night mode toggle
        Rectangle {
            visible: !clockState.touchLocked
            width: units.gu(4.4)
            height: units.gu(4.4)
            radius: width / 2
            color: clockState.isNightActive
                ? Qt.rgba(1.0, 0.27, 0.23, 0.28)
                : Helpers.rgba(clockState.effectiveFg, 0.12)
            Lomiri.Icon {
                anchors.centerIn: parent
                width: units.gu(2.2)
                height: units.gu(2.2)
                name: "night-mode"
                color: clockState.isNightActive ? "#FF6961" : clockState.effectiveFg
            }
            MouseArea {
                anchors.fill: parent
                onClicked: clockState.manualNightMode = !clockState.manualNightMode
            }
        }

        // Desk Touch-Lock (hold 1.1s to unlock when locked)
        Rectangle {
            id: lockPill
            width: clockState.touchLocked ? units.gu(14.5) : units.gu(4.4)
            height: units.gu(4.4)
            radius: height / 2
            color: clockState.touchLocked
                ? Helpers.rgba(clockState.effectiveAccent, 0.26)
                : Helpers.rgba(clockState.effectiveFg, 0.12)

            Row {
                anchors.centerIn: parent
                spacing: units.gu(0.6)
                Lomiri.Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    width: units.gu(2.1)
                    height: units.gu(2.1)
                    name: clockState.touchLocked ? "lock" : "lock-broken"
                    color: clockState.touchLocked ? clockState.effectiveAccent : clockState.effectiveFg
                }
                Text {
                    visible: clockState.touchLocked
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Hold Unlock"
                    color: clockState.effectiveAccent
                    font.pixelSize: units.dp(12)
                    font.bold: true
                }
            }

            Timer {
                id: unlockHoldTimer
                interval: 1100
                repeat: false
                onTriggered: clockState.touchLocked = false
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (!clockState.touchLocked) {
                        clockState.touchLocked = true;
                    }
                }
                onPressed: {
                    if (clockState.touchLocked) {
                        unlockHoldTimer.restart();
                    }
                }
                onReleased: unlockHoldTimer.stop()
                onCanceled: unlockHoldTimer.stop()
            }
        }

        // Settings gear
        Rectangle {
            visible: !clockState.touchLocked
            width: units.gu(4.4)
            height: units.gu(4.4)
            radius: width / 2
            color: Helpers.rgba(clockState.effectiveFg, 0.12)
            Lomiri.Icon {
                anchors.centerIn: parent
                width: units.gu(2.2)
                height: units.gu(2.2)
                name: "settings"
                color: clockState.effectiveFg
            }
            MouseArea {
                anchors.fill: parent
                onClicked: stripRoot.openSettingsRequested()
            }
        }
    }
}
