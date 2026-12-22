import QtQuick 2.15
import QtQuick.Controls 2.15 as Controls
import Lomiri.Components 1.3 as Lomiri
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: slotRoot
    property var clockState
    property var weatherService
    property var powerAndSensors

    signal collapseRequested()

    readonly property bool isNarrowRail: width < units.gu(34)
    readonly property bool isShortRail: height < units.gu(26)

    SurfaceFrame {
        anchors.fill: parent
        clockState: slotRoot.clockState
        cornerRadius: (isNarrowRail || isShortRail) ? units.gu(1.8) : units.gu(2.4)
    }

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

    function snapCurrentView() {
        if (widgetSwipe.contentItem && typeof widgetSwipe.contentItem.positionViewAtIndex === "function" && widgetSwipe.currentIndex >= 0) {
            widgetSwipe.contentItem.positionViewAtIndex(widgetSwipe.currentIndex, ListView.SnapPosition);
        }
    }

    function syncIndex() {
        if (!clockState || widgetSwipe.count === 0) return;
        var target = Math.max(0, Math.min(widgetSwipe.count - 1, clockState.activeWidgetIndex));
        if (widgetSwipe.currentIndex !== target) {
            var bigJump = Math.abs(widgetSwipe.currentIndex - target) > 1;
            _syncing = true;
            widgetSwipe.currentIndex = target;
            if (bigJump) snapCurrentView();
            _syncing = false;
        }
    }

    Column {
        id: colLayout
        anchors.fill: parent
        anchors.margins: (slotRoot.isNarrowRail || slotRoot.isShortRail) ? units.gu(1.2) : units.gu(1.8)
        spacing: (slotRoot.isNarrowRail || slotRoot.isShortRail) ? units.gu(0.8) : units.gu(1.2)

        // Top widget navigation bar
        Row {
            id: widgetHeader
            width: parent.width
            height: (slotRoot.isNarrowRail || slotRoot.isShortRail) ? units.gu(2.8) : units.gu(3.2)
            spacing: units.gu(0.4)

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - navControls.width - parent.spacing)
                text: {
                    var list = clockState ? clockState.enabledWidgets : [];
                    if (list.length === 0) return "";
                    var idx = Math.max(0, Math.min(list.length - 1, widgetSwipe.currentIndex));
                    return slotRoot.widgetTitle(list[idx]).toUpperCase();
                }
                color: clockState.effectiveAccent
                font.family: clockState.fontFamily
                font.pixelSize: slotRoot.isNarrowRail ? units.dp(11.5) : units.dp(13)
                font.bold: true
                font.letterSpacing: 1.1
                elide: Text.ElideRight
            }

            Row {
                id: navControls
                anchors.verticalCenter: parent.verticalCenter
                spacing: units.gu(0.4)

                MouseArea {
                    width: units.gu(3.0)
                    height: widgetHeader.height
                    visible: clockState && clockState.enabledWidgets.length > 1
                    enabled: !clockState.touchLocked
                    onClicked: {
                        var n = widgetSwipe.count;
                        if (n > 1) clockState.activeWidgetIndex = (widgetSwipe.currentIndex - 1 + n) % n;
                    }
                    Lomiri.Icon {
                        anchors.centerIn: parent
                        width: units.gu(1.8)
                        height: units.gu(1.8)
                        name: "go-previous"
                        color: clockState.effectiveFg
                        opacity: 0.78
                    }
                }

                MouseArea {
                    width: units.gu(3.0)
                    height: widgetHeader.height
                    visible: clockState && clockState.enabledWidgets.length > 1
                    enabled: !clockState.touchLocked
                    onClicked: {
                        var n = widgetSwipe.count;
                        if (n > 1) clockState.activeWidgetIndex = (widgetSwipe.currentIndex + 1) % n;
                    }
                    Lomiri.Icon {
                        anchors.centerIn: parent
                        width: units.gu(1.8)
                        height: units.gu(1.8)
                        name: "go-next"
                        color: clockState.effectiveFg
                        opacity: 0.78
                    }
                }

                MouseArea {
                    width: units.gu(3.0)
                    height: widgetHeader.height
                    enabled: clockState ? !clockState.touchLocked : true
                    onClicked: slotRoot.collapseRequested()
                    Lomiri.Icon {
                        anchors.centerIn: parent
                        width: units.gu(1.7)
                        height: units.gu(1.7)
                        name: "view-fullscreen"
                        color: clockState.effectiveFg
                        opacity: 0.72
                    }
                }
            }
        }

        // Swipeable widget stack
        Controls.SwipeView {
            id: widgetSwipe
            width: parent.width
            readonly property bool showDots: clockState && clockState.enabledWidgets.length > 1
            height: Math.max(0, parent.height - widgetHeader.height - colLayout.spacing - (showDots ? (dotsRow.height + colLayout.spacing) : 0))
            clip: true
            interactive: !clockState.touchLocked

            onWidthChanged: if (!contentItem || !contentItem.moving) slotRoot.snapCurrentView()
            onHeightChanged: if (!contentItem || !contentItem.moving) slotRoot.snapCurrentView()

            Connections {
                target: widgetSwipe.contentItem || null
                function onMovingChanged() {
                    if (widgetSwipe.contentItem && !widgetSwipe.contentItem.moving) {
                        slotRoot.snapCurrentView();
                    }
                }
            }

            onCurrentIndexChanged: {
                if (_syncing || !clockState) return;
                clockState.activeWidgetIndex = currentIndex;
            }

            Repeater {
                model: clockState.enabledWidgets
                Loader {
                    clip: true
                    onItemChanged: {
                        if (!item) return;
                        if (item.hasOwnProperty("isNarrowRail")) {
                            item.isNarrowRail = Qt.binding(function() { return slotRoot.isNarrowRail; });
                        }
                        if (item.hasOwnProperty("isShortRail")) {
                            item.isShortRail = Qt.binding(function() { return slotRoot.isShortRail; });
                        }
                    }
                    Component.onCompleted: {
                        setSource(slotRoot.widgetSource(modelData), {
                            clockState: slotRoot.clockState,
                            weatherService: slotRoot.weatherService,
                            powerAndSensors: slotRoot.powerAndSensors,
                            isNarrowRail: slotRoot.isNarrowRail,
                            isShortRail: slotRoot.isShortRail
                        });
                    }
                }
            }
        }

        // Pager dots
        Row {
            id: dotsRow
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: units.gu(0.6)
            height: units.gu(0.8)
            visible: widgetSwipe.showDots

            Repeater {
                model: clockState ? clockState.enabledWidgets.length : 0
                Rectangle {
                    width: index === widgetSwipe.currentIndex ? units.gu(2.0) : units.gu(0.7)
                    height: units.gu(0.7)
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
