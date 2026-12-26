import QtQuick 2.15
import "../ClockHelpers.js" as Helpers

Rectangle {
    id: thumbRoot
    property string faceId: "editorial"
    property bool selected: false
    property string accentColor: Helpers.STUDIO.accent

    width: units.gu(4.8)
    height: units.gu(4.8)
    radius: units.gu(1.0)
    color: faceId === "braun" ? "#EDEAE2" : (faceId === "casio" ? "#8E9F85" : "#0A0D14")
    border.width: 1
    border.color: selected ? Helpers.STUDIO.accent : Helpers.STUDIO.border

    Canvas {
        id: glyphCanvas
        anchors.fill: parent
        anchors.margins: 3

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        Connections {
            target: thumbRoot
            function onFaceIdChanged() { glyphCanvas.requestPaint(); }
            function onSelectedChanged() { glyphCanvas.requestPaint(); }
            function onAccentColorChanged() { glyphCanvas.requestPaint(); }
        }

        onPaint: {
            var ctx = getContext("2d");
            ctx.reset();
            if (width <= 0 || height <= 0) return;

            var w = width;
            var h = height;
            var cx = w / 2;
            var cy = h / 2;
            var fg = "#F8FAFC";
            var ac = thumbRoot.accentColor || Helpers.STUDIO.accent;
            var id = thumbRoot.faceId;

            if (id === "editorial" || id === "poster_max") {
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * (id === "poster_max" ? 0.50 : 0.42)) + "px sans-serif";
                ctx.fillStyle = fg;
                ctx.fillText("22", cx, h * 0.30);
                ctx.fillStyle = ac;
                ctx.fillText("39", cx, h * 0.72);
            } else if (id === "poster") {
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.46) + "px sans-serif";
                ctx.fillStyle = fg;
                ctx.fillText("22", cx - w * 0.08, cy);
                ctx.fillStyle = ac;
                ctx.fillRect(w * 0.80, h * 0.16, 2, h * 0.68);
            } else if (id === "flip") {
                var cw = w * 0.38;
                var ch = h * 0.54;
                var fy = (h - ch) / 2;
                ctx.fillStyle = "#222733";
                ctx.fillRect(w * 0.09, fy, cw, ch);
                ctx.fillRect(w * 0.53, fy, cw, ch);
                ctx.fillStyle = "#0A0D14";
                ctx.fillRect(w * 0.09, cy - 0.5, cw, 1.5);
                ctx.fillRect(w * 0.53, cy - 0.5, cw, 1.5);
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.28) + "px sans-serif";
                ctx.fillStyle = fg;
                ctx.fillText("22", w * 0.09 + cw / 2, cy);
                ctx.fillStyle = ac;
                ctx.fillText("39", w * 0.53 + cw / 2, cy);
            } else if (id === "nixie") {
                for (var nt = 0; nt < 2; nt++) {
                    var tx = nt === 0 ? w * 0.16 : w * 0.54;
                    var tw = w * 0.30;
                    ctx.fillStyle = "rgba(255, 122, 24, 0.18)";
                    ctx.strokeStyle = "rgba(255, 160, 80, 0.65)";
                    ctx.lineWidth = 1;
                    ctx.fillRect(tx, h * 0.18, tw, h * 0.64);
                    ctx.strokeRect(tx, h * 0.18, tw, h * 0.64);
                }
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.34) + "px monospace";
                ctx.fillStyle = "#FFB347";
                ctx.fillText("08", cx, cy);
            } else if (id === "casio") {
                ctx.strokeStyle = "#1F291D";
                ctx.lineWidth = 1.5;
                ctx.strokeRect(2, h * 0.22, w - 4, h * 0.56);
                ctx.fillStyle = "#182117";
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.27) + "px monospace";
                ctx.fillText("12:39", cx, cy + 1);
            } else if (id === "segment") {
                ctx.strokeStyle = ac;
                ctx.lineWidth = 2.2;
                ctx.lineCap = "round";
                var sx = w * 0.30;
                var sw = w * 0.40;
                var st = h * 0.20;
                var sm = h * 0.50;
                var sb = h * 0.80;
                ctx.beginPath();
                ctx.moveTo(sx, st); ctx.lineTo(sx + sw, st);
                ctx.moveTo(sx, sm); ctx.lineTo(sx + sw, sm);
                ctx.moveTo(sx, sb); ctx.lineTo(sx + sw, sb);
                ctx.moveTo(sx, st); ctx.lineTo(sx, sb);
                ctx.moveTo(sx + sw, st); ctx.lineTo(sx + sw, sb);
                ctx.stroke();
            } else if (id === "neon") {
                ctx.strokeStyle = ac;
                ctx.lineWidth = 2;
                ctx.strokeRect(w * 0.12, h * 0.24, w * 0.76, h * 0.52);
                ctx.fillStyle = fg;
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.30) + "px sans-serif";
                ctx.fillText("12:39", cx, cy);
            } else if (id === "terminal") {
                ctx.strokeStyle = "#34D399";
                ctx.lineWidth = 1.2;
                ctx.strokeRect(2, 3, w - 4, h - 6);
                ctx.fillStyle = "#4ADE80";
                ctx.textAlign = "left";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.34) + "px monospace";
                ctx.fillText(">_", w * 0.18, h * 0.44);
                ctx.fillRect(w * 0.18, h * 0.72, w * 0.64, 2);
            } else if (id === "analog" || id === "chronograph" || id === "ultra_modular") {
                var r = Math.min(cx, cy) * 0.76;
                ctx.beginPath();
                ctx.arc(cx, cy, r, 0, Math.PI * 2);
                ctx.strokeStyle = Helpers.rgbaCss(fg, 0.55);
                ctx.lineWidth = 1.5;
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx, cy - r * 0.65);
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx + r * 0.55, cy + r * 0.25);
                ctx.strokeStyle = fg;
                ctx.lineWidth = 1.8;
                ctx.stroke();
                ctx.beginPath();
                ctx.moveTo(cx, cy);
                ctx.lineTo(cx - r * 0.4, cy + r * 0.5);
                ctx.strokeStyle = ac;
                ctx.lineWidth = 1.4;
                ctx.stroke();
                if (id === "chronograph") {
                    ctx.beginPath();
                    ctx.arc(cx - r * 0.38, cy, r * 0.22, 0, Math.PI * 2);
                    ctx.strokeStyle = ac;
                    ctx.lineWidth = 1;
                    ctx.stroke();
                } else if (id === "ultra_modular") {
                    ctx.fillStyle = ac;
                    ctx.fillRect(2, 2, 4, 4);
                    ctx.fillRect(w - 6, 2, 4, 4);
                    ctx.fillRect(2, h - 6, 4, 4);
                    ctx.fillRect(w - 6, h - 6, 4, 4);
                }
            } else if (id === "radial") {
                ctx.fillStyle = "rgba(255,255,255,0.08)";
                ctx.fillRect(2, h * 0.16, w - 4, h * 0.28);
                ctx.fillRect(2, h * 0.54, w - 4, h * 0.28);
                ctx.strokeStyle = ac;
                ctx.lineWidth = 1.5;
                ctx.strokeRect(cx - w * 0.18, h * 0.12, w * 0.36, h * 0.74);
            } else if (id === "braun") {
                ctx.fillStyle = "#4B5563";
                for (var g = 0; g < 3; g++) {
                    ctx.beginPath();
                    ctx.arc(w * 0.22 + g * 4, h * 0.24, 1.2, 0, Math.PI * 2);
                    ctx.fill();
                }
                ctx.fillStyle = "#1F2937";
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.34) + "px sans-serif";
                ctx.fillText("12", cx, h * 0.54);
                ctx.fillStyle = "#F59E0B";
                ctx.fillRect(w * 0.16, h * 0.78, w * 0.68, 2);
            } else if (id === "orbital" || id === "chrono_ring") {
                var radii = id === "orbital" ? [0.76, 0.52, 0.30] : [0.78, 0.58];
                var cols = [ac, fg, "#94A3B8"];
                for (var oi = 0; oi < radii.length; oi++) {
                    var orad = Math.min(cx, cy) * radii[oi];
                    ctx.beginPath();
                    ctx.arc(cx, cy, orad, -Math.PI / 2, -Math.PI / 2 + Math.PI * (1.5 - oi * 0.25));
                    ctx.strokeStyle = cols[oi];
                    ctx.lineWidth = 2.4;
                    ctx.lineCap = "round";
                    ctx.stroke();
                }
            } else if (id === "matrix" || id === "binary") {
                var colsN = id === "binary" ? 4 : 5;
                var rowsN = 4;
                var stepX = (w * 0.76) / Math.max(1, colsN - 1);
                var stepY = (h * 0.68) / Math.max(1, rowsN - 1);
                for (var rIdx = 0; rIdx < rowsN; rIdx++) {
                    for (var cIdx = 0; cIdx < colsN; cIdx++) {
                        var lit = ((rIdx + cIdx) % 2 === 0) || (rIdx === 0 && cIdx < 3);
                        ctx.beginPath();
                        ctx.arc(w * 0.12 + cIdx * stepX, h * 0.16 + rIdx * stepY, 1.8, 0, Math.PI * 2);
                        ctx.fillStyle = lit ? (cIdx >= 2 ? ac : fg) : "rgba(255,255,255,0.18)";
                        ctx.fill();
                    }
                }
            } else if (id === "wallpaper") {
                var grad = ctx.createLinearGradient(0, 0, 0, h);
                grad.addColorStop(0, "#1E3A5F");
                grad.addColorStop(1, "#0F172A");
                ctx.fillStyle = grad;
                ctx.fillRect(1, 1, w - 2, h - 2);
                ctx.fillStyle = "rgba(255,255,255,0.14)";
                ctx.strokeStyle = "rgba(255,255,255,0.3)";
                ctx.lineWidth = 1;
                ctx.fillRect(w * 0.14, h * 0.24, w * 0.72, h * 0.52);
                ctx.strokeRect(w * 0.14, h * 0.24, w * 0.72, h * 0.52);
            } else if (id === "solar") {
                ctx.beginPath();
                ctx.moveTo(w * 0.1, h * 0.66);
                ctx.lineTo(w * 0.9, h * 0.66);
                ctx.strokeStyle = "rgba(255,255,255,0.35)";
                ctx.lineWidth = 1.2;
                ctx.stroke();
                ctx.beginPath();
                ctx.arc(cx, h * 0.66, w * 0.30, Math.PI, 0);
                ctx.strokeStyle = ac;
                ctx.lineWidth = 2;
                ctx.stroke();
                ctx.beginPath();
                ctx.arc(cx + w * 0.12, h * 0.38, 3.2, 0, Math.PI * 2);
                ctx.fillStyle = ac;
                ctx.fill();
            } else if (id === "bento") {
                ctx.fillStyle = "rgba(255,255,255,0.14)";
                ctx.fillRect(w * 0.1, h * 0.14, w * 0.8, h * 0.38);
                ctx.fillStyle = Helpers.rgbaCss(ac, 0.35);
                for (var bi = 0; bi < 3; bi++) {
                    ctx.fillRect(w * 0.1 + bi * w * 0.28, h * 0.58, w * 0.24, h * 0.28);
                }
            } else if (id === "word") {
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.22) + "px monospace";
                ctx.fillStyle = ac;
                ctx.fillText("IT IS", cx, h * 0.34);
                ctx.fillStyle = fg;
                ctx.fillText("TEN", cx, h * 0.68);
            } else if (id === "giant_split") {
                ctx.fillStyle = "rgba(255,255,255,0.10)";
                ctx.fillRect(w * 0.08, h * 0.16, w * 0.39, h * 0.68);
                ctx.fillRect(w * 0.53, h * 0.16, w * 0.39, h * 0.68);
                ctx.textAlign = "center";
                ctx.textBaseline = "middle";
                ctx.font = "bold " + Math.round(h * 0.30) + "px sans-serif";
                ctx.fillStyle = fg;
                ctx.fillText("22", w * 0.275, cy);
                ctx.fillStyle = ac;
                ctx.fillText("39", w * 0.725, cy);
            }
        }
    }
}
