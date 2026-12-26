import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: stepperRoot
    property string label: ""
    property int minutesValue: 1320
    property int stepMinutes: 30
    signal updated(int newMinutes)

    width: parent ? parent.width : units.gu(24)
    height: units.gu(5.6)
    radius: units.gu(1.1)
    color: Helpers.STUDIO.surface
    border.width: 1
    border.color: Helpers.STUDIO.borderSubtle

    Row {
        anchors.fill: parent
        anchors.leftMargin: units.gu(1.3)
        anchors.rightMargin: units.gu(1.1)
        spacing: units.gu(0.8)

        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - units.gu(16.5))
            text: stepperRoot.label
            fontSize: "small"
            color: Helpers.STUDIO.textPrimary
            elide: Text.ElideRight
        }

        StudioPillButton {
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(3.8)
            height: units.gu(3.4)
            labelText: "-"
            onTriggered: stepperRoot.updated((stepperRoot.minutesValue - stepperRoot.stepMinutes + 1440) % 1440)
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(6.4)
            horizontalAlignment: Text.AlignHCenter
            text: Helpers.formatMinutesOfDay(stepperRoot.minutesValue)
            font.family: "Ubuntu Mono"
            font.bold: true
            color: Helpers.STUDIO.textPrimary
        }

        StudioPillButton {
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(3.8)
            height: units.gu(3.4)
            labelText: "+"
            onTriggered: stepperRoot.updated((stepperRoot.minutesValue + stepperRoot.stepMinutes) % 1440)
        }
    }
}
