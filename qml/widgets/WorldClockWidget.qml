import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: worldRoot
    property var clockState

    Column {
        anchors.fill: parent
        spacing: units.gu(1)

        Repeater {
            model: clockState.worldCities.length
            Rectangle {
                property var cityInfo: Helpers.cityTimeInfo(clockState.worldCities[index], clockState.now, clockState.use24h)
                width: parent.width
                height: Math.max(units.gu(4.6), (worldRoot.height - (clockState.worldCities.length - 1) * units.gu(1)) / Math.max(1, clockState.worldCities.length))
                radius: units.gu(1.2)
                color: Helpers.rgba(clockState.effectiveFg, 0.06)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: units.gu(1.5)
                    anchors.rightMargin: units.gu(1.5)

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.54

                        Text {
                            text: cityInfo.label
                            color: clockState.effectiveFg
                            font.family: clockState.fontFamily
                            font.pixelSize: units.dp(15)
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            width: parent.width
                        }

                        Text {
                            text: cityInfo.dayRelation + "  (" + cityInfo.relOffset + ")"
                            color: clockState.effectiveFg
                            opacity: 0.6
                            font.pixelSize: units.dp(12)
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.46
                        horizontalAlignment: Text.AlignRight
                        text: cityInfo.timeText
                        color: cityInfo.isDaytime ? clockState.effectiveAccent : clockState.effectiveMin
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: units.dp(18)
                        font.bold: true
                    }
                }
            }
        }
    }
}
