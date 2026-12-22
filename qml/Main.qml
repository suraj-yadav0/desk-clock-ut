import QtQuick 2.15
import QtQuick.Window 2.15
import Lomiri.Components 1.3
import "components"
import "settings"

Window {
    id: appWindow
    visible: true
    visibility: Window.FullScreen
    color: "#000000"
    width: units.gu(100)
    height: units.gu(45)

    MainView {
        id: mainRoot
        objectName: "mainView"
        applicationName: "desk-clock.surajyadav"
        automaticOrientation: true
        backgroundColor: "#000000"
        anchors.fill: parent

    FontRegistry {
        id: appFonts
    }

    ClockState {
        id: appState
    }

    PowerAndSensors {
        id: appPower
        clockState: appState
    }

    WeatherService {
        id: appWeather
        clockState: appState
    }

    PageStack {
        id: pageStack
        anchors.fill: parent

        Component.onCompleted: {
            pageStack.push(deskViewComponent);
        }
    }

    Component {
        id: deskViewComponent
        DeskView {
            clockState: appState
            powerAndSensors: appPower
            weatherService: appWeather
            onOpenSettingsRequested: {
                pageStack.push(settingsComponent, { activeTab: initialTab });
            }
        }
    }

    Component {
        id: settingsComponent
        SettingsSheet {
            clockState: appState
            powerAndSensors: appPower
            weatherService: appWeather
            onOpenPhotoPickerRequested: {
                pageStack.push(photoPickerComponent);
            }
        }
    }

    Component {
        id: photoPickerComponent
        PhotoImportDialog {
            clockState: appState
        }
    }
    }
}
