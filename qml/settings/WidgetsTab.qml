import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Column {
    id: widgetsTabRoot
    property var clockState
    property var weatherService

    width: parent ? parent.width : units.gu(36)
    spacing: units.gu(1.2)

    SettingSectionTitle { text: "Desk Split Layout" }

    ChipSelector {
        items: [
            { id: "split", name: "Split (Clock + Widgets)" },
            { id: "hero", name: "Full Clock Only" }
        ]
        currentId: clockState.layoutMode
        onPicked: clockState.layoutMode = itemId
    }

    SettingToggle {
        visible: clockState.layoutMode === "split" && clockState.enabledWidgets.length > 0
        titleText: "Collapse Widget Rail"
        subtitleText: "Expand clock to full screen while keeping active widgets ready"
        checked: clockState.widgetsCollapsed
        onToggled: clockState.widgetsCollapsed = value
    }

    Column {
        visible: clockState.layoutMode === "split"
        width: parent.width
        spacing: units.gu(0.8)

        Label {
            text: "Clock Width in Landscape Split"
            fontSize: "small"
            color: Helpers.STUDIO.textSecondary
        }

        ChipSelector {
            items: [
                { id: 0.60, name: "60 / 40" },
                { id: 0.68, name: "68 / 32" },
                { id: 0.72, name: "72 / 28" },
                { id: 0.76, name: "76 / 24" }
            ]
            currentId: clockState.splitClockRatio
            onPicked: clockState.splitClockRatio = itemId
        }
    }

    SettingSectionTitle {
        text: "Widgets (" + clockState.enabledWidgets.length + "/" + Helpers.WIDGETS.length + " Active)"
    }

    Label {
        visible: clockState.enabledWidgets.length === 0
        width: parent.width
        wrapMode: Text.WordWrap
        fontSize: "x-small"
        color: Helpers.STUDIO.textSecondary
        text: "All widgets are turned off, so the clock expands to fill the screen."
    }

    Repeater {
        model: Helpers.WIDGETS.length
        Rectangle {
            property var w: Helpers.WIDGETS[index]
            property bool widgetOn: clockState && clockState.enabledWidgets.indexOf(w.id) >= 0

            width: widgetsTabRoot.width
            height: cardCol.implicitHeight + units.gu(1.8)
            radius: units.gu(1.2)
            color: widgetOn
                ? Helpers.rgba(Helpers.STUDIO.accent, 0.08)
                : Helpers.STUDIO.surface
            border.width: 1
            border.color: widgetOn
                ? Helpers.STUDIO.accent
                : Helpers.STUDIO.borderSubtle

            Column {
                id: cardCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: units.gu(1.1)
                spacing: units.gu(1.0)

                Item {
                    width: parent.width
                    height: Math.max(widgetMetaCol.implicitHeight, widgetSwitch.height)

                    Column {
                        id: widgetMetaCol
                        anchors.left: parent.left
                        anchors.right: widgetSwitch.left
                        anchors.rightMargin: units.gu(1)
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Label {
                            width: parent.width
                            text: w.name
                            fontSize: "small"
                            font.bold: true
                            color: Helpers.STUDIO.textPrimary
                            elide: Text.ElideRight
                        }
                        Label {
                            width: parent.width
                            text: w.subtitle
                            fontSize: "x-small"
                            color: Helpers.STUDIO.textSecondary
                            elide: Text.ElideRight
                        }
                    }

                    Switch {
                        id: widgetSwitch
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        checked: widgetOn
                        onClicked: clockState.toggleWidgetEnabled(w.id)
                    }
                }

                // Weather inline configuration
                Column {
                    visible: widgetOn && w.id === "weather"
                    width: parent.width
                    spacing: units.gu(1.0)

                    Rectangle { width: parent.width; height: 1; color: Helpers.STUDIO.borderSubtle }

                    ChipSelector {
                        items: [
                            { id: "C", name: "Celsius (°C)" },
                            { id: "F", name: "Fahrenheit (°F)" }
                        ]
                        currentId: clockState.tempUnit
                        onPicked: clockState.tempUnit = itemId
                    }

                    Row {
                        width: parent.width
                        spacing: units.gu(0.8)

                        TextField {
                            id: citySearchField
                            width: parent.width - searchCityBtn.width - parent.spacing
                            placeholderText: "City (current: " + clockState.weatherCity + ")"
                            onAccepted: if (weatherService) weatherService.searchCity(text)
                        }
                        StudioPillButton {
                            id: searchCityBtn
                            anchors.verticalCenter: parent.verticalCenter
                            height: units.gu(4.0)
                            labelText: "Search"
                            emphasize: true
                            onTriggered: if (weatherService) weatherService.searchCity(citySearchField.text)
                        }
                    }

                    Column {
                        width: parent.width
                        spacing: 4
                        visible: weatherService && weatherService.cityResults.length > 0

                        Repeater {
                            model: weatherService ? weatherService.cityResults.length : 0
                            Rectangle {
                                property var res: weatherService.cityResults[index]
                                width: parent.width
                                height: units.gu(5.4)
                                radius: units.gu(0.9)
                                color: Helpers.STUDIO.surfaceElevated
                                border.width: 1
                                border.color: Helpers.STUDIO.borderSubtle

                                Column {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.margins: units.gu(1.0)
                                    spacing: 1
                                    Label {
                                        width: parent.width
                                        text: res.name + (res.country ? (", " + res.country) : "")
                                        fontSize: "small"
                                        color: Helpers.STUDIO.textPrimary
                                        elide: Text.ElideRight
                                    }
                                    Label {
                                        visible: (res.admin1 || "") !== ""
                                        width: parent.width
                                        text: res.admin1 || ""
                                        fontSize: "x-small"
                                        color: Helpers.STUDIO.textSecondary
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        weatherService.selectCity(res.name, res.latitude, res.longitude);
                                        citySearchField.text = "";
                                    }
                                }
                            }
                        }
                    }
                }

                // World Clocks inline configuration
                Column {
                    visible: widgetOn && w.id === "world"
                    width: parent.width
                    spacing: units.gu(0.9)

                    Rectangle { width: parent.width; height: 1; color: Helpers.STUDIO.borderSubtle }

                    Label {
                        text: "Pick up to 4 cities (" + clockState.worldCities.join(", ").toUpperCase() + ")"
                        fontSize: "x-small"
                        color: Helpers.STUDIO.accent
                    }

                    ChipSelector {
                        items: Helpers.WORLD_CITIES
                        selectedIds: clockState.worldCities
                        onPicked: clockState.toggleWorldCity(itemId)
                    }
                }

                // Focus / Pomodoro inline configuration
                Column {
                    visible: widgetOn && w.id === "pomodoro"
                    width: parent.width
                    spacing: units.gu(1.0)

                    Rectangle { width: parent.width; height: 1; color: Helpers.STUDIO.borderSubtle }

                    SettingSlider {
                        labelText: "Focus Session"
                        valueText: clockState.pomodoroFocusMin + " min"
                        fromValue: 10
                        toValue: 60
                        stepValue: 5
                        currentValue: clockState.pomodoroFocusMin
                        onSliderMoved: clockState.pomodoroFocusMin = Math.round(val)
                    }
                    SettingSlider {
                        labelText: "Short Break"
                        valueText: clockState.pomodoroBreakMin + " min"
                        fromValue: 3
                        toValue: 15
                        stepValue: 1
                        currentValue: clockState.pomodoroBreakMin
                        onSliderMoved: clockState.pomodoroBreakMin = Math.round(val)
                    }
                    SettingSlider {
                        labelText: "Long Break"
                        valueText: clockState.pomodoroLongMin + " min"
                        fromValue: 5
                        toValue: 30
                        stepValue: 5
                        currentValue: clockState.pomodoroLongMin
                        onSliderMoved: clockState.pomodoroLongMin = Math.round(val)
                    }
                }

                // Desk Note inline configuration
                Column {
                    visible: widgetOn && w.id === "note"
                    width: parent.width
                    spacing: units.gu(0.9)

                    Rectangle { width: parent.width; height: 1; color: Helpers.STUDIO.borderSubtle }

                    TextField {
                        id: deskNoteField
                        width: parent.width
                        text: clockState.deskNoteText
                        placeholderText: "Daily desk motto or reminder..."
                        onTextChanged: {
                            if (clockState.deskNoteText !== text) clockState.deskNoteText = text;
                        }
                        Connections {
                            target: clockState
                            function onDeskNoteTextChanged() {
                                if (!deskNoteField.activeFocus && deskNoteField.text !== clockState.deskNoteText) {
                                    deskNoteField.text = clockState.deskNoteText;
                                }
                            }
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: units.gu(0.8)
                        TextField {
                            id: newTaskField
                            width: parent.width - addTaskBtn.width - parent.spacing
                            placeholderText: "Add quick desk task..."
                            onAccepted: addTaskBtn.triggered()
                        }
                        StudioPillButton {
                            id: addTaskBtn
                            anchors.verticalCenter: parent.verticalCenter
                            height: units.gu(4.0)
                            labelText: "Add"
                            emphasize: true
                            onTriggered: {
                                var t = newTaskField.text.trim();
                                if (!t) return;
                                var arr = [];
                                try { arr = JSON.parse(clockState.deskChecklistJson); } catch (e) {}
                                arr.unshift({ text: t, done: false });
                                if (arr.length > 6) arr.pop();
                                clockState.deskChecklistJson = JSON.stringify(arr);
                                newTaskField.text = "";
                            }
                        }
                    }
                }
            }
        }
    }
}
