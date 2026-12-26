import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Column {
    id: deskTabRoot
    property var clockState
    property var powerAndSensors
    property string subTab: "night" // "night" | "screen" | "sound"
    property bool confirmingReset: false

    signal subTabRequested(string nextSubTab)

    width: parent ? parent.width : units.gu(36)
    spacing: units.gu(1.2)

    onSubTabChanged: confirmingReset = false
    onVisibleChanged: if (!visible) confirmingReset = false

    SubTabStrip {
        items: [
            { id: "night", name: "Night & Dim" },
            { id: "screen", name: "Screen & Stand" },
            { id: "sound", name: "Sound & Reset" }
        ]
        currentId: deskTabRoot.subTab
        onSelected: deskTabRoot.subTabRequested(subId)
    }

    // SUB-TAB 1: NIGHT MODE & DIMMING
    Column {
        width: parent.width
        spacing: units.gu(1.2)
        visible: deskTabRoot.subTab === "night"

        SettingSectionTitle { text: "Night Mode & Dimmer" }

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

        Label { text: "Tap-to-Peek Wake Duration"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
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
    }

    // SUB-TAB 2: ALWAYS-ON DISPLAY, ORIENTATION & SAFE AREA
    Column {
        width: parent.width
        spacing: units.gu(1.2)
        visible: deskTabRoot.subTab === "screen"

        SettingSectionTitle { text: "Always-On Display" }

        SettingToggle {
            titleText: "Keep Screen On (Wake Lock)"
            subtitleText: "Prevents Ubuntu Touch from sleeping while Desk Clock is open"
            checked: clockState.keepScreenOn
            onToggled: clockState.keepScreenOn = value
        }

        Column {
            visible: clockState.keepScreenOn
            width: parent.width
            spacing: units.gu(0.8)

            Label { text: "Auto-Release Battery Guard"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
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
        }

        SettingToggle {
            titleText: "Minute Pixel Drift"
            subtitleText: "Subtle 2px shift every minute for OLED/external monitors"
            checked: clockState.pixelShiftEnabled
            onToggled: clockState.pixelShiftEnabled = value
        }

        SettingSectionTitle { text: "Orientation & Display Fit" }

        Label { text: "Software Screen Rotation"; fontSize: "small"; color: Helpers.STUDIO.textSecondary }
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
    }

    // SUB-TAB 3: AUDIO, CHIMES & RESET
    Column {
        width: parent.width
        spacing: units.gu(1.2)
        visible: deskTabRoot.subTab === "sound"

        SettingSectionTitle { text: "Hourly Chimes & Timer Alerts" }

        SettingToggle {
            titleText: "Hourly Chime"
            subtitleText: "Play a subtle chime at the top of each hour"
            checked: clockState.hourlyChimeEnabled
            onToggled: clockState.hourlyChimeEnabled = value
        }

        Label { text: "Chime Sound"; fontSize: "small"; color: Helpers.STUDIO.textPrimary }
        Row {
            width: parent.width
            spacing: units.gu(0.8)
            ChipSelector {
                width: parent.width - testChimeBtn.width - parent.spacing
                items: [
                    { id: "marimba", name: "Marimba" },
                    { id: "bell", name: "Bell" },
                    { id: "timer", name: "Double Tone" }
                ]
                currentId: clockState.chimeSound
                onPicked: clockState.chimeSound = itemId
            }
            StudioPillButton {
                id: testChimeBtn
                height: units.gu(3.4)
                labelText: "Test"
                emphasize: true
                onTriggered: if (powerAndSensors) powerAndSensors.playSound(clockState.chimeSound)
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

        SettingSectionTitle { text: "Reset" }

        Rectangle {
            visible: !deskTabRoot.confirmingReset
            height: units.gu(4.2)
            width: resetBtnLbl.implicitWidth + units.gu(3.2)
            radius: units.gu(1.0)
            color: Helpers.rgba("#EF4444", 0.16)
            border.width: 1
            border.color: "#EF4444"

            Label {
                id: resetBtnLbl
                anchors.centerIn: parent
                text: "Reset Preferences to Defaults"
                fontSize: "small"
                font.bold: true
                color: "#FCA5A5"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: deskTabRoot.confirmingReset = true
            }
        }

        Rectangle {
            visible: deskTabRoot.confirmingReset
            width: parent.width
            height: resetConfirmCol.implicitHeight + units.gu(2.2)
            radius: units.gu(1.2)
            color: Helpers.rgba("#EF4444", 0.12)
            border.width: 1
            border.color: "#EF4444"

            Column {
                id: resetConfirmCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: units.gu(1.1)
                spacing: units.gu(1.0)

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    fontSize: "small"
                    color: Helpers.STUDIO.textPrimary
                    text: "Reset all watch faces, themes, widgets, and desk settings to defaults?"
                }

                Row {
                    spacing: units.gu(1.0)
                    Rectangle {
                        height: units.gu(3.8)
                        width: confirmResetLbl.implicitWidth + units.gu(2.4)
                        radius: units.gu(0.9)
                        color: "#DC2626"
                        Label {
                            id: confirmResetLbl
                            anchors.centerIn: parent
                            text: "Confirm Reset"
                            fontSize: "x-small"
                            font.bold: true
                            color: "#FFFFFF"
                        }
                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                clockState.resetDefaults();
                                deskTabRoot.confirmingReset = false;
                            }
                        }
                    }
                    StudioPillButton {
                        height: units.gu(3.8)
                        labelText: "Cancel"
                        onTriggered: deskTabRoot.confirmingReset = false
                    }
                }
            }
        }
    }
}
