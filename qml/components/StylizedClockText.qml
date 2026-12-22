import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Item {
    id: textRoot
    property string text: ""
    property string finish: "solid"
    property color primaryColor: "#FFFFFF"
    property color secondaryColor: "#94A3B8"
    property string fontFamily: "Ubuntu Sans"
    property real pixelSize: 72
    property int fontWeight: Font.Bold
    property real letterSpacing: 0
    property real textOpacity: 1.0

    readonly property real strokePad: finish === "solid" ? 0 : Math.ceil(pixelSize * 0.12)
    implicitWidth: measureText.implicitWidth + strokePad
    implicitHeight: measureText.implicitHeight
    width: implicitWidth
    height: implicitHeight

    Text {
        id: measureText
        anchors.centerIn: parent
        text: textRoot.text
        font.family: textRoot.fontFamily
        font.pixelSize: textRoot.pixelSize
        font.weight: textRoot.fontWeight
        font.letterSpacing: textRoot.finish === "solid" ? textRoot.letterSpacing : 0
        color: textRoot.primaryColor
        opacity: textRoot.finish === "solid" ? textRoot.textOpacity : 0.0
    }

    Canvas {
        id: artCanvas
        anchors.fill: parent
        visible: textRoot.finish !== "solid"
        opacity: textRoot.textOpacity

        onVisibleChanged: if (visible) requestPaint()
        onWidthChanged: if (visible) requestPaint()
        onHeightChanged: if (visible) requestPaint()

        Connections {
            target: textRoot
            function onTextChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
            function onFinishChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
            function onPrimaryColorChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
            function onSecondaryColorChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
            function onFontFamilyChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
            function onPixelSizeChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
            function onFontWeightChanged() { if (artCanvas.visible) artCanvas.requestPaint(); }
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0 || textRoot.text === "") return;

            var weightCss = textRoot.fontWeight >= Font.DemiBold ? "bold" : "normal";
            ctx.font = weightCss + " " + Math.round(textRoot.pixelSize) + "px \"" + textRoot.fontFamily + "\"";
            ctx.textAlign = "center";
            ctx.textBaseline = "middle";

            var cx = width / 2;
            var cy = height / 2;

            if (textRoot.finish === "outline") {
                ctx.lineWidth = Math.max(1.8, textRoot.pixelSize * 0.028);
                ctx.strokeStyle = textRoot.primaryColor.toString();
                ctx.strokeText(textRoot.text, cx, cy);
                ctx.fillStyle = Helpers.rgbaCss(textRoot.secondaryColor.toString(), 0.08);
                ctx.fillText(textRoot.text, cx, cy);
            } else {
                var grad = ctx.createLinearGradient(0, height * 0.12, 0, height * 0.88);
                grad.addColorStop(0.0, textRoot.primaryColor.toString());
                grad.addColorStop(1.0, textRoot.secondaryColor.toString());
                ctx.fillStyle = grad;
                ctx.fillText(textRoot.text, cx, cy);
            }
        }
    }
}
