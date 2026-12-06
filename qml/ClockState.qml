import QtQuick 2.15
import Qt.labs.settings 1.0
import "ClockHelpers.js" as Helpers

Item {
    id: stateRoot

    // Persistent preferences
    property alias faceId: settings.faceId
    property alias themeId: settings.themeId
    property alias customBgColor: settings.customBgColor
    property alias customFgColor: settings.customFgColor
    property alias customMinColor: settings.customMinColor
    property alias customAccentColor: settings.customAccentColor

    property alias use24h: settings.use24h
    property alias leadingZero: settings.leadingZero
    property alias showSeconds: settings.showSeconds
    property alias blinkColon: settings.blinkColon
    property alias dateStyle: settings.dateStyle
    property alias showWeekNumber: settings.showWeekNumber

    property alias fontFamily: settings.fontFamily
    property alias clockScale: settings.clockScale
    property alias editorialStacked: settings.editorialStacked
    property alias dualToneDigits: settings.dualToneDigits

    property alias flipStyle: settings.flipStyle
    property alias segmentSlant: settings.segmentSlant
    property alias analogDialStyle: settings.analogDialStyle
    property alias analogSecondsMode: settings.analogSecondsMode
    property alias neonGlowLevel: settings.neonGlowLevel
    property alias matrixSquareDots: settings.matrixSquareDots
    property alias wordShowExactDots: settings.wordShowExactDots

    property alias bgMode: settings.bgMode
    property alias bgBlur: settings.bgBlur
    property alias bgDim: settings.bgDim
    property alias bgAnimate: settings.bgAnimate
    property alias customPhotoUrl: settings.customPhotoUrl

    property alias orientationMode: settings.orientationMode
    property alias layoutMode: settings.layoutMode
    property alias notchSafePadding: settings.notchSafePadding
    property alias pixelShiftEnabled: settings.pixelShiftEnabled
    property alias showStatusStrip: settings.showStatusStrip

    property alias activeWidgetIndex: settings.activeWidgetIndex
    property alias enabledWidgetsJson: settings.enabledWidgetsJson
    property alias tempUnit: settings.tempUnit
    property alias weatherCity: settings.weatherCity
    property alias weatherLat: settings.weatherLat
    property alias weatherLon: settings.weatherLon
    property alias weatherCacheJson: settings.weatherCacheJson
    property alias worldCitiesJson: settings.worldCitiesJson
    property alias deskNoteText: settings.deskNoteText
    property alias deskChecklistJson: settings.deskChecklistJson
    property alias pomodoroFocusMin: settings.pomodoroFocusMin
    property alias pomodoroBreakMin: settings.pomodoroBreakMin
    property alias pomodoroLongMin: settings.pomodoroLongMin
    property alias pomodoroCompleted: settings.pomodoroCompleted

    property alias keepScreenOn: settings.keepScreenOn
    property alias autoReleaseMinutes: settings.autoReleaseMinutes
    property alias dimmerLevel: settings.dimmerLevel
    property alias nightScheduleEnabled: settings.nightScheduleEnabled
    property alias nightStartMinutes: settings.nightStartMinutes
    property alias nightEndMinutes: settings.nightEndMinutes
    property alias tapToPeekSeconds: settings.tapToPeekSeconds
    property alias ambientAutoDim: settings.ambientAutoDim

    property alias hourlyChimeEnabled: settings.hourlyChimeEnabled
    property alias chimeSound: settings.chimeSound
    property alias chimeVolume: settings.chimeVolume
    property alias quietHoursEnabled: settings.quietHoursEnabled
    property alias quietStartMinutes: settings.quietStartMinutes
    property alias quietEndMinutes: settings.quietEndMinutes
    property alias timerChimeEnabled: settings.timerChimeEnabled

    // Ephemeral runtime state
    property date now: new Date()
    property bool touchLocked: false
    property bool manualNightMode: false
    property bool peekActive: false
    property bool wakeLeaseExpired: false
    property int wakeRemainingSeconds: 0
    property real ambientDimFactor: 1.0
    property real ambientLux: -1
    property int activeTimerCount: 0
    readonly property bool hasActiveTimers: activeTimerCount > 0
    property int pixelShiftX: 0
    property int pixelShiftY: 0

    signal hourTicked(int hour)

    Settings {
        id: settings
        category: "DeskClockPreferences"

        property string faceId: "editorial"
        property string themeId: "amber_desk"
        property string customBgColor: "#000000"
        property string customFgColor: "#FFFFFF"
        property string customMinColor: "#94A3B8"
        property string customAccentColor: "#38BDF8"

        property bool use24h: true
        property bool leadingZero: true
        property bool showSeconds: true
        property bool blinkColon: true
        property string dateStyle: "medium"
        property bool showWeekNumber: true

        property string fontFamily: "Ubuntu Sans"
        property real clockScale: 1.0
        property bool editorialStacked: false
        property bool dualToneDigits: true

        property string flipStyle: "charcoal"
        property bool segmentSlant: true
        property string analogDialStyle: "railway"
        property string analogSecondsMode: "tick"
        property real neonGlowLevel: 0.75
        property bool matrixSquareDots: false
        property bool wordShowExactDots: true

        property string bgMode: "rings"
        property real bgBlur: 0.35
        property real bgDim: 0.45
        property bool bgAnimate: true
        property string customPhotoUrl: ""

        property string orientationMode: "auto"
        property string layoutMode: "split"
        property bool notchSafePadding: true
        property bool pixelShiftEnabled: true
        property bool showStatusStrip: true

        property int activeWidgetIndex: 0
        property string enabledWidgetsJson: '["weather","pomodoro","timer","world","note","progress","system"]'
        property string tempUnit: "C"
        property string weatherCity: "Bengaluru"
        property real weatherLat: 12.9716
        property real weatherLon: 77.5946
        property string weatherCacheJson: ""
        property string worldCitiesJson: '["london","nyc","tokyo","dubai"]'
        property string deskNoteText: "Deep work session. Keep notifications muted."
        property string deskChecklistJson: '[{"text":"Review priority tasks","done":false},{"text":"Hydrate and stretch","done":false}]'
        property int pomodoroFocusMin: 25
        property int pomodoroBreakMin: 5
        property int pomodoroLongMin: 15
        property int pomodoroCompleted: 0

        property bool keepScreenOn: true
        property int autoReleaseMinutes: 0
        property real dimmerLevel: 0.0
        property bool nightScheduleEnabled: false
        property int nightStartMinutes: 1320
        property int nightEndMinutes: 420
        property int tapToPeekSeconds: 10
        property bool ambientAutoDim: false

        property bool hourlyChimeEnabled: false
        property string chimeSound: "marimba"
        property real chimeVolume: 0.65
        property bool quietHoursEnabled: true
        property int quietStartMinutes: 1380
        property int quietEndMinutes: 450
        property bool timerChimeEnabled: true
    }

    readonly property bool isScheduledNight: nightScheduleEnabled && Helpers.isWithinTimeWindow(now, nightStartMinutes, nightEndMinutes)
    readonly property bool isNightActive: manualNightMode || isScheduledNight
    readonly property bool isQuietHoursActive: quietHoursEnabled && Helpers.isWithinTimeWindow(now, quietStartMinutes, quietEndMinutes)

    readonly property var activeTheme: themeId === "custom" ? ({
        id: "custom",
        name: "Custom",
        bg: Helpers.isValidHexColor(customBgColor) ? customBgColor : "#000000",
        surface: "#151922",
        fg: Helpers.isValidHexColor(customFgColor) ? customFgColor : "#FFFFFF",
        min: Helpers.isValidHexColor(customMinColor) ? customMinColor : "#CBD5E1",
        accent: Helpers.isValidHexColor(customAccentColor) ? customAccentColor : "#38BDF8",
        light: false
    }) : Helpers.findTheme(themeId)

    readonly property string effectiveBg: isNightActive ? "#000000" : activeTheme.bg
    readonly property string effectiveSurface: isNightActive ? "#120606" : activeTheme.surface
    readonly property string effectiveFg: isNightActive ? "#FF453A" : activeTheme.fg
    readonly property string effectiveMin: isNightActive ? "#B91C1C" : (dualToneDigits ? activeTheme.min : activeTheme.fg)
    readonly property string effectiveAccent: isNightActive ? "#FF6961" : activeTheme.accent
    readonly property bool effectiveLightTheme: isNightActive ? false : !!activeTheme.light

    readonly property real effectiveScrimOpacity: {
        if (peekActive) return 0.0;
        var baseDim = dimmerLevel;
        if (isNightActive && baseDim < 0.45) baseDim = 0.45;
        var sensorDim = ambientAutoDim ? (1.0 - ambientDimFactor) : 0.0;
        return Math.min(0.88, Math.max(baseDim, sensorDim));
    }

    readonly property bool shouldKeepAwake: keepScreenOn && !wakeLeaseExpired && Qt.application.active

    readonly property var clockParts: Helpers.formatClockParts(now, use24h, leadingZero, dateStyle, showWeekNumber)

    readonly property var enabledWidgets: {
        try {
            var parsed = JSON.parse(enabledWidgetsJson);
            if (Array.isArray(parsed) && parsed.length > 0) return parsed;
        } catch (e) {}
        return ["weather", "pomodoro", "timer", "world", "note", "progress", "system"];
    }

    readonly property var worldCities: {
        try {
            var parsed = JSON.parse(worldCitiesJson);
            if (Array.isArray(parsed)) return parsed;
        } catch (e) {}
        return ["london", "nyc", "tokyo", "dubai"];
    }

    readonly property bool needsSecondTick: {
        if (showSeconds) return true;
        if (blinkColon) return true;
        if (faceId === "analog" && analogSecondsMode !== "hidden") return true;
        if (faceId === "binary") return true;
        if (hasActiveTimers) return true;
        return false;
    }

    property int _lastHour: -1
    property int _lastMinute: -1

    function refreshNow() {
        var current = new Date();
        now = current;
        var h = current.getHours();
        var m = current.getMinutes();
        if (_lastMinute !== m) {
            _lastMinute = m;
            if (pixelShiftEnabled) {
                var driftPattern = [[0,0],[2,0],[2,2],[0,2],[-2,2],[-2,0],[-2,-2],[0,-2],[2,-2]];
                var idx = (h * 60 + m) % driftPattern.length;
                pixelShiftX = driftPattern[idx][0];
                pixelShiftY = driftPattern[idx][1];
            } else {
                pixelShiftX = 0;
                pixelShiftY = 0;
            }
        }
        if (_lastHour !== -1 && _lastHour !== h && m === 0) {
            hourTicked(h);
        }
        _lastHour = h;
    }

    function toggleWidgetEnabled(widgetId) {
        var list = enabledWidgets.slice();
        var idx = list.indexOf(widgetId);
        if (idx >= 0) {
            if (list.length === 1) return;
            list.splice(idx, 1);
        } else {
            list.push(widgetId);
        }
        enabledWidgetsJson = JSON.stringify(list);
        if (activeWidgetIndex >= list.length) {
            activeWidgetIndex = 0;
        }
    }

    function toggleWorldCity(cityId) {
        var list = worldCities.slice();
        var idx = list.indexOf(cityId);
        if (idx >= 0) {
            if (list.length === 1) return;
            list.splice(idx, 1);
        } else {
            if (list.length >= 4) list.shift();
            list.push(cityId);
        }
        worldCitiesJson = JSON.stringify(list);
    }

    function cycleOrientationMode() {
        var order = ["auto", "landscape", "landscapeFlipped", "portrait", "portraitFlipped"];
        var idx = order.indexOf(orientationMode);
        orientationMode = order[(idx + 1) % order.length];
    }

    function computeRotationAngle(winWidth, winHeight) {
        var physLandscape = winWidth >= winHeight;
        if (orientationMode === "landscape") return physLandscape ? 0 : 90;
        if (orientationMode === "landscapeFlipped") return physLandscape ? 180 : -90;
        if (orientationMode === "portrait") return physLandscape ? -90 : 0;
        if (orientationMode === "portraitFlipped") return physLandscape ? 90 : 180;
        return 0;
    }

    Timer {
        id: clockTimer
        interval: stateRoot.needsSecondTick ? (faceId === "analog" && analogSecondsMode === "smooth" ? 50 : 250) : Math.max(500, (60 - stateRoot.now.getSeconds()) * 1000 - stateRoot.now.getMilliseconds() + 30)
        running: Qt.application.active
        repeat: true
        onTriggered: stateRoot.refreshNow()
    }

    Connections {
        target: Qt.application
        function onActiveChanged() {
            if (Qt.application.active) {
                stateRoot.refreshNow();
            }
        }
    }

    Component.onCompleted: {
        refreshNow();
    }
}
