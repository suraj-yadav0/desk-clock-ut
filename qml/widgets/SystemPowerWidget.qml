import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: sysRoot
    property var clockState
    property var powerAndSensors

    readonly property var rows: [
        {
            label: "Display Wake Lock",
            value: clockState.shouldKeepAwake
                ? (clockState.autoReleaseMinutes > 0 ? "Active (" + Helpers.formatDuration(clockState.wakeRemainingSeconds) + ")" : "Active (Always On)")
                : (clockState.wakeLeaseExpired ? "Auto-released" : "Off")
        },
        {
            label: "Battery",
            value: powerAndSensors ? powerAndSensors.batteryStatusLabel : "Checking..."
        },
        {
            label: "Dimmer / Night",
            value: (clockState.isNightActive ? "Night Red  |  " : "") + Math.round(clockState.effectiveScrimOpacity * 100) + "% Dim"
        },
        {
            label: "Ambient Light",
            value: clockState.ambientAutoDim
                ? (clockState.ambientLux >= 0 ? Math.round(clockState.ambientLux) + " lux" : "Sensor waiting")
                : "Manual"
        },
        {
            label: "Hourly Chime",
            value: clockState.hourlyChimeEnabled
                ? (clockState.isQuietHoursActive ? "Quiet Hours" : clockState.chimeSound)
                : "Disabled"
        }
    ]

    Column {
        anchors.fill: parent
        spacing: units.gu(0.8)

        Repeater {
            model: sysRoot.rows.length
            Rectangle {
                property var rData: sysRoot.rows[index]
                width: parent.width
                height: Math.max(units.gu(3.6), (sysRoot.height - units.gu(3.2)) / sysRoot.rows.length)
                radius: units.gu(1)
                color: Helpers.rgba(clockState.effectiveFg, 0.06)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: units.gu(1.2)
                    anchors.rightMargin: units.gu(1.2)

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.45
                        text: rData.label
                        color: clockState.effectiveFg
                        opacity: 0.72
                        font.pixelSize: units.dp(13)
                        elide: Text.ElideRight
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.55
                        horizontalAlignment: Text.AlignRight
                        text: rData.value
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: units.dp(12)
                        font.bold: true
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
