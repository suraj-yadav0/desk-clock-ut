import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Item {
    id: titleRoot
    property alias text: secLbl.text

    width: parent ? parent.width : units.gu(24)
    height: secLbl.implicitHeight + units.gu(1.0)

    Label {
        id: secLbl
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: units.gu(0.2)
        font.pixelSize: units.dp(14)
        font.bold: true
        color: Helpers.STUDIO.textPrimary
    }
}
