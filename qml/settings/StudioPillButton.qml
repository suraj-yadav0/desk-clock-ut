import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: btnRoot
    property string labelText: ""
    property string iconName: ""
    property bool active: false
    property bool emphasize: false
    property bool iconOnly: labelText === ""
    signal triggered()

    height: units.gu(3.2)
    width: iconOnly
        ? height
        : (btnRow.implicitWidth + units.gu(1.8))
    radius: iconOnly ? height / 2 : units.gu(0.9)

    color: emphasize
        ? Helpers.STUDIO.accent
        : (active ? Helpers.rgba(Helpers.STUDIO.accent, 0.18) : Helpers.STUDIO.chip)
    border.width: emphasize ? 0 : 1
    border.color: active ? Helpers.STUDIO.accent : Helpers.STUDIO.border

    Row {
        id: btnRow
        anchors.centerIn: parent
        spacing: units.gu(0.45)

        Icon {
            visible: btnRoot.iconName !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: units.gu(1.55)
            height: units.gu(1.55)
            name: btnRoot.iconName
            color: btnRoot.emphasize
                ? "#090B10"
                : (btnRoot.active ? Helpers.STUDIO.accent : Helpers.STUDIO.textPrimary)
        }

        Label {
            visible: btnRoot.labelText !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: btnRoot.labelText
            fontSize: "x-small"
            font.bold: btnRoot.active || btnRoot.emphasize
            color: btnRoot.emphasize
                ? "#090B10"
                : (btnRoot.active ? Helpers.STUDIO.accent : Helpers.STUDIO.textPrimary)
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: btnRoot.triggered()
    }
}
