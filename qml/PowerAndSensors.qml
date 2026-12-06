import QtQuick 2.15
import QtSystemInfo 5.0
import QtSensors 5.2
import QtMultimedia 5.11

Item {
    id: powerRoot
    required property var clockState

    readonly property bool batteryAvailable: batteryInfo.valid && batteryInfo.level >= 0
    readonly property int batteryLevel: batteryAvailable ? batteryInfo.level : -1
    readonly property bool isCharging: batteryAvailable && (
        batteryInfo.chargingState === BatteryInfo.Charging ||
        batteryInfo.chargingState === BatteryInfo.Full
    )
    readonly property string batteryStatusLabel: {
        if (!batteryAvailable) return "Unavailable (confined/desktop)";
        if (batteryInfo.chargingState === BatteryInfo.Charging) return "Charging (" + batteryLevel + "%)";
        if (batteryInfo.chargingState === BatteryInfo.Full) return "Full (" + batteryLevel + "%)";
        return "On Battery (" + batteryLevel + "%)";
    }

    // Active screen wake-lock via QtSystemInfo + keep-display-on AppArmor policy
    ScreenSaver {
        id: screenSaver
        screenSaverEnabled: !clockState.shouldKeepAwake
    }

    BatteryInfo {
        id: batteryInfo
        batteryIndex: 0
    }

    LightSensor {
        id: lightSensor
        active: clockState.ambientAutoDim && Qt.application.active
        dataRate: 1
        onReadingChanged: {
            if (!reading) return;
            var lux = reading.lux;
            clockState.ambientLux = lux;
            // Map room lux (0..250+) to bright/dim factor (0.25..1.0)
            var normalized = Math.min(1.0, Math.max(0.25, 0.25 + (Math.log(Math.max(1, lux)) / Math.log(250)) * 0.75));
            clockState.ambientDimFactor = normalized;
        }
    }

    Audio {
        id: chimeAudio
        volume: clockState.chimeVolume
    }

    function resolveChimeUrl(soundId) {
        if (soundId === "bell") return Qt.resolvedUrl("../assets/sounds/chime_bell.wav");
        if (soundId === "timer") return Qt.resolvedUrl("../assets/sounds/timer_done.wav");
        return Qt.resolvedUrl("../assets/sounds/chime_marimba.wav");
    }

    function playSound(soundId) {
        chimeAudio.source = resolveChimeUrl(soundId);
        chimeAudio.play();
    }

    function playTimerDone() {
        if (!clockState.timerChimeEnabled) return;
        playSound("timer");
    }

    function triggerPeek() {
        if (!clockState.peekActive && clockState.effectiveScrimOpacity <= 0.05) return;
        clockState.peekActive = true;
        peekTimer.interval = Math.max(3, clockState.tapToPeekSeconds) * 1000;
        peekTimer.restart();
    }

    function resetWakeLease() {
        clockState.wakeLeaseExpired = false;
        if (clockState.autoReleaseMinutes > 0) {
            clockState.wakeRemainingSeconds = clockState.autoReleaseMinutes * 60;
        } else {
            clockState.wakeRemainingSeconds = 0;
        }
    }

    Timer {
        id: peekTimer
        repeat: false
        onTriggered: clockState.peekActive = false
    }

    Timer {
        id: autoReleaseTicker
        interval: 1000
        repeat: true
        running: clockState.keepScreenOn && clockState.autoReleaseMinutes > 0 && !clockState.wakeLeaseExpired && Qt.application.active
        onTriggered: {
            if (clockState.wakeRemainingSeconds > 1) {
                clockState.wakeRemainingSeconds -= 1;
            } else {
                clockState.wakeRemainingSeconds = 0;
                clockState.wakeLeaseExpired = true;
            }
        }
    }

    Connections {
        target: clockState
        function onHourTicked(hour) {
            if (clockState.hourlyChimeEnabled && !clockState.isQuietHoursActive) {
                powerRoot.playSound(clockState.chimeSound);
            }
        }
        function onKeepScreenOnChanged() {
            powerRoot.resetWakeLease();
        }
        function onAutoReleaseMinutesChanged() {
            powerRoot.resetWakeLease();
        }
    }

    Component.onCompleted: resetWakeLease()
}
