import QtQuick 2.15
import "../components"
import "../ClockHelpers.js" as Helpers

Item {
    id: nixieRoot
    property var clockState
    property var weatherService: null
    property var powerAndSensors: null
    property bool compactMode: false

    readonly property var parts: clockState.clockParts
    readonly property string h0: parts.hourStr.length === 2 ? parts.hourStr.charAt(0) : " "
    readonly property string h1: parts.hourStr.length === 2 ? parts.hourStr.charAt(1) : parts.hourStr.charAt(0)
    readonly property string m0: parts.minStr.charAt(0)
    readonly property string m1: parts.minStr.charAt(1)
    readonly property string s0: parts.secStr.charAt(0)
    readonly property string s1: parts.secStr.charAt(1)

    readonly property string tubeGlowColor: {
        if (clockState.isNightActive) return "#FF3B30";
        if (clockState.nixieTint === "violet") return "#C084FC";
        if (clockState.nixieTint === "ruby") return "#FB7185";
        if (clockState.nixieTint === "cyan") return "#22D3EE";
        return "#FF7A18";
    }
    readonly property string tubeCoreColor: {
        if (clockState.isNightActive) return "#FF9B94";
        if (clockState.nixieTint === "violet") return "#F5D0FE";
        if (clockState.nixieTint === "ruby") return "#FFE4E6";
        if (clockState.nixieTint === "cyan") return "#ECFEFF";
        return "#FFD7A8";
    }

    readonly property real tubeW: Math.min(
        width * (clockState.showSeconds ? (compactMode ? 0.135 : 0.145) : (compactMode ? 0.185 : 0.20)),
        height * (compactMode ? 0.30 : 0.34)
    ) * clockState.clockScale
    readonly property real tubeH: tubeW * 1.85

    Column {
        anchors.centerIn: parent
        spacing: Math.max(compactMode ? 6 : 10, nixieRoot.height * (compactMode ? 0.028 : 0.04))
        transformOrigin: Item.Center
        scale: Math.min(1.0, (nixieRoot.width * 0.94) / Math.max(1, implicitWidth), (nixieRoot.height * 0.92) / Math.max(1, implicitHeight))

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.max(6, nixieRoot.tubeW * 0.14)

            NixieTube {
                width: nixieRoot.tubeW; height: nixieRoot.tubeH
                digit: nixieRoot.h0; glowColor: nixieRoot.tubeGlowColor; coreColor: nixieRoot.tubeCoreColor
                showMesh: clockState.nixieShowMesh; nightActive: clockState.isNightActive
            }
            NixieTube {
                width: nixieRoot.tubeW; height: nixieRoot.tubeH
                digit: nixieRoot.h1; glowColor: nixieRoot.tubeGlowColor; coreColor: nixieRoot.tubeCoreColor
                showMesh: clockState.nixieShowMesh; nightActive: clockState.isNightActive
            }

            // Neon colon indicator lamps
            Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: nixieRoot.tubeH * 0.22
                Repeater {
                    model: 2
                    Rectangle {
                        width: Math.max(7, nixieRoot.tubeW * 0.14)
                        height: width
                        radius: width / 2
                        color: (!clockState.blinkColon || parts.seconds % 2 === 0) ? nixieRoot.tubeGlowColor : "#2A1F18"
                        border.width: 1
                        border.color: Helpers.rgba(nixieRoot.tubeCoreColor, 0.45)
                    }
                }
            }

            NixieTube {
                width: nixieRoot.tubeW; height: nixieRoot.tubeH
                digit: nixieRoot.m0; glowColor: nixieRoot.tubeGlowColor; coreColor: nixieRoot.tubeCoreColor
                showMesh: clockState.nixieShowMesh; nightActive: clockState.isNightActive
            }
            NixieTube {
                width: nixieRoot.tubeW; height: nixieRoot.tubeH
                digit: nixieRoot.m1; glowColor: nixieRoot.tubeGlowColor; coreColor: nixieRoot.tubeCoreColor
                showMesh: clockState.nixieShowMesh; nightActive: clockState.isNightActive
            }

            Row {
                visible: clockState.showSeconds
                anchors.bottom: parent.bottom
                spacing: Math.max(4, nixieRoot.tubeW * 0.1)
                NixieTube {
                    width: nixieRoot.tubeW * 0.72; height: nixieRoot.tubeH * 0.72
                    digit: nixieRoot.s0; glowColor: nixieRoot.tubeGlowColor; coreColor: nixieRoot.tubeCoreColor
                    showMesh: clockState.nixieShowMesh; nightActive: clockState.isNightActive
                }
                NixieTube {
                    width: nixieRoot.tubeW * 0.72; height: nixieRoot.tubeH * 0.72
                    digit: nixieRoot.s1; glowColor: nixieRoot.tubeGlowColor; coreColor: nixieRoot.tubeCoreColor
                    showMesh: clockState.nixieShowMesh; nightActive: clockState.isNightActive
                }
            }
        }

        // Desk slate nameplate plinth
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: plaqueText.implicitWidth + units.gu(4)
            height: plaqueText.implicitHeight + units.gu(1.4)
            radius: units.gu(0.9)
            color: "#16110D"
            border.width: 1
            border.color: Helpers.rgba(nixieRoot.tubeGlowColor, 0.35)

            Text {
                id: plaqueText
                anchors.centerIn: parent
                text: (clockState.use24h ? "" : parts.ampm + "  |  ") + parts.dateText.toUpperCase()
                color: nixieRoot.tubeCoreColor
                opacity: 0.86
                font.family: "Ubuntu Mono"
                font.pixelSize: Math.max(units.dp(12), Math.min(units.dp(18), nixieRoot.height * 0.044))
                font.bold: true
                font.letterSpacing: 1.4
            }
        }
    }
}
