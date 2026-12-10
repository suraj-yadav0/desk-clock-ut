import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Item {
    id: stRoot
    property var clockState
    property var powerAndSensors

    property string mode: "timer" // "timer" or "stopwatch"

    // Quick Countdown state
    property int presetMinutes: 5
    property int timerRemainingSec: 300
    property bool timerRunning: false

    // Stopwatch state
    property int swElapsedMs: 0
    property bool swRunning: false
    property real _swLastMs: 0
    property var swLaps: []

    property bool _countedActive: false
    function updateActiveCount() {
        var nowActive = timerRunning || swRunning;
        if (nowActive !== _countedActive && clockState) {
            _countedActive = nowActive;
            clockState.activeTimerCount += nowActive ? 1 : -1;
        }
    }

    onTimerRunningChanged: updateActiveCount()
    onSwRunningChanged: updateActiveCount()
    Component.onDestruction: {
        if (_countedActive && clockState) {
            _countedActive = false;
            clockState.activeTimerCount = Math.max(0, clockState.activeTimerCount - 1);
        }
    }

    function selectPreset(mins) {
        timerRunning = false;
        presetMinutes = mins;
        timerRemainingSec = mins * 60;
    }

    Timer {
        interval: 1000
        repeat: true
        running: stRoot.timerRunning
        onTriggered: {
            if (stRoot.timerRemainingSec > 1) {
                stRoot.timerRemainingSec -= 1;
            } else {
                stRoot.timerRemainingSec = 0;
                stRoot.timerRunning = false;
                if (powerAndSensors) powerAndSensors.playTimerDone();
            }
        }
    }

    Timer {
        interval: 100
        repeat: true
        running: stRoot.swRunning
        onTriggered: {
            var cur = Date.now();
            if (stRoot._swLastMs > 0) {
                stRoot.swElapsedMs += (cur - stRoot._swLastMs);
            }
            stRoot._swLastMs = cur;
        }
    }

    function formatStopwatch(ms) {
        var totalTenths = Math.floor(ms / 100);
        var tenths = totalTenths % 10;
        var totalSec = Math.floor(totalTenths / 10);
        return Helpers.formatDuration(totalSec) + "." + tenths;
    }

    Column {
        anchors.fill: parent
        spacing: Math.max(8, height * 0.04)

        // Sub-mode switcher
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: units.gu(1)

            Repeater {
                model: [
                    { id: "timer", label: "Quick Timer" },
                    { id: "stopwatch", label: "Stopwatch" }
                ]
                Rectangle {
                    property bool active: stRoot.mode === modelData.id
                    height: units.gu(3.4)
                    width: lbl.implicitWidth + units.gu(2.4)
                    radius: height / 2
                    color: active ? clockState.effectiveAccent : Helpers.rgba(clockState.effectiveFg, 0.08)

                    Text {
                        id: lbl
                        anchors.centerIn: parent
                        text: modelData.label
                        color: active ? (clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17") : clockState.effectiveFg
                        font.pixelSize: units.dp(12)
                        font.bold: active
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: stRoot.mode = modelData.id
                    }
                }
            }
        }

        // Countdown view
        Column {
            width: parent.width
            spacing: units.gu(1.2)
            visible: stRoot.mode === "timer"

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Helpers.formatDuration(stRoot.timerRemainingSec)
                color: clockState.effectiveFg
                font.family: "Ubuntu Sans Mono"
                font.pixelSize: Math.max(units.dp(28), Math.min(units.dp(44), stRoot.height * 0.22))
                font.bold: true
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(0.8)

                Repeater {
                    model: [1, 3, 5, 10, 15, 30]
                    Rectangle {
                        property bool sel: stRoot.presetMinutes === modelData
                        width: units.gu(4.4)
                        height: units.gu(3.2)
                        radius: units.gu(1)
                        color: sel ? Helpers.rgba(clockState.effectiveAccent, 0.24)
                                   : Helpers.rgba(clockState.effectiveFg, 0.08)

                        Text {
                            anchors.centerIn: parent
                            text: modelData + "m"
                            color: sel ? clockState.effectiveAccent : clockState.effectiveFg
                            font.pixelSize: units.dp(12)
                            font.bold: sel
                        }

                        MouseArea {
                            anchors.fill: parent
                            enabled: !clockState.touchLocked
                            onClicked: stRoot.selectPreset(modelData)
                        }
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(1.2)

                Rectangle {
                    width: units.gu(10)
                    height: units.gu(3.8)
                    radius: height / 2
                    color: clockState.effectiveAccent
                    Text {
                        anchors.centerIn: parent
                        text: stRoot.timerRunning ? "Pause" : "Start"
                        color: clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17"
                        font.pixelSize: units.dp(13)
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: {
                            if (stRoot.timerRemainingSec <= 0) stRoot.timerRemainingSec = stRoot.presetMinutes * 60;
                            stRoot.timerRunning = !stRoot.timerRunning;
                        }
                    }
                }

                Rectangle {
                    width: units.gu(8.5)
                    height: units.gu(3.8)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveFg, 0.1)
                    Text {
                        anchors.centerIn: parent
                        text: "Reset"
                        color: clockState.effectiveFg
                        font.pixelSize: units.dp(13)
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: stRoot.selectPreset(stRoot.presetMinutes)
                    }
                }
            }
        }

        // Stopwatch view
        Column {
            width: parent.width
            spacing: units.gu(1)
            visible: stRoot.mode === "stopwatch"

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: stRoot.formatStopwatch(stRoot.swElapsedMs)
                color: clockState.effectiveFg
                font.family: "Ubuntu Sans Mono"
                font.pixelSize: Math.max(units.dp(26), Math.min(units.dp(40), stRoot.height * 0.2))
                font.bold: true
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(1)

                Rectangle {
                    width: units.gu(9)
                    height: units.gu(3.6)
                    radius: height / 2
                    color: clockState.effectiveAccent
                    Text {
                        anchors.centerIn: parent
                        text: stRoot.swRunning ? "Pause" : "Start"
                        color: clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17"
                        font.pixelSize: units.dp(13)
                        font.bold: true
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: {
                            if (!stRoot.swRunning) stRoot._swLastMs = Date.now();
                            stRoot.swRunning = !stRoot.swRunning;
                        }
                    }
                }

                Rectangle {
                    width: units.gu(7)
                    height: units.gu(3.6)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveFg, 0.1)
                    Text {
                        anchors.centerIn: parent
                        text: "Lap"
                        color: clockState.effectiveFg
                        font.pixelSize: units.dp(13)
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked && stRoot.swElapsedMs > 0
                        onClicked: {
                            var list = stRoot.swLaps.slice();
                            list.unshift(stRoot.formatStopwatch(stRoot.swElapsedMs));
                            if (list.length > 2) list.pop();
                            stRoot.swLaps = list;
                        }
                    }
                }

                Rectangle {
                    width: units.gu(7.5)
                    height: units.gu(3.6)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveFg, 0.1)
                    Text {
                        anchors.centerIn: parent
                        text: "Reset"
                        color: clockState.effectiveFg
                        font.pixelSize: units.dp(13)
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: {
                            stRoot.swRunning = false;
                            stRoot.swElapsedMs = 0;
                            stRoot.swLaps = [];
                        }
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: units.gu(1.5)
                visible: stRoot.swLaps.length > 0
                Repeater {
                    model: stRoot.swLaps.length
                    Text {
                        text: "L" + (stRoot.swLaps.length - index) + " " + stRoot.swLaps[index]
                        color: clockState.effectiveMin
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: units.dp(12)
                    }
                }
            }
        }
    }
}
