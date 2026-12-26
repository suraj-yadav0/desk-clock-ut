import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Column {
    id: swatchRoot
    property string label: ""
    property string value: "#FFFFFF"
    signal colorPicked(string hex)

    readonly property var palette: [
        "#000000", "#0B1017", "#111827", "#F4EFE6",
        "#FFFFFF", "#CBD5E1", "#FFB347", "#FF9F1C",
        "#FF453A", "#FB7185", "#38F5D4", "#38BDF8",
        "#60A5FA", "#34D399", "#A78BFA", "#A3E635"
    ]

    width: parent ? parent.width : units.gu(36)
    spacing: units.gu(1)

    Row {
        width: parent.width
        spacing: units.gu(1.2)

        Rectangle {
            width: units.gu(3)
            height: units.gu(3)
            radius: units.gu(0.8)
            anchors.verticalCenter: parent.verticalCenter
            color: Helpers.isValidHexColor(swatchRoot.value) ? swatchRoot.value : "#000000"
            border.width: 1
            border.color: "#64748B"
        }

        Lomiri.Label {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - units.gu(17)
            text: swatchRoot.label
            fontSize: "small"
            color: Helpers.STUDIO.textPrimary
        }

        Lomiri.TextField {
            id: hexField
            width: units.gu(11.5)
            text: swatchRoot.value
            maximumLength: 7
            font.family: "Ubuntu Mono"
            onAccepted: {
                if (Helpers.isValidHexColor(text)) swatchRoot.colorPicked(text.toUpperCase());
            }
            onTextChanged: {
                if (Helpers.isValidHexColor(text) && text.toUpperCase() !== swatchRoot.value.toUpperCase()) {
                    swatchRoot.colorPicked(text.toUpperCase());
                }
            }
            Connections {
                target: swatchRoot
                function onValueChanged() {
                    if (hexField.text.toUpperCase() !== swatchRoot.value.toUpperCase()) {
                        hexField.text = swatchRoot.value;
                    }
                }
            }
        }
    }

    Flow {
        width: parent.width
        spacing: units.gu(1)

        Repeater {
            model: swatchRoot.palette.length
            Rectangle {
                property string swatchHex: swatchRoot.palette[index]
                property bool selected: swatchRoot.value.toUpperCase() === swatchHex.toUpperCase()
                width: units.gu(3.8)
                height: units.gu(3.8)
                radius: width / 2
                color: swatchHex
                border.width: selected ? 3 : 1
                border.color: selected ? "#38BDF8" : "#475569"

                MouseArea {
                    anchors.fill: parent
                    onClicked: swatchRoot.colorPicked(swatchHex)
                }
            }
        }
    }
}
