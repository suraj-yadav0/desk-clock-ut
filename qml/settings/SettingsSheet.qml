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
    property string selectedFaceCategory: "all"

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

            // TAB 0: CLOCK FACES & STUDIO PRESETS
            Column {
                width: parent.width
                spacing: units.gu(1.3)
                visible: settingsPage.activeTab === 0

                // Live Preview Card
                Rectangle {
                    id: livePreviewCard
                    property bool previewCompact: false
                    width: parent.width
                    height: units.gu(20)
                    radius: units.gu(1.8)
                    color: clockState.effectiveBg
                    border.width: 1
                    border.color: theme.palette.normal.base
                    clip: true

                    BackgroundEngine {
                        anchors.fill: parent
                        clockState: settingsPage.clockState
                    }

                    Loader {
                        id: previewLoader
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: livePreviewCard.previewCompact ? (parent.width * 0.72) : parent.width
                        function refreshPreview() {
                            if (settingsPage.activeTab !== 0 || !settingsPage.clockState) {
                                source = "";
                                return;
                            }
                            var faceMeta = Helpers.findFace(settingsPage.clockState.faceId);
                            setSource(Qt.resolvedUrl("../faces/" + faceMeta.source), {
                                clockState: settingsPage.clockState,
                                weatherService: settingsPage.weatherService,
                                powerAndSensors: settingsPage.powerAndSensors,
                                compactMode: livePreviewCard.previewCompact
                            });
                        }
                        onItemChanged: {
                            if (item) {
                                item.compactMode = Qt.binding(function() { return livePreviewCard.previewCompact; });
                            }
                        }
                        Component.onCompleted: refreshPreview()
                        Connections {
                            target: settingsPage
                            function onActiveTabChanged() { previewLoader.refreshPreview(); }
                        }
                        Connections {
                            target: settingsPage.clockState || null
                            function onFaceIdChanged() { previewLoader.refreshPreview(); }
                        }
                    }

                    // Simulated compact widget rail in preview when previewCompact is active
                    Rectangle {
                        visible: livePreviewCard.previewCompact
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        anchors.margins: units.gu(0.8)
                        width: parent.width * 0.25
                        radius: units.gu(1.2)
                        color: Helpers.rgba(clockState.effectiveSurface, 0.75)
                        border.width: 1
                        border.color: Helpers.rgba(clockState.effectiveFg, 0.16)

                        Label {
                            anchors.centerIn: parent
                            text: "Widget\nRail"
                            horizontalAlignment: Text.AlignHCenter
                            color: clockState.effectiveAccent
                            fontSize: "x-small"
                            font.bold: true
                        }
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.margins: units.gu(1)
                        height: units.gu(2.8)
                        width: prevTagLbl.implicitWidth + units.gu(1.8)
                        radius: height / 2
                        color: Qt.rgba(0, 0, 0, 0.55)
                        Label {
                            id: prevTagLbl
                            anchors.centerIn: parent
                            text: "LIVE: " + Helpers.findFace(clockState.faceId).name
                            color: "#FFFFFF"
                            fontSize: "x-small"
                            font.bold: true
                        }
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: units.gu(1)
                        height: units.gu(2.8)
                        width: prevModeLbl.implicitWidth + units.gu(1.8)
                        radius: height / 2
                        color: livePreviewCard.previewCompact ? Qt.rgba(0.22, 0.74, 0.97, 0.75) : Qt.rgba(0, 0, 0, 0.55)
                        Label {
                            id: prevModeLbl
                            anchors.centerIn: parent
                            text: livePreviewCard.previewCompact ? "With Widgets" : "Full-Bleed"
                            color: "#FFFFFF"
                            fontSize: "x-small"
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: livePreviewCard.previewCompact = !livePreviewCard.previewCompact
                        }
                    }
                }

                SectionTitle { text: "Studio Presets (" + Helpers.STYLE_PRESETS.length + " One-Tap Looks)" }

                Flickable {
                    width: parent.width
                    height: units.gu(8.6)
                    contentWidth: presetRow.implicitWidth + units.gu(1)
                    clip: true
                    flickableDirection: Flickable.HorizontalFlick

                    Row {
                        id: presetRow
                        spacing: units.gu(1)

                        Repeater {
                            model: Helpers.STYLE_PRESETS.length
                            Rectangle {
                                property var pr: Helpers.STYLE_PRESETS[index]
                                property var prTheme: Helpers.findTheme(pr.themeId)
                                property bool sel: clockState.activePresetId === pr.id && clockState.faceId === pr.faceId
                                width: units.gu(22)
                                height: units.gu(8.2)
                                radius: units.gu(1.2)
                                color: prTheme.bg
                                border.width: sel ? 2.5 : 1
                                border.color: sel ? theme.palette.normal.activity : "#475569"

                                Column {
                                    anchors.fill: parent
                                    anchors.margins: units.gu(1)
                                    spacing: 3

                                    Row {
                                        width: parent.width
                                        spacing: 4
                                        Rectangle { width: 10; height: 10; radius: 5; color: prTheme.fg; anchors.verticalCenter: parent.verticalCenter }
                                        Rectangle { width: 10; height: 10; radius: 5; color: prTheme.accent; anchors.verticalCenter: parent.verticalCenter }
                                        Label {
                                            text: pr.name
                                            color: prTheme.fg
                                            fontSize: "small"
                                            font.bold: true
                                            elide: Text.ElideRight
                                            width: parent.width - 32
                                        }
                                    }

                                    Label {
                                        text: pr.subtitle
                                        color: prTheme.min
                                        fontSize: "x-small"
                                        width: parent.width
                                        maximumLineCount: 2
                                        wrapMode: Text.WordWrap
                                        elide: Text.ElideRight
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: clockState.applyPreset(pr.id)
                                }
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    SectionTitle {
                        width: parent.width - units.gu(12)
                        text: "Watch Faces (" + Helpers.FACES.length + " Styles)"
                    }
                    Button {
                        width: units.gu(12)
                        anchors.bottom: parent.bottom
                        text: "Pin All"
                        visible: clockState.enabledFaces.length < Helpers.FACES.length
                        onClicked: clockState.enableAllFaces()
                    }
                }

                ChipSelector {
                    items: Helpers.FACE_CATEGORIES
                    currentId: settingsPage.selectedFaceCategory
                    onPicked: settingsPage.selectedFaceCategory = itemId
                }

                Flow {
                    width: parent.width
                    spacing: units.gu(1)

                    Repeater {
                        model: Helpers.FACES.length
                        Rectangle {
                            property var face: Helpers.FACES[index]
                            property bool matchesCat: settingsPage.selectedFaceCategory === "all" || face.category === settingsPage.selectedFaceCategory
                            property bool sel: clockState.faceId === face.id
                            property bool pinned: clockState.enabledFaces.indexOf(face.id) >= 0
                            visible: matchesCat
                            width: Math.max(units.gu(18), (parent.width - units.gu(2)) / 2)
                            height: units.gu(8.4)
                            radius: units.gu(1.2)
                            color: sel ? Qt.rgba(0.22, 0.74, 0.97, 0.16) : theme.palette.normal.base
                            border.width: sel ? 2 : 1
                            border.color: sel ? theme.palette.normal.activity : theme.palette.normal.base

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    clockState.activePresetId = "";
                                    clockState.faceId = face.id;
                                }
                            }

                            Column {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.margins: units.gu(1)
                                spacing: 3

                                Row {
                                    width: parent.width
                                    spacing: 4

                                    Label {
                                        width: parent.width - units.gu(6.2)
                                        text: face.name
                                        font.bold: true
                                        fontSize: "small"
                                        elide: Text.ElideRight
                                        color: sel ? theme.palette.normal.activity : theme.palette.normal.baseText
                                        anchors.verticalCenter: parent.verticalCenter
                                    }

                                    Rectangle {
                                        width: units.gu(5.6)
                                        height: units.gu(2.4)
                                        radius: height / 2
                                        anchors.verticalCenter: parent.verticalCenter
                                        color: pinned ? Qt.rgba(0.22, 0.74, 0.97, 0.24) : Qt.rgba(0.5, 0.5, 0.5, 0.16)
                                        border.width: 1
                                        border.color: pinned ? theme.palette.normal.activity : theme.palette.normal.baseText

                                        Label {
                                            anchors.centerIn: parent
                                            text: pinned ? "Swipe" : "Hidden"
                                            fontSize: "x-small"
                                            color: pinned ? theme.palette.normal.activity : theme.palette.normal.baseText
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            anchors.margins: -4
                                            onClicked: clockState.toggleFaceEnabled(face.id)
                                        }
                                    }
                                }

                                Label {
                                    text: face.subtitle
                                    fontSize: "x-small"
                                    width: parent.width
                                    elide: Text.ElideRight
                                    opacity: 0.75
                                }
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

                SettingToggle {
                    visible: clockState.faceId === "poster"
                    titleText: "Stacked Poster Numerals"
                    subtitleText: "Vertical edge-to-edge stack vs wide split columns"
                    checked: clockState.posterStacked
                    onToggled: clockState.posterStacked = value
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
                            { id: "crimson", name: "Crimson Night" },
                            { id: "titanium", name: "Brushed Titanium" },
                            { id: "cobalt", name: "Cobalt Navy" }
                        ]
                        currentId: clockState.flipStyle
                        onPicked: clockState.flipStyle = itemId
                    }
                }

                Column {
                    visible: clockState.faceId === "nixie"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Nixie Tube Tint"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "amber", name: "Classic Orange" },
                            { id: "violet", name: "Violet Plasma" },
                            { id: "ruby", name: "Ruby Neon" },
                            { id: "cyan", name: "VFD Cyan" }
                        ]
                        currentId: clockState.nixieTint
                        onPicked: clockState.nixieTint = itemId
                    }
                    SettingToggle {
                        titleText: "Visible Filament Mesh"
                        subtitleText: "Show wire grid and unlit cathode silhouettes"
                        checked: clockState.nixieShowMesh
                        onToggled: clockState.nixieShowMesh = value
                    }
                }

                Column {
                    visible: clockState.faceId === "casio"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "LCD Module Colorway"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "classic_grey", name: "Classic Green-Grey" },
                            { id: "gold_lcd", name: "Vintage Gold" },
                            { id: "negative_blue", name: "Negative Blue" },
                            { id: "amber_glow", name: "Amber Backlight" }
                        ]
                        currentId: clockState.lcdStyle
                        onPicked: clockState.lcdStyle = itemId
                    }
                    SettingToggle {
                        titleText: "EL Backlight Gradient"
                        checked: clockState.lcdBacklight
                        onToggled: clockState.lcdBacklight = value
                    }
                }

                SettingToggle {
                    visible: clockState.faceId === "segment"
                    titleText: "Slanted 7-Segment Digits"
                    subtitleText: "Classic italic LED lean"
                    checked: clockState.segmentSlant
                    onToggled: clockState.segmentSlant = value
                }

                Column {
                    visible: clockState.faceId === "neon"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Neon Tube Frame"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "framed", name: "Single Tube" },
                            { id: "double", name: "Double Border" },
                            { id: "open", name: "Floating Open" }
                        ]
                        currentId: clockState.neonStyle
                        onPicked: clockState.neonStyle = itemId
                    }
                    SettingSlider {
                        labelText: "Neon Tube Glow Intensity"
                        valueText: Math.round(clockState.neonGlowLevel * 100) + "%"
                        fromValue: 0.1
                        toValue: 1.0
                        stepValue: 0.05
                        currentValue: clockState.neonGlowLevel
                        onSliderMoved: clockState.neonGlowLevel = val
                    }
                }

                Column {
                    visible: clockState.faceId === "terminal"
                    width: parent.width
                    spacing: units.gu(1)
                    SettingToggle {
                        titleText: "CRT Scanlines"
                        checked: clockState.terminalScanlines
                        onToggled: clockState.terminalScanlines = value
                    }
                    SettingToggle {
                        titleText: "Live Telemetry Lines"
                        subtitleText: "Show day progress bar, weather, and power readout"
                        checked: clockState.terminalShowTelemetry
                        onToggled: clockState.terminalShowTelemetry = value
                    }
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
                            { id: "bauhaus", name: "Bauhaus Numbers" },
                            { id: "roman", name: "Roman Numerals" },
                            { id: "index", name: "Baton Index" }
                        ]
                        currentId: clockState.analogDialStyle
                        onPicked: clockState.analogDialStyle = itemId
                    }
                    Label { text: "Hand Shape"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "classic", name: "Classic Stick" },
                            { id: "baton", name: "Dauphine Baton" },
                            { id: "skeleton", name: "Skeleton Open" }
                        ]
                        currentId: clockState.analogHandStyle
                        onPicked: clockState.analogHandStyle = itemId
                    }
                    SettingToggle {
                        titleText: "Date Aperture Window"
                        subtitleText: "Show day of month box at 3 o'clock"
                        checked: clockState.analogShowDateWindow
                        onToggled: clockState.analogShowDateWindow = value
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

                Column {
                    visible: clockState.faceId === "chronograph"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Chronograph Bezel"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "tachymeter", name: "Tachymeter" },
                            { id: "compass", name: "Pilot Compass" },
                            { id: "diver", name: "Diver 60m" }
                        ]
                        currentId: clockState.chronoBezelStyle
                        onPicked: clockState.chronoBezelStyle = itemId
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

                Column {
                    visible: clockState.faceId === "radial"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Rotary Drum Layout"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "tape", name: "Sliding Tape" },
                            { id: "rings", name: "Concentric Discs" }
                        ]
                        currentId: clockState.drumMode
                        onPicked: clockState.drumMode = itemId
                    }
                }

                Column {
                    visible: clockState.faceId === "braun"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Chassis Finish"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "light_chassis", name: "Warm Matte White" },
                            { id: "dark_chassis", name: "Matte Charcoal" }
                        ]
                        currentId: clockState.braunStyle
                        onPicked: clockState.braunStyle = itemId
                    }
                }

                Column {
                    visible: clockState.faceId === "orbital"
                    width: parent.width
                    spacing: units.gu(1)
                    SettingToggle {
                        titleText: "Center Digital Readout"
                        checked: clockState.orbitalShowCenter
                        onToggled: clockState.orbitalShowCenter = value
                    }
                    SettingToggle {
                        titleText: "Bold Progress Rings"
                        checked: clockState.orbitalThickRing
                        onToggled: clockState.orbitalThickRing = value
                    }
                }

                Column {
                    visible: clockState.faceId === "wallpaper"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Card Vertical Alignment"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "center", name: "Centered" },
                            { id: "top", name: "Top (Show Subject)" },
                            { id: "bottom", name: "Bottom Docked" }
                        ]
                        currentId: clockState.wallpaperAlign
                        onPicked: clockState.wallpaperAlign = itemId
                    }
                }

                SettingToggle {
                    visible: clockState.faceId === "solar"
                    titleText: "Show Circadian Sun/Moon Arc"
                    checked: clockState.solarShowArc
                    onToggled: clockState.solarShowArc = value
                }

                Column {
                    visible: clockState.faceId === "bento"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Complication Gauge Style"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "ring", name: "Circular Rings" },
                            { id: "pill", name: "Progress Bars" }
                        ]
                        currentId: clockState.bentoPillStyle
                        onPicked: clockState.bentoPillStyle = itemId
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

                Column {
                    visible: clockState.faceId === "poster_max"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Poster Max Layout"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "auto", name: "Auto (Responsive)" },
                            { id: "stacked", name: "Stacked HH / MM" },
                            { id: "inline", name: "Wide Inline" }
                        ]
                        currentId: clockState.posterMaxLayout
                        onPicked: clockState.posterMaxLayout = itemId
                    }
                }

                Column {
                    visible: clockState.faceId === "ultra_modular"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Dial Readout Mode"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "hybrid", name: "Analog + Digital" },
                            { id: "analog", name: "Pure Analog" }
                        ]
                        currentId: clockState.ultraDialMode
                        onPicked: clockState.ultraDialMode = itemId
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

                Column {
                    visible: clockState.faceId === "giant_split"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Split Panel Framing"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "panels", name: "Filled Panels" },
                            { id: "hairline", name: "Wireframe Outline" },
                            { id: "minimal", name: "Borderless Rule" }
                        ]
                        currentId: clockState.giantSplitStyle
                        onPicked: clockState.giantSplitStyle = itemId
                    }
                }

                Column {
                    visible: clockState.faceId === "chrono_ring"
                    width: parent.width
                    spacing: units.gu(1)
                    Label { text: "Progress Track Shape"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "auto", name: "Auto (Stadium / Circle)" },
                            { id: "stadium", name: "Full Stadium" },
                            { id: "circle", name: "Circular Ring" }
                        ]
                        currentId: clockState.chronoRingShape
                        onPicked: clockState.chronoRingShape = itemId
                    }
                    Label { text: "Seconds Sweep"; fontSize: "small" }
                    ChipSelector {
                        items: [
                            { id: "smooth", name: "Smooth Sweep" },
                            { id: "tick", name: "1 Hz Tick" }
                        ]
                        currentId: clockState.analogSecondsMode === "hidden" ? "tick" : clockState.analogSecondsMode
                        onPicked: clockState.analogSecondsMode = itemId
                    }
                }
            }

            // TAB 1: THEMES & COLORS
            Column {
                width: parent.width
                spacing: units.gu(1.2)
                visible: settingsPage.activeTab === 1

                SectionTitle { text: "Color Themes (" + Helpers.THEMES.length + " Presets)" }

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

                SectionTitle { text: "Card & Surface Style" }

                ChipSelector {
                    items: Helpers.SURFACE_STYLES
                    currentId: clockState.surfaceStyle
                    onPicked: clockState.surfaceStyle = itemId
                }

                SectionTitle { text: "Typography Digit Finish" }

                ChipSelector {
                    items: Helpers.DIGIT_FINISHES
                    currentId: clockState.digitFinish
                    onPicked: clockState.digitFinish = itemId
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

                SectionTitle { text: "Enabled Desk Widgets (Disable All for Full-Bleed Clock)" }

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

                SettingToggle {
                    visible: clockState.layoutMode === "split" && clockState.enabledWidgets.length > 0
                    titleText: "Collapse Widget Rail"
                    subtitleText: "Expand clock to 100% full-bleed while keeping enabled widgets"
                    checked: clockState.widgetsCollapsed
                    onToggled: clockState.widgetsCollapsed = value
                }

                Label {
                    visible: clockState.layoutMode === "split"
                    text: "Clock Width in Landscape Split"
                    fontSize: "small"
                }
                ChipSelector {
                    visible: clockState.layoutMode === "split"
                    items: [
                        { id: 0.60, name: "60 / 40" },
                        { id: 0.68, name: "68 / 32" },
                        { id: 0.72, name: "72 / 28 (Default)" },
                        { id: 0.76, name: "76 / 24" }
                    ]
                    currentId: clockState.splitClockRatio
                    onPicked: clockState.splitClockRatio = itemId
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
                    onClicked: clockState.resetDefaults()
                }
            }
        }
    }
}
