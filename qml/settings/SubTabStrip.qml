import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: stripRoot
    property var items: []
    property string currentId: ""
    signal selected(string subId)

    width: parent ? parent.width : units.gu(24)
    height: units.gu(4.0)
    radius: units.gu(1.0)
    color: Helpers.STUDIO.surface
    border.width: 1
    border.color: Helpers.STUDIO.borderSubtle

    Row {
        anchors.fill: parent
        anchors.margins: units.gu(0.35)
        spacing: units.gu(0.35)

        Repeater {
            model: stripRoot.items.length
            Rectangle {
                property var entry: stripRoot.items[index]
                property bool active: stripRoot.currentId === entry.id
                width: (parent.width - Math.max(0, stripRoot.items.length - 1) * parent.spacing) / Math.max(1, stripRoot.items.length)
                height: parent.height
                radius: units.gu(0.75)
                color: active ? Helpers.STUDIO.surfaceElevated : "transparent"
                border.width: active ? 1 : 0
                border.color: Helpers.STUDIO.border

                Label {
                    anchors.centerIn: parent
                    width: parent.width - units.gu(1.0)
                    horizontalAlignment: Text.AlignHCenter
                    text: entry.name
                    fontSize: "x-small"
                    font.bold: active
                    color: active ? Helpers.STUDIO.textPrimary : Helpers.STUDIO.textSecondary
                    elide: Text.ElideRight
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: stripRoot.selected(entry.id)
                }
            }
        }
    }
}
