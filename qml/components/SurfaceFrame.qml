import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: frameRoot
    property var clockState
    property string styleOverride: ""
    property real cornerRadius: units.gu(2.4)

    readonly property string activeStyle: styleOverride !== "" ? styleOverride : (clockState ? clockState.surfaceStyle : "glass")
    readonly property string surfaceHex: clockState ? clockState.effectiveSurface : "#151922"
    readonly property string fgHex: clockState ? clockState.effectiveFg : "#FFFFFF"
    readonly property string accentHex: clockState ? clockState.effectiveAccent : "#38BDF8"
    readonly property bool isLight: clockState ? clockState.effectiveLightTheme : false

    radius: cornerRadius
    color: {
        if (activeStyle === "minimal") return "transparent";
        if (activeStyle === "outline") return Helpers.rgba(surfaceHex, 0.14);
        if (activeStyle === "matte") return Helpers.rgba(surfaceHex, isLight ? 0.96 : 0.94);
        return Helpers.rgba(surfaceHex, isLight ? 0.84 : 0.72);
    }
    border.width: activeStyle === "minimal" ? 0 : (activeStyle === "outline" ? 1.5 : 1)
    border.color: {
        if (activeStyle === "minimal") return "transparent";
        if (activeStyle === "outline") return Helpers.rgba(accentHex, 0.55);
        if (activeStyle === "matte") return Helpers.rgba(fgHex, isLight ? 0.16 : 0.12);
        return Helpers.rgba(fgHex, isLight ? 0.18 : 0.2);
    }

    // Subtle top specular highlight for glass mode
    Rectangle {
        visible: frameRoot.activeStyle === "glass"
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, frameRoot.radius - 1)
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, frameRoot.isLight ? 0.24 : 0.12) }
            GradientStop { position: 0.45; color: Qt.rgba(1, 1, 1, 0.01) }
            GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, frameRoot.isLight ? 0.04 : 0.18) }
        }
    }
}
