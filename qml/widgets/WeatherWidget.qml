import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Item {
    id: weatherWidget
    property var clockState
    property var weatherService
    property bool isNarrowRail: false
    property bool isShortRail: false

    readonly property var info: Helpers.wmoWeatherInfo(
        weatherService ? weatherService.weatherCode : 0,
        weatherService ? weatherService.isDay : true
    )

    Column {
        anchors.fill: parent
        spacing: Math.max(6, height * 0.035)

        // Header row
        Row {
            width: parent.width
            spacing: units.gu(1.0)

            Lomiri.Icon {
                id: wxIcon
                width: weatherWidget.isNarrowRail
                    ? Math.min(units.gu(3.8), Math.max(units.gu(2.8), weatherWidget.height * 0.13))
                    : Math.min(units.gu(5.4), Math.max(units.gu(3.2), weatherWidget.height * 0.16))
                height: width
                name: weatherWidget.info.icon
                color: clockState.effectiveAccent
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - wxIcon.width - refreshBtn.width - parent.spacing * 2)

                Text {
                    text: weatherService && weatherService.hasData ? weatherService.formatTemp(weatherService.temperatureC) : "--°"
                    color: clockState.effectiveFg
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(units.dp(22), Math.min(units.dp(36), weatherWidget.height * 0.15))
                    font.bold: true
                }

                Text {
                    text: clockState.weatherCity + "  |  " + weatherWidget.info.label
                    color: clockState.effectiveFg
                    opacity: 0.78
                    elide: Text.ElideRight
                    width: parent.width
                    font.family: clockState.fontFamily
                    font.pixelSize: weatherWidget.isNarrowRail ? units.dp(12) : units.dp(14)
                }
            }

            MouseArea {
                id: refreshBtn
                width: units.gu(3.6)
                height: units.gu(3.6)
                anchors.verticalCenter: parent.verticalCenter
                enabled: !clockState.touchLocked
                onClicked: if (weatherService) weatherService.fetchWeather()

                Lomiri.Icon {
                    anchors.centerIn: parent
                    width: units.gu(2.0)
                    height: units.gu(2.0)
                    name: "view-refresh"
                    color: clockState.effectiveFg
                    opacity: weatherService && weatherService.loading ? 0.35 : 0.75
                }
            }
        }

        // Stats flow
        Flow {
            width: parent.width
            spacing: units.gu(1.0)
            visible: weatherService && weatherService.hasData

            Text {
                text: "H " + weatherService.formatTemp(weatherService.tempMaxC) + "  L " + weatherService.formatTemp(weatherService.tempMinC)
                color: clockState.effectiveMin
                font.family: clockState.fontFamily
                font.pixelSize: units.dp(12.5)
                font.weight: Font.DemiBold
            }

            Text {
                text: "Hum " + weatherService.humidity + "%  Wind " + Math.round(weatherService.windSpeedKmh) + " km/h"
                color: clockState.effectiveFg
                opacity: 0.68
                font.family: clockState.fontFamily
                font.pixelSize: units.dp(12.5)
            }
        }

        // Next 4h adaptive grid (2x2 in narrow landscape rail, 4-across in wide/portrait strip)
        Grid {
            id: hourlyGrid
            width: parent.width
            columns: (weatherWidget.isNarrowRail || weatherWidget.width < units.gu(30)) ? 2 : 4
            spacing: units.gu(0.6)
            visible: weatherService && weatherService.hourlyPreview.length > 0

            Repeater {
                model: weatherService ? weatherService.hourlyPreview.length : 0
                Rectangle {
                    property var slot: weatherService.hourlyPreview[index]
                    property var slotInfo: Helpers.wmoWeatherInfo(slot.code, true)
                    width: (hourlyGrid.width - (hourlyGrid.columns - 1) * hourlyGrid.spacing) / hourlyGrid.columns
                    height: hourlyGrid.columns === 2
                        ? Math.max(units.gu(5.6), Math.min(units.gu(8.5), weatherWidget.height * 0.22))
                        : Math.max(units.gu(6.2), weatherWidget.height * 0.28)
                    radius: units.gu(1.0)
                    color: Helpers.rgba(clockState.effectiveFg, 0.06)

                    Column {
                        anchors.centerIn: parent
                        spacing: units.gu(0.25)

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: slot.timeLabel
                            color: clockState.effectiveFg
                            opacity: 0.65
                            font.pixelSize: units.dp(11)
                        }
                        Lomiri.Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: units.gu(1.9)
                            height: units.gu(1.9)
                            name: slotInfo.icon
                            color: clockState.effectiveAccent
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: weatherService.formatTemp(slot.tempC)
                            color: clockState.effectiveFg
                            font.pixelSize: units.dp(13)
                            font.bold: true
                        }
                    }
                }
            }
        }

        Text {
            visible: weatherService && weatherService.errorText !== ""
            text: weatherService ? weatherService.errorText : ""
            color: clockState.effectiveAccent
            font.pixelSize: units.dp(12)
            opacity: 0.85
            width: parent.width
            elide: Text.ElideRight
        }
    }
}
