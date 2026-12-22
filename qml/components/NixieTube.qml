import QtQuick 2.15
import QtGraphicalEffects 1.0
import "../ClockHelpers.js" as Helpers

Item {
    id: tube
    property string digit: "0"
    property string glowColor: "#FF7A18"
    property string coreColor: "#FFD7A8"
    property bool showMesh: true
    property bool nightActive: false

    // Domed glass envelope
    Rectangle {
        id: glassEnvelope
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height * 0.86
        radius: width * 0.44
        color: Qt.rgba(0.06, 0.04, 0.03, 0.82)
        border.width: 1.5
        border.color: Helpers.rgba(tube.glowColor, 0.3)
        clip: true

        // Subtle warm filament backdrop glow
        Rectangle {
            anchors.centerIn: parent
            width: parent.width * 0.78
            height: parent.height * 0.68
            radius: width / 2
            color: Helpers.rgba(tube.glowColor, tube.nightActive ? 0.08 : 0.16)
        }

        // Wire mesh grid lines inside glass
        Canvas {
            anchors.fill: parent
            visible: tube.showMesh
            opacity: 0.22
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                ctx.strokeStyle = "#8B6F5C";
                ctx.lineWidth = 0.8;
                for (var y = 6; y < height; y += 7) {
                    ctx.beginPath();
                    ctx.moveTo(4, y);
                    ctx.lineTo(width - 4, y);
                    ctx.stroke();
                }
                for (var x = 6; x < width; x += 7) {
                    ctx.beginPath();
                    ctx.moveTo(x, 8);
                    ctx.lineTo(x, height - 6);
                    ctx.stroke();
                }
            }
        }

        // Unlit stacked cathode digit silhouette
        Text {
            anchors.centerIn: parent
            visible: tube.showMesh
            text: "8"
            color: "#5C4738"
            opacity: 0.22
            font.family: "Antonio"
            font.pixelSize: tube.height * 0.56
            font.weight: Font.Light
        }

        // Active glowing cathode filament
        Item {
            anchors.fill: parent
            Text {
                id: litDigit
                anchors.centerIn: parent
                text: tube.digit
                color: tube.coreColor
                font.family: "Antonio"
                font.pixelSize: tube.height * 0.58
                font.weight: Font.Normal
            }
            Glow {
                anchors.fill: litDigit
                source: litDigit
                radius: Math.max(8, Math.round(tube.width * 0.22))
                samples: 19
                spread: 0.45
                color: tube.glowColor
                opacity: tube.nightActive ? 0.45 : 0.92
            }
        }

        // Specular glass highlight
        Rectangle {
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.topMargin: parent.radius * 0.35
            anchors.bottomMargin: 8
            anchors.leftMargin: parent.width * 0.14
            width: Math.max(2, parent.width * 0.08)
            radius: width / 2
            color: Qt.rgba(1, 1, 1, 0.16)
        }
    }

    // Ceramic & brass tube socket pedestal
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width * 0.92
        height: parent.height * 0.16
        radius: 4
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#2A2521" }
            GradientStop { position: 0.4; color: "#191512" }
            GradientStop { position: 1.0; color: "#0D0B0A" }
        }
        border.width: 1
        border.color: Helpers.rgba(tube.glowColor, 0.28)
    }
}
