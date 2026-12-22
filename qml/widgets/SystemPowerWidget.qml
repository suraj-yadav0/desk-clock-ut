import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: sysRoot
    property var clockState
    property var powerAndSensors
    property bool isNarrowRail: false
    property bool isShortRail: false

    readonly property var rows: [
        {
            label: "Wake Lock",
            value: clockState.shouldKeepAwake
                ? (clockState.autoReleaseMinutes > 0 ? "Active (" + Helpers.formatDuration(clockState.wakeRemainingSeconds) + ")" : "Active (AON)")
                : (clockState.wakeLeaseExpired ? "Auto-released" : "Off")
        },
        {
            label: "Battery",
            value: powerAndSensors
                ? (powerAndSensors.batteryAvailable
                    ? ((powerAndSensors.isCharging ? "Chg " : "") + powerAndSensors.batteryLevel + "%")
                    : (sysRoot.isNarrowRail ? "Desktop / AC" : "Unavailable (confined)"))
                : "Checking..."
        },
        {
            label: "Dimmer / Night",
            value: (clockState.isNightActive ? "Night  |  " : "") + Math.round(clockState.effectiveScrimOpacity * 100) + "% Dim"
        },
        {
            label: "Ambient Light",
            value: clockState.ambientAutoDim
                ? (clockState.ambientLux >= 0 ? Math.round(clockState.ambientLux) + " lux" : "Waiting")
                : "Manual"
        },
        {
            label: "Hourly Chime",
            value: clockState.hourlyChimeEnabled
                ? (clockState.isQuietHoursActive ? "Quiet" : clockState.chimeSound)
                : "Disabled"
        }
    ]
    readonly property bool useGrid: isShortRail && width >= units.gu(30)
    readonly property int rowCount: useGrid ? Math.ceil(rows.length / 2) : rows.length

    Grid {
        id: sysGrid
        anchors.fill: parent
        columns: sysRoot.useGrid ? 2 : 1
        spacing: sysRoot.isShortRail ? units.gu(0.4) : units.gu(0.6)

        Repeater {
            model: sysRoot.rows.length
            Rectangle {
                property var rData: sysRoot.rows[index]
                width: (sysGrid.width - (sysGrid.columns - 1) * sysGrid.spacing) / sysGrid.columns
                height: Math.max(units.gu(2.4), Math.floor((sysRoot.height - (sysRoot.rowCount - 1) * sysGrid.spacing) / sysRoot.rowCount))
                radius: units.gu(0.9)
                color: Helpers.rgba(clockState.effectiveFg, 0.06)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: units.gu(1.0)
                    anchors.rightMargin: units.gu(1.0)

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.45
                        text: rData.label
                        color: clockState.effectiveFg
                        opacity: 0.72
                        font.pixelSize: sysRoot.isNarrowRail ? units.dp(11.5) : units.dp(12.5)
                        elide: Text.ElideRight
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.55
                        horizontalAlignment: Text.AlignRight
                        text: rData.value
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: sysRoot.isNarrowRail ? units.dp(11) : units.dp(12)
                        font.bold: true
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
