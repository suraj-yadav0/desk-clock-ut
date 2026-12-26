import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: toggleRow
    property string titleText: ""
    property string subtitleText: ""
    property bool checked: false
    signal toggled(bool value)

    width: parent ? parent.width : units.gu(24)
    height: subtitleText !== "" ? units.gu(7.0) : units.gu(5.6)
    radius: units.gu(1.1)
    color: Helpers.STUDIO.surface
    border.width: 1
    border.color: Helpers.STUDIO.borderSubtle

    MouseArea {
        anchors.fill: parent
        onClicked: toggleRow.toggled(!toggleRow.checked)
    }

    Column {
        anchors.left: parent.left
        anchors.right: toggleSwitch.left
        anchors.leftMargin: units.gu(1.3)
        anchors.rightMargin: units.gu(1.0)
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Label {
            width: parent.width
            text: toggleRow.titleText
            fontSize: "small"
            font.weight: Font.DemiBold
            color: Helpers.STUDIO.textPrimary
            elide: Text.ElideRight
        }

        Label {
            visible: toggleRow.subtitleText !== ""
            width: parent.width
            text: toggleRow.subtitleText
            fontSize: "x-small"
            color: Helpers.STUDIO.textSecondary
            elide: Text.ElideRight
        }
    }

    Switch {
        id: toggleSwitch
        anchors.right: parent.right
        anchors.rightMargin: units.gu(1.2)
        anchors.verticalCenter: parent.verticalCenter
        checked: toggleRow.checked
        onClicked: toggleRow.toggled(checked)
    }

    Connections {
        target: toggleRow
        function onCheckedChanged() {
            if (toggleSwitch.checked !== toggleRow.checked) {
                toggleSwitch.checked = toggleRow.checked;
            }
        }
    }
}
