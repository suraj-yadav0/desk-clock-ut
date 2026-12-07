import QtQuick 2.15

Canvas {
    id: dotCanvas
    property string symbol: "0"
    property color onColor: "#38BDF8"
    property color offColor: Qt.rgba(onColor.r, onColor.g, onColor.b, 0.1)
    property bool squareDots: false

    readonly property var glyphs: ({
        "0": ["01110","10001","10011","10101","11001","10001","01110"],
        "1": ["00100","01100","00100","00100","00100","00100","01110"],
        "2": ["01110","10001","00001","00110","01000","10000","11111"],
        "3": ["11110","00001","00001","01110","00001","00001","11110"],
        "4": ["00010","00110","01010","10010","11111","00010","00010"],
        "5": ["11111","10000","11110","00001","00001","10001","01110"],
        "6": ["00110","01000","10000","11110","10001","10001","01110"],
        "7": ["11111","00001","00010","00100","01000","01000","01000"],
        "8": ["01110","10001","10001","01110","10001","10001","01110"],
        "9": ["01110","10001","10001","01111","00001","00010","01100"],
        ":": ["00000","00100","00100","00000","00100","00100","00000"],
        " ": ["00000","00000","00000","00000","00000","00000","00000"]
    })

    onSymbolChanged: requestPaint()
    onOnColorChanged: requestPaint()
    onSquareDotsChanged: requestPaint()
    onWidthChanged: requestPaint()
    onHeightChanged: requestPaint()

    onPaint: {
        var ctx = getContext("2d");
        ctx.reset();
        var rows = glyphs[symbol] || glyphs[" "];
        var cols = 5;
        var rowCount = 7;
        var cellW = width / cols;
        var cellH = height / rowCount;
        var cell = Math.min(cellW, cellH);
        var ox = (width - cell * cols) / 2;
        var oy = (height - cell * rowCount) / 2;
        var dotR = cell * 0.37;

        for (var r = 0; r < rowCount; r++) {
            var line = rows[r];
            for (var c = 0; c < cols; c++) {
                var active = line.charAt(c) === "1";
                ctx.fillStyle = active ? onColor.toString() : offColor.toString();
                var cx = ox + (c + 0.5) * cell;
                var cy = oy + (r + 0.5) * cell;
                if (squareDots) {
                    var sz = dotR * 1.85;
                    ctx.fillRect(cx - sz / 2, cy - sz / 2, sz, sz);
                } else {
                    ctx.beginPath();
                    ctx.arc(cx, cy, dotR, 0, Math.PI * 2);
                    ctx.fill();
                }
            }
        }
    }
}
