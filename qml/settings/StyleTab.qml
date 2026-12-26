import QtQuick 2.15
import Lomiri.Components 1.3
import "../components"
import "../ClockHelpers.js" as Helpers

Column {
    id: styleTabRoot
    property var clockState
    property string subTab: "colors" // "colors" | "type" | "backdrop"
    property string lastPresetThemeId: "amber_desk"

    signal subTabRequested(string nextSubTab)
    signal openPhotoPickerRequested()

    width: parent ? parent.width : units.gu(36)
    spacing: units.gu(1.2)

    Component.onCompleted: {
        if (clockState && clockState.themeId !== "custom") {
            lastPresetThemeId = clockState.themeId;
        }
    }

    SubTabStrip {
        items: [
            { id: "colors", name: "Colors" },
            { id: "type", name: "Type & Surface" },
            { id: "backdrop", name: "Backdrop" }
        ]
        currentId: styleTabRoot.subTab
        onSelected: styleTabRoot.subTabRequested(subId)
    }

    // SUB-TAB 1: COLOR THEMES & CUSTOM PALETTE
    Column {
        width: parent.width
        spacing: units.gu(1.2)
        visible: styleTabRoot.subTab === "colors"

        SettingSectionTitle { text: "Color Themes (" + Helpers.THEMES.length + ")" }

        Flow {
            width: parent.width
            spacing: units.gu(1.0)

            Repeater {
                model: Helpers.THEMES.length
                Rectangle {
                    property var th: Helpers.THEMES[index]
                    property bool sel: clockState && clockState.themeId === th.id
                    width: (parent.width >= units.gu(36)) ? ((parent.width - units.gu(1.0)) / 2) : parent.width
                    height: units.gu(6.2)
                    radius: units.gu(1.0)
                    color: th.bg
                    border.width: sel ? 2.5 : 1
                    border.color: sel ? Helpers.STUDIO.accent : Helpers.STUDIO.border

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
                        onClicked: {
                            styleTabRoot.lastPresetThemeId = th.id;
                            clockState.activePresetId = "";
                            clockState.themeId = th.id;
                        }
                    }
                }
            }
        }

        SettingToggle {
            titleText: "Dual-Tone Hour & Minute Colors"
            subtitleText: "Tint minutes with secondary palette color"
            checked: clockState.dualToneDigits
            onToggled: { clockState.activePresetId = ""; clockState.dualToneDigits = value; }
        }

        SettingToggle {
            titleText: "Use Custom Palette"
            subtitleText: "Define your own background, hour, minute, and accent colors"
            checked: clockState.themeId === "custom"
            onToggled: {
                clockState.activePresetId = "";
                if (value) {
                    if (clockState.themeId !== "custom") {
                        styleTabRoot.lastPresetThemeId = clockState.themeId;
                    }
                    clockState.themeId = "custom";
                } else {
                    clockState.themeId = styleTabRoot.lastPresetThemeId || "amber_desk";
                }
            }
        }

        Rectangle {
            visible: clockState.themeId === "custom"
            width: parent.width
            height: customCols.implicitHeight + units.gu(2.4)
            radius: units.gu(1.2)
            color: Helpers.STUDIO.surface
            border.width: 1
            border.color: Helpers.STUDIO.borderSubtle

            Column {
                id: customCols
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: units.gu(1.2)
                spacing: units.gu(1.4)

                ColorSwatches {
                    label: "Background"
                    value: clockState.customBgColor
                    onColorPicked: { clockState.activePresetId = ""; clockState.customBgColor = hex; }
                }
                ColorSwatches {
                    label: "Hour Digits"
                    value: clockState.customFgColor
                    onColorPicked: { clockState.activePresetId = ""; clockState.customFgColor = hex; }
                }
                ColorSwatches {
                    label: "Minute Digits"
                    value: clockState.customMinColor
                    onColorPicked: { clockState.activePresetId = ""; clockState.customMinColor = hex; }
                }
                ColorSwatches {
                    label: "Accent"
                    value: clockState.customAccentColor
                    onColorPicked: { clockState.activePresetId = ""; clockState.customAccentColor = hex; }
                }
            }
        }
    }

    // SUB-TAB 2: TYPOGRAPHY, SCALE, SURFACE & FINISH
    Column {
        width: parent.width
        spacing: units.gu(1.2)
        visible: styleTabRoot.subTab === "type"

        SettingSectionTitle { text: "Typography & Scale" }

        Label { text: "Font Family"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
        ChipSelector {
            items: Helpers.FONT_FAMILIES
            currentId: clockState.fontFamily
            onPicked: { clockState.activePresetId = ""; clockState.fontFamily = itemId; }
        }

        SettingSlider {
            labelText: "Clock Size Scale"
            valueText: Math.round(clockState.clockScale * 100) + "%"
            fromValue: 0.7
            toValue: 1.3
            stepValue: 0.05
            currentValue: clockState.clockScale
            onSliderMoved: { clockState.activePresetId = ""; clockState.clockScale = val; }
        }

        SettingSectionTitle { text: "Card & Surface Style" }

        ChipSelector {
            items: Helpers.SURFACE_STYLES
            currentId: clockState.surfaceStyle
            onPicked: { clockState.activePresetId = ""; clockState.surfaceStyle = itemId; }
        }

        SettingSectionTitle { text: "Typography Digit Finish" }

        ChipSelector {
            items: Helpers.DIGIT_FINISHES
            currentId: clockState.digitFinish
            onPicked: { clockState.activePresetId = ""; clockState.digitFinish = itemId; }
        }
    }

    // SUB-TAB 3: BACKDROP & PHOTO WALLPAPER
    Column {
        width: parent.width
        spacing: units.gu(1.2)
        visible: styleTabRoot.subTab === "backdrop"

        SettingSectionTitle { text: "Background Style" }

        ChipSelector {
            items: Helpers.BACKGROUNDS
            currentId: clockState.bgMode
            onPicked: { clockState.activePresetId = ""; clockState.bgMode = itemId; }
        }

        SettingToggle {
            titleText: "Animate Background Drift"
            subtitleText: "Slow breathing motion on mesh, horizon, and stars"
            checked: clockState.bgAnimate
            onToggled: clockState.bgAnimate = value
        }

        SettingSectionTitle { text: "Custom Photo Wallpaper" }

        Row {
            width: parent.width
            spacing: units.gu(1.0)

            StudioPillButton {
                height: units.gu(4.0)
                labelText: "Import Photo"
                emphasize: true
                onTriggered: styleTabRoot.openPhotoPickerRequested()
            }

            StudioPillButton {
                visible: clockState.customPhotoUrl !== ""
                height: units.gu(4.0)
                labelText: "Clear Photo"
                onTriggered: {
                    clockState.customPhotoUrl = "";
                    if (clockState.bgMode === "photo") clockState.bgMode = "rings";
                }
            }
        }

        Label {
            visible: clockState.customPhotoUrl === "" && clockState.bgMode !== "photo"
            width: parent.width
            wrapMode: Text.WordWrap
            fontSize: "x-small"
            color: Helpers.STUDIO.textSecondary
            text: "Import a photo or choose Custom Photo above to adjust photo blur and dimming."
        }

        Column {
            visible: clockState.customPhotoUrl !== "" || clockState.bgMode === "photo"
            width: parent.width
            spacing: units.gu(1.2)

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
    }
}
