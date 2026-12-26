import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Column {
    id: clockTabRoot
    property var clockState
    property string subTab: "faces" // "faces" | "face_options" | "format"
    property string selectedFaceCategory: "all"
    property bool editDeckMode: false

    signal subTabRequested(string nextSubTab)
    signal categoryRequested(string nextCategory)

    width: parent ? parent.width : units.gu(36)
    spacing: units.gu(1.3)

    readonly property var currentFaceMeta: Helpers.findFace(clockState ? clockState.faceId : "editorial")

    SubTabStrip {
        items: [
            { id: "faces", name: "Faces" },
            { id: "face_options", name: "This Face" },
            { id: "format", name: "Time & Date" }
        ]
        currentId: clockTabRoot.subTab
        onSelected: clockTabRoot.subTabRequested(subId)
    }

    // SUB-TAB 1: ONE-TAP PRESETS & WATCH FACES
    Column {
        width: parent.width
        spacing: units.gu(1.3)
        visible: clockTabRoot.subTab === "faces"

        SettingSectionTitle {
            text: "One-Tap Looks (" + Helpers.STYLE_PRESETS.length + ")"
        }

        Flickable {
            width: parent.width
            height: units.gu(7.6)
            contentWidth: presetRow.implicitWidth + units.gu(1)
            clip: true
            flickableDirection: Flickable.HorizontalFlick

            Row {
                id: presetRow
                spacing: units.gu(0.9)

                Repeater {
                    model: Helpers.STYLE_PRESETS.length
                    Rectangle {
                        property var pr: Helpers.STYLE_PRESETS[index]
                        property var prTheme: Helpers.findTheme(pr.themeId)
                        property bool sel: clockState && clockState.activePresetId === pr.id && clockState.faceId === pr.faceId
                        width: units.gu(21)
                        height: units.gu(7.4)
                        radius: units.gu(1.1)
                        color: prTheme.bg
                        border.width: sel ? 2 : 1
                        border.color: sel ? Helpers.STUDIO.accent : Helpers.STUDIO.border

                        Column {
                            anchors.fill: parent
                            anchors.margins: units.gu(0.9)
                            spacing: 3

                            Row {
                                width: parent.width
                                spacing: 4
                                Rectangle { width: 9; height: 9; radius: 4.5; color: prTheme.fg; anchors.verticalCenter: parent.verticalCenter }
                                Rectangle { width: 9; height: 9; radius: 4.5; color: prTheme.accent; anchors.verticalCenter: parent.verticalCenter }
                                Label {
                                    text: pr.name
                                    color: prTheme.fg
                                    fontSize: "small"
                                    font.bold: true
                                    elide: Text.ElideRight
                                    width: parent.width - 30
                                }
                            }

                            Label {
                                text: pr.subtitle
                                color: prTheme.min
                                opacity: 0.85
                                fontSize: "x-small"
                                width: parent.width
                                maximumLineCount: 2
                                wrapMode: Text.WordWrap
                                elide: Text.ElideRight
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: if (clockState) clockState.applyPreset(pr.id)
                        }
                    }
                }
            }
        }

        Item {
            width: parent.width
            height: Math.max(facesHeaderTitle.height, deckActionRow.height)

            SettingSectionTitle {
                id: facesHeaderTitle
                anchors.left: parent.left
                anchors.right: deckActionRow.left
                anchors.rightMargin: units.gu(1)
                text: clockTabRoot.editDeckMode
                    ? ("Swipe Deck (" + (clockState ? clockState.enabledFaces.length : 0) + "/" + Helpers.FACES.length + ")")
                    : ("Watch Faces (" + Helpers.FACES.length + ")")
            }

            Row {
                id: deckActionRow
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                spacing: units.gu(0.6)

                StudioPillButton {
                    visible: clockTabRoot.editDeckMode && clockState && clockState.enabledFaces.length < Helpers.FACES.length
                    labelText: "Show All"
                    onTriggered: if (clockState) clockState.enableAllFaces()
                }

                StudioPillButton {
                    labelText: clockTabRoot.editDeckMode ? "Done" : "Swipe Deck"
                    active: clockTabRoot.editDeckMode
                    onTriggered: clockTabRoot.editDeckMode = !clockTabRoot.editDeckMode
                }
            }
        }

        Label {
            visible: clockTabRoot.editDeckMode
            width: parent.width
            wrapMode: Text.WordWrap
            fontSize: "x-small"
            color: Helpers.STUDIO.textSecondary
            text: "Tap faces below to include or hide them when swiping left/right on the desk clock."
        }

        ChipSelector {
            items: Helpers.FACE_CATEGORIES
            currentId: clockTabRoot.selectedFaceCategory
            onPicked: clockTabRoot.categoryRequested(itemId)
        }

        Flow {
            width: parent.width
            spacing: units.gu(1.0)

            Repeater {
                model: Helpers.FACES.length
                Rectangle {
                    property var face: Helpers.FACES[index]
                    property bool matchesCat: clockTabRoot.selectedFaceCategory === "all" || face.category === clockTabRoot.selectedFaceCategory
                    property bool sel: clockState && clockState.faceId === face.id
                    property bool pinned: clockState && clockState.enabledFaces.indexOf(face.id) >= 0
                    visible: matchesCat
                    width: (parent.width >= units.gu(38)) ? ((parent.width - units.gu(1.0)) / 2) : parent.width
                    height: units.gu(7.0)
                    radius: units.gu(1.1)
                    opacity: (clockTabRoot.editDeckMode && !pinned) ? 0.55 : 1.0
                    color: (clockTabRoot.editDeckMode ? pinned : sel)
                        ? Helpers.rgba(Helpers.STUDIO.accent, 0.14)
                        : Helpers.STUDIO.surface
                    border.width: (clockTabRoot.editDeckMode ? pinned : sel) ? 1.5 : 1
                    border.color: (clockTabRoot.editDeckMode ? pinned : sel)
                        ? Helpers.STUDIO.accent
                        : Helpers.STUDIO.borderSubtle

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (!clockState) return;
                            if (clockTabRoot.editDeckMode) {
                                clockState.toggleFaceEnabled(face.id);
                            } else {
                                clockState.activePresetId = "";
                                clockState.faceId = face.id;
                            }
                        }
                    }

                    Row {
                        anchors.fill: parent
                        anchors.margins: units.gu(1.0)
                        spacing: units.gu(1.0)

                        FaceThumbnail {
                            anchors.verticalCenter: parent.verticalCenter
                            faceId: face.id
                            selected: clockTabRoot.editDeckMode ? pinned : sel
                            accentColor: clockState ? clockState.effectiveAccent : Helpers.STUDIO.accent
                        }

                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.max(0, parent.width - units.gu(5.8))
                            spacing: 2

                            Row {
                                width: parent.width
                                spacing: 4

                                Label {
                                    width: parent.width - (statusTag.visible ? statusTag.width + 4 : 0)
                                    text: face.name
                                    font.bold: true
                                    fontSize: "small"
                                    elide: Text.ElideRight
                                    color: Helpers.STUDIO.textPrimary
                                    anchors.verticalCenter: parent.verticalCenter
                                }

                                Rectangle {
                                    id: statusTag
                                    visible: clockTabRoot.editDeckMode || !pinned
                                    width: tagLbl.implicitWidth + units.gu(1.2)
                                    height: units.gu(2.1)
                                    radius: height / 2
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: pinned ? Helpers.rgba(Helpers.STUDIO.accent, 0.20) : Helpers.STUDIO.chip

                                    Label {
                                        id: tagLbl
                                        anchors.centerIn: parent
                                        text: pinned ? "Swipe" : "Hidden"
                                        fontSize: "x-small"
                                        color: pinned ? Helpers.STUDIO.accent : Helpers.STUDIO.textSecondary
                                    }
                                }
                            }

                            Label {
                                text: face.subtitle
                                fontSize: "x-small"
                                width: parent.width
                                elide: Text.ElideRight
                                color: Helpers.STUDIO.textSecondary
                            }
                        }
                    }
                }
            }
        }
    }

    // SUB-TAB 2: ACTIVE FACE OPTIONS
    Column {
        width: parent.width
        spacing: units.gu(1.1)
        visible: clockTabRoot.subTab === "face_options"

        Item {
            width: parent.width
            height: Math.max(faceOptTitle.height, switchFaceBtn.height)

            SettingSectionTitle {
                id: faceOptTitle
                anchors.left: parent.left
                anchors.right: switchFaceBtn.left
                anchors.rightMargin: units.gu(1)
                text: clockTabRoot.currentFaceMeta.name + " Options"
            }

            StudioPillButton {
                id: switchFaceBtn
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                labelText: "Switch Face"
                onTriggered: clockTabRoot.subTabRequested("faces")
            }
        }

        SettingToggle {
            visible: clockState.faceId === "editorial"
            titleText: "Stacked Hours Over Minutes"
            subtitleText: "Large vertical iOS-style layout"
            checked: clockState.editorialStacked
            onToggled: { clockState.activePresetId = ""; clockState.editorialStacked = value; }
        }

        SettingToggle {
            visible: clockState.faceId === "poster"
            titleText: "Stacked Poster Numerals"
            subtitleText: "Vertical edge-to-edge stack vs wide split columns"
            checked: clockState.posterStacked
            onToggled: { clockState.activePresetId = ""; clockState.posterStacked = value; }
        }

        Column {
            visible: clockState.faceId === "flip"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Flip Card Material"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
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
                onPicked: { clockState.activePresetId = ""; clockState.flipStyle = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "nixie"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Nixie Tube Tint"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "amber", name: "Classic Orange" },
                    { id: "violet", name: "Violet Plasma" },
                    { id: "ruby", name: "Ruby Neon" },
                    { id: "cyan", name: "VFD Cyan" }
                ]
                currentId: clockState.nixieTint
                onPicked: { clockState.activePresetId = ""; clockState.nixieTint = itemId; }
            }
            SettingToggle {
                titleText: "Visible Filament Mesh"
                subtitleText: "Show wire grid and unlit cathode silhouettes"
                checked: clockState.nixieShowMesh
                onToggled: { clockState.activePresetId = ""; clockState.nixieShowMesh = value; }
            }
        }

        Column {
            visible: clockState.faceId === "casio"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "LCD Module Colorway"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "classic_grey", name: "Classic Green-Grey" },
                    { id: "gold_lcd", name: "Vintage Gold" },
                    { id: "negative_blue", name: "Negative Blue" },
                    { id: "amber_glow", name: "Amber Backlight" }
                ]
                currentId: clockState.lcdStyle
                onPicked: { clockState.activePresetId = ""; clockState.lcdStyle = itemId; }
            }
            SettingToggle {
                titleText: "EL Backlight Gradient"
                checked: clockState.lcdBacklight
                onToggled: { clockState.activePresetId = ""; clockState.lcdBacklight = value; }
            }
        }

        SettingToggle {
            visible: clockState.faceId === "segment"
            titleText: "Slanted 7-Segment Digits"
            subtitleText: "Classic italic LED lean"
            checked: clockState.segmentSlant
            onToggled: { clockState.activePresetId = ""; clockState.segmentSlant = value; }
        }

        Column {
            visible: clockState.faceId === "neon"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Neon Tube Frame"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "framed", name: "Single Tube" },
                    { id: "double", name: "Double Border" },
                    { id: "open", name: "Floating Open" }
                ]
                currentId: clockState.neonStyle
                onPicked: { clockState.activePresetId = ""; clockState.neonStyle = itemId; }
            }
            SettingSlider {
                labelText: "Neon Tube Glow Intensity"
                valueText: Math.round(clockState.neonGlowLevel * 100) + "%"
                fromValue: 0.1
                toValue: 1.0
                stepValue: 0.05
                currentValue: clockState.neonGlowLevel
                onSliderMoved: { clockState.activePresetId = ""; clockState.neonGlowLevel = val; }
            }
        }

        Column {
            visible: clockState.faceId === "terminal"
            width: parent.width
            spacing: units.gu(1)
            SettingToggle {
                titleText: "CRT Scanlines"
                checked: clockState.terminalScanlines
                onToggled: { clockState.activePresetId = ""; clockState.terminalScanlines = value; }
            }
            SettingToggle {
                titleText: "Live Telemetry Lines"
                subtitleText: "Show day progress bar, weather, and power readout"
                checked: clockState.terminalShowTelemetry
                onToggled: { clockState.activePresetId = ""; clockState.terminalShowTelemetry = value; }
            }
        }

        Column {
            visible: clockState.faceId === "analog"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Analog Dial Markings"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "railway", name: "Swiss Railway" },
                    { id: "dots", name: "Minimal Dots" },
                    { id: "bauhaus", name: "Bauhaus Numbers" },
                    { id: "roman", name: "Roman Numerals" },
                    { id: "index", name: "Baton Index" }
                ]
                currentId: clockState.analogDialStyle
                onPicked: { clockState.activePresetId = ""; clockState.analogDialStyle = itemId; }
            }
            Label { text: "Hand Shape"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "classic", name: "Classic Stick" },
                    { id: "baton", name: "Dauphine Baton" },
                    { id: "skeleton", name: "Skeleton Open" }
                ]
                currentId: clockState.analogHandStyle
                onPicked: { clockState.activePresetId = ""; clockState.analogHandStyle = itemId; }
            }
            SettingToggle {
                titleText: "Date Aperture Window"
                subtitleText: "Show day of month box at 3 o'clock"
                checked: clockState.analogShowDateWindow
                onToggled: { clockState.activePresetId = ""; clockState.analogShowDateWindow = value; }
            }
        }

        Column {
            visible: clockState.faceId === "chronograph"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Chronograph Bezel"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "tachymeter", name: "Tachymeter" },
                    { id: "compass", name: "Pilot Compass" },
                    { id: "diver", name: "Diver 60m" }
                ]
                currentId: clockState.chronoBezelStyle
                onPicked: { clockState.activePresetId = ""; clockState.chronoBezelStyle = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "radial"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Rotary Drum Layout"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "tape", name: "Sliding Tape" },
                    { id: "rings", name: "Concentric Discs" }
                ]
                currentId: clockState.drumMode
                onPicked: { clockState.activePresetId = ""; clockState.drumMode = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "braun"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Chassis Finish"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "light_chassis", name: "Warm Matte White" },
                    { id: "dark_chassis", name: "Matte Charcoal" }
                ]
                currentId: clockState.braunStyle
                onPicked: { clockState.activePresetId = ""; clockState.braunStyle = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "orbital"
            width: parent.width
            spacing: units.gu(1)
            SettingToggle {
                titleText: "Center Digital Readout"
                checked: clockState.orbitalShowCenter
                onToggled: { clockState.activePresetId = ""; clockState.orbitalShowCenter = value; }
            }
            SettingToggle {
                titleText: "Bold Progress Rings"
                checked: clockState.orbitalThickRing
                onToggled: { clockState.activePresetId = ""; clockState.orbitalThickRing = value; }
            }
        }

        Column {
            visible: clockState.faceId === "wallpaper"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Card Vertical Alignment"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "center", name: "Centered" },
                    { id: "top", name: "Top (Show Subject)" },
                    { id: "bottom", name: "Bottom Docked" }
                ]
                currentId: clockState.wallpaperAlign
                onPicked: { clockState.activePresetId = ""; clockState.wallpaperAlign = itemId; }
            }
        }

        SettingToggle {
            visible: clockState.faceId === "solar"
            titleText: "Show Circadian Sun/Moon Arc"
            checked: clockState.solarShowArc
            onToggled: { clockState.activePresetId = ""; clockState.solarShowArc = value; }
        }

        Column {
            visible: clockState.faceId === "bento"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Complication Gauge Style"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "ring", name: "Circular Rings" },
                    { id: "pill", name: "Progress Bars" }
                ]
                currentId: clockState.bentoPillStyle
                onPicked: { clockState.activePresetId = ""; clockState.bentoPillStyle = itemId; }
            }
        }

        SettingToggle {
            visible: clockState.faceId === "matrix" || clockState.faceId === "binary"
            titleText: "Square LED Pixels"
            subtitleText: "Use square blocks instead of round dots"
            checked: clockState.matrixSquareDots
            onToggled: { clockState.activePresetId = ""; clockState.matrixSquareDots = value; }
        }

        SettingToggle {
            visible: clockState.faceId === "word"
            titleText: "Corner Exact-Minute Dots"
            subtitleText: "Light 1 to 4 corner dots for exact minutes"
            checked: clockState.wordShowExactDots
            onToggled: { clockState.activePresetId = ""; clockState.wordShowExactDots = value; }
        }

        Column {
            visible: clockState.faceId === "poster_max"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Poster Max Layout"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "auto", name: "Auto (Responsive)" },
                    { id: "stacked", name: "Stacked HH / MM" },
                    { id: "inline", name: "Wide Inline" }
                ]
                currentId: clockState.posterMaxLayout
                onPicked: { clockState.activePresetId = ""; clockState.posterMaxLayout = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "ultra_modular"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Dial Readout Mode"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "hybrid", name: "Analog + Digital" },
                    { id: "analog", name: "Pure Analog" }
                ]
                currentId: clockState.ultraDialMode
                onPicked: { clockState.activePresetId = ""; clockState.ultraDialMode = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "giant_split"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Split Panel Framing"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "panels", name: "Filled Panels" },
                    { id: "hairline", name: "Wireframe Outline" },
                    { id: "minimal", name: "Borderless Rule" }
                ]
                currentId: clockState.giantSplitStyle
                onPicked: { clockState.activePresetId = ""; clockState.giantSplitStyle = itemId; }
            }
        }

        Column {
            visible: clockState.faceId === "chrono_ring"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Progress Track Shape"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: [
                    { id: "auto", name: "Auto (Stadium / Circle)" },
                    { id: "stadium", name: "Full Stadium" },
                    { id: "circle", name: "Circular Ring" }
                ]
                currentId: clockState.chronoRingShape
                onPicked: { clockState.activePresetId = ""; clockState.chronoRingShape = itemId; }
            }
        }

        // Shared second-hand motion control for horology and sweep dials
        Column {
            visible: clockState.faceId === "analog" || clockState.faceId === "chronograph" || clockState.faceId === "ultra_modular" || clockState.faceId === "chrono_ring"
            width: parent.width
            spacing: units.gu(1)
            Label { text: "Second Hand Motion"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
            ChipSelector {
                items: clockState.faceId === "chrono_ring"
                    ? [
                        { id: "smooth", name: "Smooth Sweep" },
                        { id: "tick", name: "1 Hz Tick" }
                    ]
                    : [
                        { id: "smooth", name: "Smooth Sweep" },
                        { id: "tick", name: "1 Hz Quartz Tick" },
                        { id: "hidden", name: "Hidden" }
                    ]
                currentId: (clockState.faceId === "chrono_ring" && clockState.analogSecondsMode === "hidden") ? "tick" : clockState.analogSecondsMode
                onPicked: { clockState.activePresetId = ""; clockState.analogSecondsMode = itemId; }
            }
        }
    }

    // SUB-TAB 3: TIME & DATE FORMAT
    Column {
        width: parent.width
        spacing: units.gu(1)
        visible: clockTabRoot.subTab === "format"

        SettingSectionTitle { text: "Time & Date Format" }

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

        Label { text: "Date Format Style"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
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
    }
}
