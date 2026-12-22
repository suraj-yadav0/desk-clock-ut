import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Item {
    id: pomoRoot
    property var clockState
    property var powerAndSensors
    property bool isNarrowRail: false
    property bool isShortRail: false

    property string phase: "focus" // "focus", "short", "long"
    property int totalSeconds: (clockState ? clockState.pomodoroFocusMin : 25) * 60
    property int remainingSeconds: totalSeconds
    property bool running: false

    property bool _countedActive: false
    onRunningChanged: {
        if (!clockState) return;
        if (running && !_countedActive) {
            _countedActive = true;
            clockState.activeTimerCount += 1;
        } else if (!running && _countedActive) {
            _countedActive = false;
            clockState.activeTimerCount = Math.max(0, clockState.activeTimerCount - 1);
        }
    }
    Component.onDestruction: {
        if (_countedActive && clockState) {
            _countedActive = false;
            clockState.activeTimerCount = Math.max(0, clockState.activeTimerCount - 1);
        }
    }

    function phaseDuration(p) {
        if (!clockState) return 1500;
        if (p === "short") return clockState.pomodoroBreakMin * 60;
        if (p === "long") return clockState.pomodoroLongMin * 60;
        return clockState.pomodoroFocusMin * 60;
    }

    function switchPhase(p) {
        running = false;
        phase = p;
        totalSeconds = phaseDuration(p);
        remainingSeconds = totalSeconds;
    }

    function resetTimer() {
        running = false;
        totalSeconds = phaseDuration(phase);
        remainingSeconds = totalSeconds;
    }

    Timer {
        interval: 1000
        repeat: true
        running: pomoRoot.running
        onTriggered: {
            if (pomoRoot.remainingSeconds > 1) {
                pomoRoot.remainingSeconds -= 1;
                ringCanvas.requestPaint();
            } else {
                pomoRoot.remainingSeconds = 0;
                pomoRoot.running = false;
                ringCanvas.requestPaint();
                if (pomoRoot.phase === "focus" && clockState) {
                    clockState.pomodoroCompleted += 1;
                }
                if (powerAndSensors) powerAndSensors.playTimerDone();
            }
        }
    }

    Connections {
        target: clockState || null
        function onPomodoroFocusMinChanged() { if (pomoRoot.phase === "focus" && !pomoRoot.running) pomoRoot.resetTimer(); }
        function onPomodoroBreakMinChanged() { if (pomoRoot.phase === "short" && !pomoRoot.running) pomoRoot.resetTimer(); }
        function onPomodoroLongMinChanged() { if (pomoRoot.phase === "long" && !pomoRoot.running) pomoRoot.resetTimer(); }
        function onEffectiveAccentChanged() { ringCanvas.requestPaint(); }
    }

    readonly property bool horizontalLayout: isShortRail && width >= units.gu(28)

    Item {
        anchors.fill: parent

        // Progress ring + countdown
        Item {
            id: ringBox
            x: pomoRoot.horizontalLayout ? units.gu(0.5) : (parent.width - width) / 2
            y: pomoRoot.horizontalLayout ? (parent.height - height) / 2 : (phaseRow.height + units.gu(0.9))
            width: pomoRoot.horizontalLayout
                ? Math.min(pomoRoot.height * 0.92, pomoRoot.width * 0.4)
                : Math.min(parent.width * 0.68, Math.max(units.gu(10), pomoRoot.height * 0.44))
            height: width

            Canvas {
                id: ringCanvas
                anchors.fill: parent
                onWidthChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    var cx = width / 2;
                    var cy = height / 2;
                    var r = Math.min(cx, cy) - 6;
                    if (r <= 2) return;
                    ctx.beginPath();
                    ctx.arc(cx, cy, r, 0, Math.PI * 2);
                    ctx.strokeStyle = Helpers.rgbaCss(clockState.effectiveFg, 0.14);
                    ctx.lineWidth = 6;
                    ctx.stroke();

                    var frac = pomoRoot.totalSeconds > 0 ? (pomoRoot.remainingSeconds / pomoRoot.totalSeconds) : 0;
                    if (frac > 0) {
                        ctx.beginPath();
                        ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + Math.PI * 2 * frac);
                        ctx.strokeStyle = clockState.effectiveAccent;
                        ctx.lineWidth = 6;
                        ctx.lineCap = "round";
                        ctx.stroke();
                    }
                }
            }

            Column {
                anchors.centerIn: parent
                spacing: 2

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Helpers.formatDuration(pomoRoot.remainingSeconds)
                    color: clockState.effectiveFg
                    font.family: "Ubuntu Sans Mono"
                    font.pixelSize: Math.max(units.dp(16), ringBox.width * 0.22)
                    font.bold: true
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "Sessions: " + clockState.pomodoroCompleted
                    color: clockState.effectiveFg
                    opacity: 0.62
                    font.pixelSize: units.dp(10.5)
                }
            }
        }

        // Phase selector pills
        Row {
            id: phaseRow
            x: pomoRoot.horizontalLayout ? (ringBox.x + ringBox.width + (parent.width - ringBox.x - ringBox.width - width) / 2) : (parent.width - width) / 2
            y: pomoRoot.horizontalLayout ? Math.max(0, (parent.height - (height + btnRow.height + units.gu(1.2))) / 2) : 0
            spacing: units.gu(0.5)

            Repeater {
                model: [
                    { id: "focus", label: "Focus" },
                    { id: "short", label: "Break" },
                    { id: "long", label: "Long" }
                ]
                Rectangle {
                    property bool active: pomoRoot.phase === modelData.id
                    height: units.gu(3.1)
                    width: Math.min((pomoRoot.horizontalLayout ? (pomoRoot.width - ringBox.width - units.gu(2.5)) : pomoRoot.width) / 3.2, lbl.implicitWidth + units.gu(1.8))
                    radius: height / 2
                    color: active ? clockState.effectiveAccent : Helpers.rgba(clockState.effectiveFg, 0.08)

                    Text {
                        id: lbl
                        anchors.centerIn: parent
                        text: modelData.label
                        color: active ? (clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17") : clockState.effectiveFg
                        font.pixelSize: units.dp(11.5)
                        font.bold: active
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: pomoRoot.switchPhase(modelData.id)
                    }
                }
            }
        }

        // Play/Pause & Reset buttons
        Row {
            id: btnRow
            x: pomoRoot.horizontalLayout ? (ringBox.x + ringBox.width + (parent.width - ringBox.x - ringBox.width - width) / 2) : (parent.width - width) / 2
            y: pomoRoot.horizontalLayout ? (phaseRow.y + phaseRow.height + units.gu(1.2)) : (ringBox.y + ringBox.height + units.gu(0.9))
            spacing: units.gu(0.8)

            readonly property real availW: pomoRoot.horizontalLayout ? (pomoRoot.width - ringBox.width - units.gu(2)) : pomoRoot.width

            Rectangle {
                width: Math.min(units.gu(10), (parent.availW - units.gu(0.8)) * 0.54)
                height: units.gu(3.6)
                radius: height / 2
                color: clockState.effectiveAccent

                Row {
                    anchors.centerIn: parent
                    spacing: units.gu(0.4)
                    Lomiri.Icon {
                        width: units.gu(1.6)
                        height: units.gu(1.6)
                        name: pomoRoot.running ? "media-playback-pause" : "media-playback-start"
                        color: clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17"
                    }
                    Text {
                        text: pomoRoot.running ? "Pause" : "Start"
                        color: clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17"
                        font.pixelSize: units.dp(12.5)
                        font.bold: true
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: !clockState.touchLocked
                    onClicked: {
                        if (pomoRoot.remainingSeconds <= 0) pomoRoot.resetTimer();
                        pomoRoot.running = !pomoRoot.running;
                    }
                }
            }

            Rectangle {
                width: Math.min(units.gu(8.2), (parent.availW - units.gu(0.8)) * 0.46)
                height: units.gu(3.6)
                radius: height / 2
                color: Helpers.rgba(clockState.effectiveFg, 0.1)

                Text {
                    anchors.centerIn: parent
                    text: "Reset"
                    color: clockState.effectiveFg
                    font.pixelSize: units.dp(12.5)
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: !clockState.touchLocked
                    onClicked: {
                        pomoRoot.resetTimer();
                        ringCanvas.requestPaint();
                    }
                }
            }
        }
    }
}
