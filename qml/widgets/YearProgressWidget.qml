import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: progRoot
    property var clockState

    readonly property var parts: clockState.clockParts
    readonly property var rows: [
        { label: "Today", frac: parts.dayProgress },
        { label: "Week " + parts.weekNum, frac: parts.weekProgress },
        { label: "Month", frac: parts.monthProgress },
        { label: "Day " + parts.dayOfYear + "/" + parts.totalYearDays, frac: parts.yearProgress }
    ]

    Column {
        anchors.fill: parent
        spacing: Math.max(units.gu(1), (height - units.gu(16)) / 4)

        Repeater {
            model: progRoot.rows.length
            Column {
                property var rowData: progRoot.rows[index]
                width: parent.width
                spacing: units.gu(0.5)

                Row {
                    width: parent.width

                    Text {
                        width: parent.width * 0.7
                        text: rowData.label
                        color: clockState.effectiveFg
                        opacity: 0.85
                        font.family: clockState.fontFamily
                        font.pixelSize: units.dp(13)
                        font.weight: Font.DemiBold
                    }

                    Text {
                        width: parent.width * 0.3
                        horizontalAlignment: Text.AlignRight
                        text: Math.round(rowData.frac * 100) + "%"
                        color: clockState.effectiveAccent
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: units.dp(13)
                        font.bold: true
                    }
                }

                Rectangle {
                    width: parent.width
                    height: units.gu(1)
                    radius: height / 2
                    color: Helpers.rgba(clockState.effectiveFg, 0.12)

                    Rectangle {
                        height: parent.height
                        radius: parent.radius
                        width: Math.max(units.gu(0.8), parent.width * Math.min(1.0, Math.max(0.0, rowData.frac)))
                        color: index === 0 ? clockState.effectiveAccent : clockState.effectiveMin
                    }
                }
            }
        }
    }
}
