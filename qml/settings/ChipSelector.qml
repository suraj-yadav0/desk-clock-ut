import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Flow {
    id: chipFlow
    property var items: []
    property var currentId: ""
    property var selectedIds: null
    signal picked(var itemId)

    width: parent ? parent.width : units.gu(24)
    spacing: units.gu(0.8)

    Repeater {
        model: chipFlow.items.length
        Rectangle {
            property var entry: chipFlow.items[index]
            property bool sel: chipFlow.selectedIds ? (chipFlow.selectedIds.indexOf(entry.id) >= 0) : (entry.id === chipFlow.currentId)
            height: units.gu(3.4)
            width: chipLbl.implicitWidth + units.gu(2.4)
            radius: units.gu(0.9)
            color: sel ? Helpers.rgba(Helpers.STUDIO.accent, 0.16) : Helpers.STUDIO.chip
            border.width: sel ? 1.5 : 1
            border.color: sel ? Helpers.STUDIO.accent : Helpers.STUDIO.border

            Label {
                id: chipLbl
                anchors.centerIn: parent
                text: entry.name || entry.label
                color: sel ? Helpers.STUDIO.textPrimary : Helpers.STUDIO.textSecondary
                fontSize: "x-small"
                font.bold: sel
            }

            MouseArea {
                anchors.fill: parent
                onClicked: chipFlow.picked(entry.id)
            }
        }
    }
}
