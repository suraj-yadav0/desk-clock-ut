import QtQuick 2.15
import QtQuick.Controls 2.15 as Controls
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: slotRoot
    property var clockState
    property var weatherService
    property var powerAndSensors

    radius: units.gu(2.4)
    color: Helpers.rgba(clockState.effectiveSurface, clockState.effectiveLightTheme ? 0.85 : 0.74)
    border.width: 1
    border.color: Helpers.rgba(clockState.effectiveFg, 0.14)

    property bool _syncing: false

    function widgetTitle(id) {
        for (var i = 0; i < Helpers.WIDGETS.length; i++) {
            if (Helpers.WIDGETS[i].id === id) return Helpers.WIDGETS[i].name;
        }
        return "Widget";
    }

    function widgetSource(id) {
        if (id === "weather") return "WeatherWidget.qml";
        if (id === "pomodoro") return "PomodoroWidget.qml";
        if (id === "timer") return "StopwatchTimerWidget.qml";
        if (id === "world") return "WorldClockWidget.qml";
        if (id === "note") return "DeskNoteWidget.qml";
        if (id === "progress") return "YearProgressWidget.qml";
        return "SystemPowerWidget.qml";
    }

    function syncIndex() {
        if (!clockState || widgetSwipe.count === 0) return;
        var target = Math.max(0, Math.min(widgetSwipe.count - 1, clockState.activeWidgetIndex));
        if (widgetSwipe.currentIndex !== target) {
            _syncing = true;
            widgetSwipe.currentIndex = target;
            _syncing = false;
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: units.gu(1.8)
        spacing: units.gu(1.2)

        // Top widget navigation bar
        Row {
            id: widgetHeader
            width: parent.width
            height: units.gu(3.2)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - units.gu(9)
                text: {
                    var list = clockState.enabledWidgets;
                    var idx = Math.max(0, Math.min(list.length - 1, widgetSwipe.currentIndex));
                    return slotRoot.widgetTitle(list[idx]).toUpperCase();
                }
                color: clockState.effectiveAccent
                font.family: clockState.fontFamily
                font.pixelSize: units.dp(13)
                font.bold: true
                font.letterSpacing: 1.3
                elide: Text.ElideRight
            }

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: units.gu(0.8)
                visible: clockState.enabledWidgets.length > 1

                MouseArea {
                    width: units.gu(3.8)
                    height: units.gu(3.2)
                    enabled: !clockState.touchLocked
                    onClicked: {
                        var n = widgetSwipe.count;
                        if (n > 1) clockState.activeWidgetIndex = (widgetSwipe.currentIndex - 1 + n) % n;
                    }
                    Lomiri.Icon {
                        anchors.centerIn: parent
                        width: units.gu(2)
                        height: units.gu(2)
                        name: "go-previous"
                        color: clockState.effectiveFg
                        opacity: 0.78
                    }
                }

                MouseArea {
                    width: units.gu(3.8)
                    height: units.gu(3.2)
                    enabled: !clockState.touchLocked
                    onClicked: {
                        var n = widgetSwipe.count;
                        if (n > 1) clockState.activeWidgetIndex = (widgetSwipe.currentIndex + 1) % n;
                    }
                    Lomiri.Icon {
                        anchors.centerIn: parent
                        width: units.gu(2)
                        height: units.gu(2)
                        name: "go-next"
                        color: clockState.effectiveFg
                        opacity: 0.78
                    }
                }
            }
        }

        // Swipeable widget stack
        Controls.SwipeView {
            id: widgetSwipe
            width: parent.width
            height: parent.height - widgetHeader.height - dotsRow.height - units.gu(2.4)
            clip: true
            interactive: !clockState.touchLocked

            onCurrentIndexChanged: {
                if (_syncing || !clockState) return;
                clockState.activeWidgetIndex = currentIndex;
            }

            Repeater {
                model: clockState.enabledWidgets
                Loader {
                    Component.onCompleted: {
                        setSource(slotRoot.widgetSource(modelData), {
                            clockState: slotRoot.clockState,
                            weatherService: slotRoot.weatherService,
                            powerAndSensors: slotRoot.powerAndSensors
                        });
                    }
                }
            }
        }

        // Pager dots
        Row {
            id: dotsRow
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: units.gu(0.8)
            height: units.gu(1)
            visible: widgetSwipe.count > 1

            Repeater {
                model: widgetSwipe.count
                Rectangle {
                    width: index === widgetSwipe.currentIndex ? units.gu(2.2) : units.gu(0.8)
                    height: units.gu(0.8)
                    radius: height / 2
                    color: index === widgetSwipe.currentIndex ? clockState.effectiveAccent : clockState.effectiveFg
                    opacity: index === widgetSwipe.currentIndex ? 1.0 : 0.25
                    Behavior on width { NumberAnimation { duration: 150 } }
                }
            }
        }
    }

    Connections {
        target: clockState || null
        function onActiveWidgetIndexChanged() { slotRoot.syncIndex(); }
        function onEnabledWidgetsJsonChanged() { slotRoot.syncIndex(); }
    }

    Component.onCompleted: syncIndex()
}
