import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Item {
    id: weatherWidget
    property var clockState
    property var weatherService

    readonly property var info: Helpers.wmoWeatherInfo(
        weatherService ? weatherService.weatherCode : 0,
        weatherService ? weatherService.isDay : true
    )

    Column {
        anchors.fill: parent
        spacing: Math.max(8, height * 0.04)

        // Header row
        Row {
            width: parent.width
            spacing: units.gu(1.2)

            Lomiri.Icon {
                width: Math.min(units.gu(6), Math.max(units.gu(3.6), weatherWidget.height * 0.18))
                height: width
                name: weatherWidget.info.icon
                color: clockState.effectiveAccent
                anchors.verticalCenter: parent.verticalCenter
            }

            Column {
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - units.gu(12)

                Text {
                    text: weatherService && weatherService.hasData ? weatherService.formatTemp(weatherService.temperatureC) : "--°"
                    color: clockState.effectiveFg
                    font.family: clockState.fontFamily
                    font.pixelSize: Math.max(units.dp(24), Math.min(units.dp(40), weatherWidget.height * 0.16))
                    font.bold: true
                }

                Text {
                    text: clockState.weatherCity + "  |  " + weatherWidget.info.label
                    color: clockState.effectiveFg
                    opacity: 0.78
                    elide: Text.ElideRight
                    width: parent.width
                    font.family: clockState.fontFamily
                    font.pixelSize: units.dp(14)
                }
            }

            MouseArea {
                width: units.gu(4.2)
                height: units.gu(4.2)
                anchors.verticalCenter: parent.verticalCenter
                enabled: !clockState.touchLocked
                onClicked: if (weatherService) weatherService.fetchWeather()

                Lomiri.Icon {
                    anchors.centerIn: parent
                    width: units.gu(2.2)
                    height: units.gu(2.2)
                    name: "view-refresh"
                    color: clockState.effectiveFg
                    opacity: weatherService && weatherService.loading ? 0.35 : 0.75
                }
            }
        }

        // Stats row
        Row {
            width: parent.width
            spacing: units.gu(1.5)
            visible: weatherService && weatherService.hasData

            Text {
                text: "H " + weatherService.formatTemp(weatherService.tempMaxC) + "  L " + weatherService.formatTemp(weatherService.tempMinC)
                color: clockState.effectiveMin
                font.family: clockState.fontFamily
                font.pixelSize: units.dp(13)
                font.weight: Font.DemiBold
            }

            Text {
                text: "Hum " + weatherService.humidity + "%  Wind " + Math.round(weatherService.windSpeedKmh) + " km/h"
                color: clockState.effectiveFg
                opacity: 0.68
                font.family: clockState.fontFamily
                font.pixelSize: units.dp(13)
            }
        }

        // Next 4h mini strip
        Row {
            width: parent.width
            spacing: units.gu(0.8)
            visible: weatherService && weatherService.hourlyPreview.length > 0

            Repeater {
                model: weatherService ? weatherService.hourlyPreview.length : 0
                Rectangle {
                    property var slot: weatherService.hourlyPreview[index]
                    property var slotInfo: Helpers.wmoWeatherInfo(slot.code, true)
                    width: (parent.width - units.gu(2.4)) / 4
                    height: Math.max(units.gu(7.5), weatherWidget.height * 0.28)
                    radius: units.gu(1.2)
                    color: Helpers.rgba(clockState.effectiveFg, 0.06)

                    Column {
                        anchors.centerIn: parent
                        spacing: units.gu(0.4)

                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: slot.timeLabel
                            color: clockState.effectiveFg
                            opacity: 0.65
                            font.pixelSize: units.dp(12)
                        }
                        Lomiri.Icon {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: units.gu(2.2)
                            height: units.gu(2.2)
                            name: slotInfo.icon
                            color: clockState.effectiveAccent
                        }
                        Text {
                            anchors.horizontalCenter: parent.horizontalCenter
                            text: weatherService.formatTemp(slot.tempC)
                            color: clockState.effectiveFg
                            font.pixelSize: units.dp(14)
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
        }
    }
}
