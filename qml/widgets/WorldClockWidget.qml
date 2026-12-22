import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: worldRoot
    property var clockState
    property bool isNarrowRail: false
    property bool isShortRail: false

    readonly property bool useGrid: isShortRail && width >= units.gu(30) && clockState.worldCities.length > 1
    readonly property int rowCount: useGrid ? Math.ceil(clockState.worldCities.length / 2) : Math.max(1, clockState.worldCities.length)

    Grid {
        id: cityGrid
        anchors.fill: parent
        columns: worldRoot.useGrid ? 2 : 1
        spacing: units.gu(0.7)

        Repeater {
            model: clockState.worldCities.length
            Rectangle {
                property var cityInfo: Helpers.cityTimeInfo(clockState.worldCities[index], clockState.now, clockState.use24h)
                width: (cityGrid.width - (cityGrid.columns - 1) * cityGrid.spacing) / cityGrid.columns
                height: Math.max(units.gu(4.2), (worldRoot.height - (worldRoot.rowCount - 1) * cityGrid.spacing) / worldRoot.rowCount)
                radius: units.gu(1.1)
                color: Helpers.rgba(clockState.effectiveFg, 0.06)

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: worldRoot.isNarrowRail ? units.gu(1.0) : units.gu(1.3)
                    anchors.rightMargin: worldRoot.isNarrowRail ? units.gu(1.0) : units.gu(1.3)

                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.54

                        Text {
                            text: cityInfo.label
                            color: clockState.effectiveFg
                            font.family: clockState.fontFamily
                            font.pixelSize: worldRoot.isNarrowRail ? units.dp(13.5) : units.dp(14.5)
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            width: parent.width
                        }

                        Text {
                            text: worldRoot.useGrid ? cityInfo.relOffset : (cityInfo.dayRelation + " (" + cityInfo.relOffset + ")")
                            color: clockState.effectiveFg
                            opacity: 0.6
                            font.pixelSize: units.dp(11)
                            elide: Text.ElideRight
                            width: parent.width
                        }
                    }

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width * 0.46
                        horizontalAlignment: Text.AlignRight
                        text: cityInfo.timeText
                        color: cityInfo.isDaytime ? clockState.effectiveAccent : clockState.effectiveMin
                        font.family: "Ubuntu Sans Mono"
                        font.pixelSize: worldRoot.isNarrowRail ? units.dp(15.5) : units.dp(17)
                        font.bold: true
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }
}
