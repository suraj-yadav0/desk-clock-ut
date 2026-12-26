import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: sliderRow
    property string labelText: ""
    property string valueText: ""
    property real fromValue: 0
    property real toValue: 1
    property real stepValue: 0.05
    property real currentValue: 0.5
    signal sliderMoved(real val)

    width: parent ? parent.width : units.gu(24)
    height: sliderCol.implicitHeight + units.gu(1.8)
    radius: units.gu(1.1)
    color: Helpers.STUDIO.surface
    border.width: 1
    border.color: Helpers.STUDIO.borderSubtle

    Column {
        id: sliderCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: units.gu(1.3)
        anchors.rightMargin: units.gu(1.3)
        spacing: units.gu(0.3)

        Row {
            width: parent.width

            Label {
                width: parent.width * 0.72
                text: sliderRow.labelText
                fontSize: "small"
                color: Helpers.STUDIO.textPrimary
                elide: Text.ElideRight
            }

            Label {
                width: parent.width * 0.28
                horizontalAlignment: Text.AlignRight
                text: sliderRow.valueText
                fontSize: "small"
                font.bold: true
                color: Helpers.STUDIO.accent
            }
        }

        Slider {
            id: sliderCtrl
            width: parent.width
            minimumValue: sliderRow.fromValue
            maximumValue: sliderRow.toValue
            value: sliderRow.currentValue
            live: true
            onValueChanged: {
                var snapped = sliderRow.stepValue > 0 ? Math.round(value / sliderRow.stepValue) * sliderRow.stepValue : value;
                snapped = Math.max(sliderRow.fromValue, Math.min(sliderRow.toValue, snapped));
                if (Math.abs(snapped - sliderRow.currentValue) > sliderRow.stepValue * 0.25) {
                    sliderRow.sliderMoved(snapped);
                }
            }
        }
    }

    Connections {
        target: sliderRow
        function onCurrentValueChanged() {
            if (!sliderCtrl.pressed && Math.abs(sliderCtrl.value - sliderRow.currentValue) > 0.001) {
                sliderCtrl.value = sliderRow.currentValue;
            }
        }
    }
}
