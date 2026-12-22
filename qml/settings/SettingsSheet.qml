import QtQuick 2.15
import Lomiri.Components 1.3
import "../components"
import "../ClockHelpers.js" as Helpers

Page {
    id: settingsPage
    property var clockState
    property var powerAndSensors
    property var weatherService
    property int activeTab: 0

    signal openPhotoPickerRequested()

    readonly property var tabs: [
        "Faces", "Themes", "Format", "Widgets", "Backdrop", "Always-On", "Audio", "Layout"
    ]

    header: PageHeader {
        id: settingsHeader
        title: "Desk Clock Studio"
        leadingActionBar.actions: [
            Action {
                iconName: "back"
                text: "Back"
                onTriggered: pageStack.pop()
            }
        ]
    }

    // Reusable UI builders inside settings
    component SectionTitle: Item {
        property alias text: secLbl.text
        width: parent ? parent.width : 200
        height: secLbl.implicitHeight + units.gu(1.5)
        Label {
            id: secLbl
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            anchors.bottomMargin: units.gu(0.4)
            fontSize: "medium"
            font.bold: true
            color: theme.palette.normal.foregroundText
        }
    }

    component SettingToggle: ListItem {
        id: toggleRow
        property string titleText: ""
        property string subtitleText: ""
        property bool checked: false
        signal toggled(bool value)
        height: subtitleText !== "" ? units.gu(7.5) : units.gu(6)
        divider.visible: true

        ListItemLayout {
            anchors.centerIn: parent
            title.text: toggleRow.titleText
            subtitle.text: toggleRow.subtitleText
            Switch {
                id: toggleSwitch
                SlotsLayout.position: SlotsLayout.Trailing
                checked: toggleRow.checked
                onClicked: toggleRow.toggled(checked)
            }
        }
        Connections {
            target: toggleRow
            function onCheckedChanged() {
                if (toggleSwitch.checked !== toggleRow.checked) {
                    toggleSwitch.checked = toggleRow.checked;
                }
            }
        }
    }

    component SettingSlider: Column {
        id: sliderRow
        property string labelText: ""
        property string valueText: ""
        property real fromValue: 0
        property real toValue: 1
        property real stepValue: 0.05
        property real currentValue: 0.5
        signal sliderMoved(real val)

        width: parent.width
        spacing: units.gu(0.4)

        Row {
            width: parent.width
            Label {
                width: parent.width * 0.7
                text: sliderRow.labelText
                fontSize: "small"
            }
            Label {
                width: parent.width * 0.3
                horizontalAlignment: Text.AlignRight
                text: sliderRow.valueText
                fontSize: "small"
                color: theme.palette.normal.activity
            }
        }

        Slider {
            id: sliderCtrl
            width: parent.width
            minimumValue: sliderRow.fromValue
            maximumValue: sliderRow.toValue
            value: sliderRow.currentValue
            live: true
            onValueChanged: {
                var snapped = sliderRow.stepValue > 0 ? Math.round(value / sliderRow.stepValue) * sliderRow.stepValue : value;
                snapped = Math.max(sliderRow.fromValue, Math.min(sliderRow.toValue, snapped));
                if (Math.abs(snapped - sliderRow.currentValue) > sliderRow.stepValue * 0.25) {
                    sliderRow.sliderMoved(snapped);
                }
            }
        }
        Connections {
            target: sliderRow
            function onCurrentValueChanged() {
                if (!sliderCtrl.pressed && Math.abs(sliderCtrl.value - sliderRow.currentValue) > 0.001) {
                    sliderCtrl.value = sliderRow.currentValue;
                }
            }
        }
    }

    component ChipSelector: Flow {
        id: chipFlow
        property var items: []
        property var currentId: ""
        property var selectedIds: null
        signal picked(var itemId)

        width: parent.width
        spacing: units.gu(1)

        Repeater {
            model: chipFlow.items.length
            Rectangle {
                property var entry: chipFlow.items[index]
                property bool sel: chipFlow.selectedIds ? (chipFlow.selectedIds.indexOf(entry.id) >= 0) : (entry.id === chipFlow.currentId)
                height: units.gu(4)
                width: chipLbl.implicitWidth + units.gu(3)
                radius: height / 2
                color: sel ? theme.palette.normal.activity : theme.palette.normal.base
                border.width: 1
                border.color: sel ? theme.palette.normal.activity : theme.palette.normal.baseText

                Label {
                    id: chipLbl
                    anchors.centerIn: parent
                    text: entry.name || entry.label
                    color: sel ? "#FFFFFF" : theme.palette.normal.baseText
                    fontSize: "small"
                    font.bold: sel
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: chipFlow.picked(entry.id)
                }
            }
        }
    }

    component HourStepper: Row {
        property string label: ""
        property int minutesValue: 1320
        signal updated(int newMinutes)

        width: parent.width
        height: units.gu(5)
        spacing: units.gu(1)

        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - units.gu(18)
            text: label
            fontSize: "small"
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(4.5)
            text: "-"
            onClicked: updated((minutesValue - 60 + 1440) % 1440)
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(6.5)
            horizontalAlignment: Text.AlignHCenter
            text: Helpers.formatMinutesOfDay(minutesValue)
            font.family: "Ubuntu Mono"
        }

        Button {
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(4.5)
            text: "+"
            onClicked: updated((minutesValue + 60) % 1440)
        }
    }

    // Top scrollable category tab bar
    Flickable {
        id: tabBar
        anchors.top: settingsHeader.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: units.gu(6)
        contentWidth: tabRow.implicitWidth + units.gu(3)
        clip: true
        flickableDirection: Flickable.HorizontalFlick

        Row {
            id: tabRow
            anchors.verticalCenter: parent.verticalCenter
            x: units.gu(1.5)
            spacing: units.gu(1)

            Repeater {
                model: settingsPage.tabs.length
                Rectangle {
                    property bool active: settingsPage.activeTab === index
                    height: units.gu(4)
                    width: tabLbl.implicitWidth + units.gu(2.8)
                    radius: height / 2
                    color: active ? theme.palette.normal.activity : theme.palette.normal.base

                    Label {
                        id: tabLbl
                        anchors.centerIn: parent
                        text: settingsPage.tabs[index]
                        color: active ? "#FFFFFF" : theme.palette.normal.baseText
                        fontSize: "small"
                        font.bold: active
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: settingsPage.activeTab = index
                    }
                }
            }
        }
    }

    Rectangle {
        id: tabDivider
        anchors.top: tabBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: theme.palette.normal.base
    }

    Flickable {
        anchors.top: tabDivider.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        contentWidth: width
        contentHeight: bodyCol.implicitHeight + units.gu(4)
        clip: true

        Column {
            id: bodyCol
            width: parent.width - units.gu(4)
            x: units.gu(2)
            y: units.gu(1.5)
            spacing: units.gu(1.5)

            // TAB 0: CLOCK FACES
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 0

                SectionTitle { text: "Choose Clock Face (9 Styles)" }

                Flow {
                    width: parent.width
                    spacing: units.gu(1)

                    Repeater {
                        model: Helpers.FACES.length
                        Rectangle {
                            property var face: Helpers.FACES[index]
                            property bool sel: clockState.faceId === face.id
                            width: Math.max(units.gu(18), (parent.width - units.gu(2)) / 2)
                            height: units.gu(7.5)
                            radius: units.gu(1.2)
                            color: sel ? Qt.rgba(0.22, 0.74, 0.97, 0.16) : theme.palette.normal.base
                            border.width: sel ? 2 : 1
                            border.color: sel ? theme.palette.normal.activity : theme.palette.normal.base

                            Column {
                                anchors.centerIn: parent
                                width: parent.width - units.gu(2)
                                spacing: 2

                                Label {
                                    text: face.name
                                    font.bold: true
                                    fontSize: "small"
                                    color: sel ? theme.palette.normal.activity : theme.palette.normal.baseText
                                }
                                Label {
                                    text: face.subtitle
                                    fontSize: "x-small"
                                    width: parent.width
                                    elide: Text.ElideRight
                                    opacity: 0.75
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: clockState.faceId = face.id
                            }
                        }
                    }
                }

                SectionTitle { text: "Face-Specific Options" }

                SettingToggle {
                    visible: clockState.faceId === "editorial"
                    titleText: "Stacked Hours Over Minutes"
                    subtitleText: "Large vertical iOS-style layout"
                    checked: clockState.editorialStacked
                    onToggled: clockState.editorialStacked = value
                }

                Column {
                    visible: clockState.faceId === "flip"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Flip Card Material"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "charcoal", name: "Matte Charcoal" },
                            { id: "cream", name: "Warm Cream" },
                            { id: "olive", name: "Olive Terminal" },
                            { id: "crimson", name: "Crimson Night" }
                        ]
                        currentId: clockState.flipStyle
                        onPicked: clockState.flipStyle = itemId
                    }
                }

                SettingToggle {
                    visible: clockState.faceId === "segment"
                    titleText: "Slanted 7-Segment Digits"
                    subtitleText: "Classic italic LED lean"
                    checked: clockState.segmentSlant
                    onToggled: clockState.segmentSlant = value
                }

                SettingSlider {
                    visible: clockState.faceId === "neon"
                    labelText: "Neon Tube Glow Intensity"
                    valueText: Math.round(clockState.neonGlowLevel * 100) + "%"
                    fromValue: 0.1
                    toValue: 1.0
                    stepValue: 0.05
                    currentValue: clockState.neonGlowLevel
                    onSliderMoved: clockState.neonGlowLevel = val
                }

                Column {
                    visible: clockState.faceId === "analog"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Analog Dial Markings"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "railway", name: "Swiss Railway" },
                            { id: "dots", name: "Minimal Dots" },
                            { id: "bauhaus", name: "Bauhaus Numbers" }
                        ]
                        currentId: clockState.analogDialStyle
                        onPicked: clockState.analogDialStyle = itemId
                    }
                    Label { text: "Second Hand Motion"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "smooth", name: "Smooth Sweep" },
                            { id: "tick", name: "1 Hz Quartz Tick" },
                            { id: "hidden", name: "Hidden" }
                        ]
                        currentId: clockState.analogSecondsMode
                        onPicked: clockState.analogSecondsMode = itemId
                    }
                }

                SettingToggle {
                    visible: clockState.faceId === "matrix" || clockState.faceId === "binary"
                    titleText: "Square LED Pixels"
                    subtitleText: "Use square blocks instead of round dots"
                    checked: clockState.matrixSquareDots
                    onToggled: clockState.matrixSquareDots = value
                }

                SettingToggle {
                    visible: clockState.faceId === "word"
                    titleText: "Corner Exact-Minute Dots"
                    subtitleText: "Light 1 to 4 corner dots for exact minutes"
                    checked: clockState.wordShowExactDots
                    onToggled: clockState.wordShowExactDots = value
                }
            }

            // TAB 1: THEMES & COLORS
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 1

                SectionTitle { text: "Color Themes (12 Presets)" }

                Flow {
                    width: parent.width
                    spacing: units.gu(1)

                    Repeater {
                        model: Helpers.THEMES.length
                        Rectangle {
                            property var th: Helpers.THEMES[index]
                            property bool sel: clockState.themeId === th.id
                            width: Math.max(units.gu(17), (parent.width - units.gu(2)) / 2)
                            height: units.gu(6.5)
                            radius: units.gu(1)
                            color: th.bg
                            border.width: sel ? 3 : 1
                            border.color: sel ? theme.palette.normal.activity : "#475569"

                            Row {
                                anchors.fill: parent
                                anchors.margins: units.gu(1)
                                spacing: units.gu(1)

                                Row {
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 4
                                    Rectangle { width: 14; height: 14; radius: 7; color: th.fg }
                                    Rectangle { width: 14; height: 14; radius: 7; color: th.min }
                                    Rectangle { width: 14; height: 14; radius: 7; color: th.accent }
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: th.name
                                    color: th.fg
                                    fontSize: "small"
                                    font.bold: sel
                                    elide: Text.ElideRight
                                    width: parent.width - 56
                                }
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: clockState.themeId = th.id
                            }
                        }
                    }
                }

                SettingToggle {
                    titleText: "Dual-Tone Hour & Minute Colors"
                    subtitleText: "Tint minutes with secondary palette color"
                    checked: clockState.dualToneDigits
                    onToggled: clockState.dualToneDigits = value
                }

                SettingToggle {
                    titleText: "Use Custom Palette"
                    subtitleText: "Define your own background, hour, minute, and accent colors"
                    checked: clockState.themeId === "custom"
                    onToggled: clockState.themeId = value ? "custom" : "amber_desk"
                }

                Column {
                    visible: clockState.themeId === "custom"
                    width: parent.width
                    spacing: units.gu(1.5)

                    ColorSwatches {
                        label: "Background"
                        value: clockState.customBgColor
                        onColorPicked: clockState.customBgColor = hex
                    }
                    ColorSwatches {
                        label: "Hour Digits"
                        value: clockState.customFgColor
                        onColorPicked: clockState.customFgColor = hex
                    }
                    ColorSwatches {
                        label: "Minute Digits"
                        value: clockState.customMinColor
                        onColorPicked: clockState.customMinColor = hex
                    }
                    ColorSwatches {
                        label: "Accent"
                        value: clockState.customAccentColor
                        onColorPicked: clockState.customAccentColor = hex
                    }
                }
            }

            // TAB 2: FORMAT & TYPOGRAPHY
            Column {
                width: parent.width
                spacing: units.gu(1)
                visible: settingsPage.activeTab === 2

                SectionTitle { text: "Time & Date Format" }

                SettingToggle {
                    titleText: "24-Hour Clock"
                    checked: clockState.use24h
                    onToggled: clockState.use24h = value
                }
                SettingToggle {
                    titleText: "Leading Zero on Hours"
                    subtitleText: "Show 08:05 instead of 8:05"
                    checked: clockState.leadingZero
                    onToggled: clockState.leadingZero = value
                }
                SettingToggle {
                    titleText: "Show Seconds"
                    checked: clockState.showSeconds
                    onToggled: clockState.showSeconds = value
                }
                SettingToggle {
                    titleText: "Blinking Separator Colon"
                    checked: clockState.blinkColon
                    onToggled: clockState.blinkColon = value
                }
                SettingToggle {
                    titleText: "Show ISO Week Number"
                    subtitleText: "Appends W51 to date badge"
                    checked: clockState.showWeekNumber
                    onToggled: clockState.showWeekNumber = value
                }

                Label { text: "Date Format Style"; fontSize: "small" }
                ChipSelector {
                    items: [
                        { id: "medium", name: "Tue, Dec 22" },
                        { id: "long", name: "Tuesday, December 22" },
                        { id: "compact", name: "Tue 22 Dec" },
                        { id: "iso", name: "2026-12-22" }
                    ]
                    currentId: clockState.dateStyle
                    onPicked: clockState.dateStyle = itemId
                }

                SectionTitle { text: "Typography & Scale" }

                Label { text: "Font Family"; fontSize: "small" }
                ChipSelector {
                    items: Helpers.FONT_FAMILIES
                    currentId: clockState.fontFamily
                    onPicked: clockState.fontFamily = itemId
                }

                SettingSlider {
                    labelText: "Clock Size Scale"
                    valueText: Math.round(clockState.clockScale * 100) + "%"
                    fromValue: 0.7
                    toValue: 1.3
                    stepValue: 0.05
                    currentValue: clockState.clockScale
                    onSliderMoved: clockState.clockScale = val
                }
            }

            // TAB 3: DESK WIDGETS
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 3

                SectionTitle { text: "Enabled Desk Widgets (Swipe in Split View)" }

                Repeater {
                    model: Helpers.WIDGETS.length
                    SettingToggle {
                        property var w: Helpers.WIDGETS[index]
                        titleText: w.name
                        subtitleText: w.subtitle
                        checked: clockState.enabledWidgets.indexOf(w.id) >= 0
                        onToggled: clockState.toggleWidgetEnabled(w.id)
                    }
                }

                SectionTitle { text: "Weather Location & Units" }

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
                    spacing: units.gu(1)

                    TextField {
                        id: citySearchField
                        width: parent.width - units.gu(11)
                        placeholderText: "Search city (current: " + clockState.weatherCity + ")"
                        onAccepted: if (weatherService) weatherService.searchCity(text)
                    }
                    Button {
                        width: units.gu(10)
                        text: "Search"
                        onClicked: if (weatherService) weatherService.searchCity(citySearchField.text)
                    }
                }

                Column {
                    width: parent.width
                    spacing: 4
                    visible: weatherService && weatherService.cityResults.length > 0

                    Repeater {
                        model: weatherService ? weatherService.cityResults.length : 0
                        ListItem {
                            property var res: weatherService.cityResults[index]
                            height: units.gu(5.5)
                            onClicked: {
                                weatherService.selectCity(res.name, res.latitude, res.longitude);
                                citySearchField.text = "";
                            }
                            ListItemLayout {
                                anchors.centerIn: parent
                                title.text: res.name + (res.country ? (", " + res.country) : "")
                                subtitle.text: res.admin1 || ""
                            }
                        }
                    }
                }

                SectionTitle { text: "World Clocks (Pick Up to 4)" }

                ChipSelector {
                    id: worldChipFlow
                    items: Helpers.WORLD_CITIES
                    selectedIds: clockState.worldCities
                    onPicked: clockState.toggleWorldCity(itemId)
                }

                Label {
                    text: "Selected: " + clockState.worldCities.join(", ").toUpperCase()
                    fontSize: "x-small"
                    color: theme.palette.normal.activity
                }

                SectionTitle { text: "Focus / Pomodoro Durations" }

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

                SectionTitle { text: "Desk Note & Checklist" }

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
                    spacing: units.gu(1)
                    TextField {
                        id: newTaskField
                        width: parent.width - units.gu(11)
                        placeholderText: "Add quick desk task..."
                        onAccepted: addTaskBtn.clicked()
                    }
                    Button {
                        id: addTaskBtn
                        width: units.gu(10)
                        text: "Add"
                        onClicked: {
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

            // TAB 4: BACKDROP & WALLPAPER
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 4

                SectionTitle { text: "Background Style" }

                ChipSelector {
                    items: Helpers.BACKGROUNDS
                    currentId: clockState.bgMode
                    onPicked: clockState.bgMode = itemId
                }

                SettingToggle {
                    titleText: "Animate Background Drift"
                    subtitleText: "Slow breathing motion on mesh, horizon, and stars"
                    checked: clockState.bgAnimate
                    onToggled: clockState.bgAnimate = value
                }

                SectionTitle { text: "Custom Photo Wallpaper" }

                Row {
                    width: parent.width
                    spacing: units.gu(1.5)

                    Button {
                        text: "Import Photo"
                        color: theme.palette.normal.positive
                        onClicked: settingsPage.openPhotoPickerRequested()
                    }

                    Button {
                        visible: clockState.customPhotoUrl !== ""
                        text: "Clear Photo"
                        onClicked: {
                            clockState.customPhotoUrl = "";
                            if (clockState.bgMode === "photo") clockState.bgMode = "rings";
                        }
                    }
                }

                SettingSlider {
                    labelText: "Photo Blur"
                    valueText: Math.round(clockState.bgBlur * 100) + "%"
                    fromValue: 0.0
                    toValue: 1.0
                    stepValue: 0.05
                    currentValue: clockState.bgBlur
                    onSliderMoved: clockState.bgBlur = val
                }

                SettingSlider {
                    labelText: "Photo Dimming"
                    valueText: Math.round(clockState.bgDim * 100) + "%"
                    fromValue: 0.0
                    toValue: 0.9
                    stepValue: 0.05
                    currentValue: clockState.bgDim
                    onSliderMoved: clockState.bgDim = val
                }
            }

            // TAB 5: ALWAYS-ON & NIGHT
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 5

                SectionTitle { text: "Always-On Display & LCD Battery Safety" }

                SettingToggle {
                    titleText: "Keep Screen On (Wake Lock)"
                    subtitleText: "Prevents Ubuntu Touch from sleeping while Desk Clock is open"
                    checked: clockState.keepScreenOn
                    onToggled: clockState.keepScreenOn = value
                }

                Label { text: "Auto-Release Battery Guard"; fontSize: "small" }
                ChipSelector {
                    items: [
                        { id: 0, name: "Never" },
                        { id: 60, name: "1 Hour" },
                        { id: 120, name: "2 Hours" },
                        { id: 240, name: "4 Hours" },
                        { id: 480, name: "8 Hours" }
                    ]
                    currentId: clockState.autoReleaseMinutes
                    onPicked: clockState.autoReleaseMinutes = itemId
                }

                SectionTitle { text: "Night Mode & Dimmer" }

                SettingToggle {
                    titleText: "Manual Night Red Mode"
                    subtitleText: "Pure black background with low-glare red digits"
                    checked: clockState.manualNightMode
                    onToggled: clockState.manualNightMode = value
                }

                SettingSlider {
                    labelText: "Screen Dimmer Scrim"
                    valueText: Math.round(clockState.dimmerLevel * 100) + "%"
                    fromValue: 0.0
                    toValue: 0.85
                    stepValue: 0.05
                    currentValue: clockState.dimmerLevel
                    onSliderMoved: clockState.dimmerLevel = val
                }

                SettingToggle {
                    titleText: "Ambient Light Auto-Dim"
                    subtitleText: "Use Fairphone light sensor to dim in dark rooms"
                    checked: clockState.ambientAutoDim
                    onToggled: clockState.ambientAutoDim = value
                }

                SettingToggle {
                    titleText: "Scheduled Night Mode"
                    subtitleText: "Automatically switch to Night Red on a daily schedule"
                    checked: clockState.nightScheduleEnabled
                    onToggled: clockState.nightScheduleEnabled = value
                }

                HourStepper {
                    visible: clockState.nightScheduleEnabled
                    label: "Night Start"
                    minutesValue: clockState.nightStartMinutes
                    onUpdated: clockState.nightStartMinutes = newMinutes
                }
                HourStepper {
                    visible: clockState.nightScheduleEnabled
                    label: "Night End"
                    minutesValue: clockState.nightEndMinutes
                    onUpdated: clockState.nightEndMinutes = newMinutes
                }

                Label { text: "Tap-to-Peek Wake Duration"; fontSize: "small" }
                ChipSelector {
                    items: [
                        { id: 5, name: "5 sec" },
                        { id: 10, name: "10 sec" },
                        { id: 20, name: "20 sec" },
                        { id: 30, name: "30 sec" }
                    ]
                    currentId: clockState.tapToPeekSeconds
                    onPicked: clockState.tapToPeekSeconds = itemId
                }

                SettingToggle {
                    titleText: "Minute Pixel Drift"
                    subtitleText: "Subtle 2px shift every minute for OLED/external monitors"
                    checked: clockState.pixelShiftEnabled
                    onToggled: clockState.pixelShiftEnabled = value
                }
            }

            // TAB 6: AUDIO & CHIMES
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 6

                SectionTitle { text: "Hourly Chimes & Timer Alerts" }

                SettingToggle {
                    titleText: "Hourly Chime"
                    subtitleText: "Play a subtle chime at the top of each hour"
                    checked: clockState.hourlyChimeEnabled
                    onToggled: clockState.hourlyChimeEnabled = value
                }

                Label { text: "Chime Sound"; fontSize: "small" }
                Row {
                    width: parent.width
                    spacing: units.gu(1)
                    ChipSelector {
                        width: parent.width - units.gu(11)
                        items: [
                            { id: "marimba", name: "Marimba" },
                            { id: "bell", name: "Bell" },
                            { id: "timer", name: "Double Tone" }
                        ]
                        currentId: clockState.chimeSound
                        onPicked: clockState.chimeSound = itemId
                    }
                    Button {
                        width: units.gu(10)
                        text: "Test"
                        onClicked: if (powerAndSensors) powerAndSensors.playSound(clockState.chimeSound)
                    }
                }

                SettingSlider {
                    labelText: "Chime Volume"
                    valueText: Math.round(clockState.chimeVolume * 100) + "%"
                    fromValue: 0.1
                    toValue: 1.0
                    stepValue: 0.05
                    currentValue: clockState.chimeVolume
                    onSliderMoved: clockState.chimeVolume = val
                }

                SettingToggle {
                    titleText: "Quiet Hours"
                    subtitleText: "Mute hourly chimes while sleeping"
                    checked: clockState.quietHoursEnabled
                    onToggled: clockState.quietHoursEnabled = value
                }

                HourStepper {
                    visible: clockState.quietHoursEnabled
                    label: "Quiet Start"
                    minutesValue: clockState.quietStartMinutes
                    onUpdated: clockState.quietStartMinutes = newMinutes
                }
                HourStepper {
                    visible: clockState.quietHoursEnabled
                    label: "Quiet End"
                    minutesValue: clockState.quietEndMinutes
                    onUpdated: clockState.quietEndMinutes = newMinutes
                }

                SettingToggle {
                    titleText: "Pomodoro & Timer Alert Chime"
                    checked: clockState.timerChimeEnabled
                    onToggled: clockState.timerChimeEnabled = value
                }
            }

            // TAB 7: DESK LAYOUT & ORIENTATION
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 7

                SectionTitle { text: "Desk Stand Layout" }

                ChipSelector {
                    items: [
                        { id: "split", name: "Split (Clock + Widgets)" },
                        { id: "hero", name: "Full Hero Clock Only" }
                    ]
                    currentId: clockState.layoutMode
                    onPicked: clockState.layoutMode = itemId
                }

                SectionTitle { text: "Software Screen Rotation" }

                ChipSelector {
                    items: [
                        { id: "auto", name: "Auto" },
                        { id: "landscape", name: "Landscape" },
                        { id: "landscapeFlipped", name: "Landscape Flipped" },
                        { id: "portrait", name: "Portrait" },
                        { id: "portraitFlipped", name: "Portrait Flipped" }
                    ]
                    currentId: clockState.orientationMode
                    onPicked: clockState.orientationMode = itemId
                }

                SettingToggle {
                    titleText: "Fairphone 4 Notch & Corner Safe Padding"
                    subtitleText: "Keeps clock and badges clear of display cutouts"
                    checked: clockState.notchSafePadding
                    onToggled: clockState.notchSafePadding = value
                }

                SettingToggle {
                    titleText: "Show Top Status Strip"
                    subtitleText: "Quick badges, rotate, lock, and settings buttons"
                    checked: clockState.showStatusStrip
                    onToggled: clockState.showStatusStrip = value
                }

                SectionTitle { text: "Reset" }

                Button {
                    text: "Reset Preferences to Defaults"
                    color: theme.palette.normal.negative
                    onClicked: {
                        clockState.faceId = "editorial";
                        clockState.themeId = "amber_desk";
                        clockState.use24h = true;
                        clockState.leadingZero = true;
                        clockState.showSeconds = true;
                        clockState.blinkColon = true;
                        clockState.fontFamily = "Ubuntu Sans";
                        clockState.clockScale = 1.0;
                        clockState.editorialStacked = false;
                        clockState.dualToneDigits = true;
                        clockState.bgMode = "rings";
                        clockState.layoutMode = "split";
                        clockState.orientationMode = "auto";
                        clockState.dimmerLevel = 0.0;
                        clockState.manualNightMode = false;
                        clockState.keepScreenOn = true;
                    }
                }
            }
        }
    }
}
