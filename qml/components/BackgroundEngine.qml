import QtQuick 2.15
import QtGraphicalEffects 1.0
import "../ClockHelpers.js" as Helpers

Item {
    id: bgRoot
    property var clockState
    property real breathPhase: 0

    readonly property string mode: clockState ? clockState.bgMode : "rings"
    readonly property string bgColor: clockState ? clockState.effectiveBg : "#000000"
    readonly property string accentColor: clockState ? clockState.effectiveAccent : "#FFB347"
    readonly property string minColor: clockState ? clockState.effectiveMin : "#94A3B8"
    readonly property bool animateBg: clockState ? (clockState.bgAnimate && !clockState.isNightActive && Qt.application.active) : false

    Rectangle {
        anchors.fill: parent
        color: bgRoot.bgColor
    }

    NumberAnimation on breathPhase {
        from: 0
        to: Math.PI * 2
        duration: 18000
        loops: Animation.Infinite
        running: bgRoot.animateBg && (bgRoot.mode === "mesh" || bgRoot.mode === "horizon" || bgRoot.mode === "starfield" || bgRoot.mode === "aurora")
    }

    // Custom photo background (active when bgMode === "photo" or Wallpaper face with photo)
    Item {
        id: photoLayer
        anchors.fill: parent
        visible: !!clockState && clockState.customPhotoUrl !== "" && (bgRoot.mode === "photo" || clockState.faceId === "wallpaper")

        Image {
            id: bgImage
            anchors.fill: parent
            source: clockState ? clockState.customPhotoUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            smooth: true
            visible: clockState && clockState.bgBlur <= 0.02
        }

        FastBlur {
            anchors.fill: parent
            source: bgImage
            radius: clockState ? Math.round(clockState.bgBlur * 72) : 0
            visible: clockState && clockState.bgBlur > 0.02 && bgImage.status === Image.Ready
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: clockState ? (0.15 + clockState.bgDim * 0.72) : 0.45
        }
    }

    // Ambient Mesh Gradient
    Item {
        anchors.fill: parent
        visible: bgRoot.mode === "mesh" && !photoLayer.visible
        opacity: clockState && clockState.isNightActive ? 0.25 : 0.9

        Rectangle {
            width: parent.width * 0.85
            height: width
            radius: width / 2
            x: parent.width * 0.08 + Math.sin(bgRoot.breathPhase) * parent.width * 0.05
            y: parent.height * 0.05 + Math.cos(bgRoot.breathPhase) * parent.height * 0.04
            gradient: Gradient {
                GradientStop { position: 0.0; color: Helpers.rgba(bgRoot.accentColor, 0.26) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }

        Rectangle {
            width: parent.width * 0.9
            height: width
            radius: width / 2
            x: parent.width * 0.22 - Math.cos(bgRoot.breathPhase) * parent.width * 0.06
            y: parent.height * 0.35 + Math.sin(bgRoot.breathPhase) * parent.height * 0.05
            gradient: Gradient {
                GradientStop { position: 0.0; color: Helpers.rgba(bgRoot.minColor, 0.18) }
                GradientStop { position: 1.0; color: "transparent" }
            }
        }
    }

    // Concentric Geometric Rings
    Canvas {
        id: ringsCanvas
        anchors.fill: parent
        visible: bgRoot.mode === "rings" && !photoLayer.visible
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: bgRoot
            function onAccentColorChanged() { ringsCanvas.requestPaint(); }
            function onBgColorChanged() { ringsCanvas.requestPaint(); }
        }
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var cx = width * 0.36;
            var cy = height * 0.5;
            var maxR = Math.max(width, height) * 0.85;
            for (var i = 1; i <= 5; i++) {
                var r = maxR * (i / 5.5);
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.strokeStyle = Helpers.rgbaCss(bgRoot.accentColor, (0.12 - i * 0.018).toFixed(3));
                ctx.lineWidth = i === 2 ? 2 : 1;
                ctx.stroke();
            }
        }
    }

    // Horizon Glow
    Rectangle {
        anchors.fill: parent
        visible: bgRoot.mode === "horizon" && !photoLayer.visible
        gradient: Gradient {
            GradientStop { position: 0.0; color: bgRoot.bgColor }
            GradientStop { position: 0.55; color: bgRoot.bgColor }
            GradientStop { position: 1.0; color: Helpers.rgba(bgRoot.accentColor, 0.25 + 0.06 * Math.sin(bgRoot.breathPhase)) }
        }
    }

    // Subtle Starfield
    Canvas {
        id: starCanvas
        anchors.fill: parent
        visible: bgRoot.mode === "starfield" && !photoLayer.visible
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: bgRoot
            function onBreathPhaseChanged() {
                if (starCanvas.visible) starCanvas.requestPaint();
            }
        }
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            var fgHex = clockState ? clockState.effectiveFg : "#FFFFFF";
            var acHex = bgRoot.accentColor;
            var count = 54;
            for (var i = 0; i < count; i++) {
                // Deterministic pseudo-random layout
                var sx = ((Math.sin(i * 12.9898) * 43758.5453) % 1 + 1) % 1;
                var sy = ((Math.sin(i * 78.233) * 29431.132) % 1 + 1) % 1;
                var drift = bgRoot.animateBg ? Math.sin(bgRoot.breathPhase + i) * 4 : 0;
                var px = sx * width + drift;
                var py = sy * height;
                var r = (i % 5 === 0) ? 2.1 : 1.1;
                var alpha = 0.14 + 0.22 * (0.5 + 0.5 * Math.sin(bgRoot.breathPhase * 2 + i * 1.7));
                var colHex = (i % 7 === 0) ? acHex : fgHex;
                ctx.fillStyle = Helpers.rgbaCss(colHex, alpha.toFixed(2));
                ctx.beginPath();
                ctx.arc(px, py, r, 0, Math.PI * 2);
                ctx.fill();
            }
        }
    }

    // Aurora Ribbons
    Canvas {
        id: auroraCanvas
        anchors.fill: parent
        visible: bgRoot.mode === "aurora" && !photoLayer.visible
        opacity: clockState && clockState.isNightActive ? 0.22 : 0.9
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: bgRoot
            function onBreathPhaseChanged() { if (auroraCanvas.visible) auroraCanvas.requestPaint(); }
            function onAccentColorChanged() { if (auroraCanvas.visible) auroraCanvas.requestPaint(); }
            function onMinColorChanged() { if (auroraCanvas.visible) auroraCanvas.requestPaint(); }
        }
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0) return;
            var cols = [bgRoot.accentColor, bgRoot.minColor, bgRoot.accentColor];
            for (var b = 0; b < 3; b++) {
                ctx.beginPath();
                var baseY = height * (0.34 + b * 0.16);
                ctx.moveTo(0, height);
                for (var x = 0; x <= width; x += Math.max(16, Math.floor(width / 28))) {
                    var norm = x / width;
                    var wave = Math.sin(norm * 4.5 + bgRoot.breathPhase + b * 1.4) * height * 0.08
                             + Math.cos(norm * 2.2 - bgRoot.breathPhase * 0.7 + b) * height * 0.05;
                    ctx.lineTo(x, baseY + wave);
                }
                ctx.lineTo(width, height);
                ctx.closePath();
                var grad = ctx.createLinearGradient(0, baseY - height * 0.12, 0, height);
                grad.addColorStop(0.0, Helpers.rgbaCss(cols[b], 0.16 - b * 0.03));
                grad.addColorStop(0.55, Helpers.rgbaCss(cols[b], 0.05));
                grad.addColorStop(1.0, "rgba(0,0,0,0)");
                ctx.fillStyle = grad;
                ctx.fill();
            }
        }
    }

    // Perspective Synth / Blueprint Grid
    Canvas {
        id: gridCanvas
        anchors.fill: parent
        visible: bgRoot.mode === "grid" && !photoLayer.visible
        opacity: clockState && clockState.isNightActive ? 0.25 : 0.85
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: bgRoot
            function onAccentColorChanged() { if (gridCanvas.visible) gridCanvas.requestPaint(); }
            function onBgColorChanged() { if (gridCanvas.visible) gridCanvas.requestPaint(); }
        }
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0) return;
            var horizonY = height * 0.46;
            var cx = width * 0.5;
            ctx.strokeStyle = Helpers.rgbaCss(bgRoot.accentColor, 0.2);
            ctx.lineWidth = 1;

            // Perspective vertical rays from horizon
            for (var i = -10; i <= 10; i++) {
                ctx.beginPath();
                ctx.moveTo(cx + i * (width * 0.045), horizonY);
                ctx.lineTo(cx + i * (width * 0.24), height);
                ctx.stroke();
            }
            // Perspective horizontal lines
            for (var r = 0; r < 10; r++) {
                var t = Math.pow(r / 9.0, 1.85);
                var y = horizonY + t * (height - horizonY);
                ctx.beginPath();
                ctx.moveTo(0, y);
                ctx.lineTo(width, y);
                ctx.strokeStyle = Helpers.rgbaCss(bgRoot.accentColor, (0.06 + t * 0.2).toFixed(2));
                ctx.stroke();
            }
            // Subtle upper technical grid
            ctx.strokeStyle = Helpers.rgbaCss(bgRoot.minColor, 0.06);
            var step = Math.max(24, Math.round(width / 16));
            for (var gx = 0; gx < width; gx += step) {
                ctx.beginPath();
                ctx.moveTo(gx, 0);
                ctx.lineTo(gx, horizonY);
                ctx.stroke();
            }
            for (var gy = 0; gy < horizonY; gy += step) {
                ctx.beginPath();
                ctx.moveTo(0, gy);
                ctx.lineTo(width, gy);
                ctx.stroke();
            }
        }
    }

    // Procedural Topographic Contours
    Canvas {
        id: topoCanvas
        anchors.fill: parent
        visible: bgRoot.mode === "topo" && !photoLayer.visible
        opacity: clockState && clockState.isNightActive ? 0.22 : 0.9
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()
        Connections {
            target: bgRoot
            function onAccentColorChanged() { if (topoCanvas.visible) topoCanvas.requestPaint(); }
            function onMinColorChanged() { if (topoCanvas.visible) topoCanvas.requestPaint(); }
        }
        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0) return;
            var centers = [
                { x: width * 0.24, y: height * 0.36, scale: Math.max(width, height) * 0.42 },
                { x: width * 0.78, y: height * 0.68, scale: Math.max(width, height) * 0.38 }
            ];
            for (var c = 0; c < centers.length; c++) {
                var center = centers[c];
                for (var ring = 1; ring <= 8; ring++) {
                    ctx.beginPath();
                    var baseR = (center.scale * ring) / 8.0;
                    for (var a = 0; a <= 72; a++) {
                        var ang = (a / 72.0) * Math.PI * 2;
                        var wobble = 1.0 + 0.14 * Math.sin(ang * 3 + ring * 0.45 + c) + 0.08 * Math.cos(ang * 5 - ring * 0.3);
                        var px = center.x + Math.cos(ang) * baseR * wobble;
                        var py = center.y + Math.sin(ang) * baseR * wobble * 0.76;
                        if (a === 0) ctx.moveTo(px, py);
                        else ctx.lineTo(px, py);
                    }
                    ctx.closePath();
                    ctx.strokeStyle = Helpers.rgbaCss(ring % 3 === 0 ? bgRoot.accentColor : bgRoot.minColor, ring % 3 === 0 ? 0.15 : 0.08);
                    ctx.lineWidth = ring % 3 === 0 ? 1.4 : 0.9;
                    ctx.stroke();
                }
            }
        }
    }

    // Circadian Time-of-Day Sky
    Item {
        id: circadianBox
        anchors.fill: parent
        visible: bgRoot.mode === "circadian" && !photoLayer.visible
        readonly property var sky: Helpers.circadianSkyColors(clockState ? clockState.now : new Date())

        Rectangle {
            anchors.fill: parent
            visible: !(clockState && clockState.isNightActive)
            gradient: Gradient {
                GradientStop { position: 0.0; color: circadianBox.sky.top }
                GradientStop { position: 0.55; color: circadianBox.sky.mid }
                GradientStop { position: 1.0; color: circadianBox.sky.bottom }
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#000000"
            opacity: clockState && clockState.effectiveLightTheme ? 0.08 : 0.32
            visible: !(clockState && clockState.isNightActive)
        }
    }

    // CRT Scanlines + Vignette
    Item {
        anchors.fill: parent
        visible: bgRoot.mode === "scanlines" && !photoLayer.visible

        Canvas {
            id: scanCanvas
            anchors.fill: parent
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onVisibleChanged: if (visible) requestPaint()
            Connections {
                target: bgRoot
                function onAccentColorChanged() { if (scanCanvas.visible) scanCanvas.requestPaint(); }
            }
            onPaint: {
                var ctx = getContext("2d");
                ctx.reset();
                var fg = clockState ? clockState.effectiveFg : "#FFFFFF";
                ctx.fillStyle = Helpers.rgbaCss(fg, 0.045);
                for (var y = 0; y < height; y += 4) {
                    ctx.fillRect(0, y, width, 1.5);
                }
                var rad = ctx.createRadialGradient(width / 2, height / 2, Math.min(width, height) * 0.2, width / 2, height / 2, Math.max(width, height) * 0.78);
                rad.addColorStop(0.0, "rgba(0,0,0,0)");
                rad.addColorStop(1.0, "rgba(0,0,0,0.62)");
                ctx.fillStyle = rad;
                ctx.fillRect(0, 0, width, height);
            }
        }
    }
}
