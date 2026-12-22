import QtQuick 2.15

Item {
    id: cardRoot
    property string text: "00"
    property string cardStyle: "charcoal"
    property string fgColor: "#F8FAFC"
    property string accentColor: "#FFB347"
    property string fontFamily: "Ubuntu Sans"
    property real digitPixelSize: 96
    property string cornerBadge: ""

    readonly property color cardTopColor: {
        if (cardStyle === "cream") return "#F3EDE2";
        if (cardStyle === "olive") return "#1A261E";
        if (cardStyle === "crimson") return "#241115";
        if (cardStyle === "titanium") return "#272B30";
        if (cardStyle === "cobalt") return "#0E223D";
        return "#1A1E28";
    }
    readonly property color cardBottomColor: {
        if (cardStyle === "cream") return "#E6DFD2";
        if (cardStyle === "olive") return "#141D17";
        if (cardStyle === "crimson") return "#1B0C0F";
        if (cardStyle === "titanium") return "#1D2024";
        if (cardStyle === "cobalt") return "#09172B";
        return "#12161F";
    }
    readonly property color cardTextColor: {
        if (cardStyle === "cream") return "#18181B";
        if (cardStyle === "olive") return "#D9F99D";
        if (cardStyle === "crimson") return "#FFE4E6";
        if (cardStyle === "titanium") return "#F8FAFC";
        if (cardStyle === "cobalt") return "#E0F2FE";
        return fgColor;
    }
    readonly property color hingeColor: cardStyle === "cream" ? "#C8BFA8" : "#06080B"

    property string currentText: text
    property string previousText: text
    property real flipProgress: 1.0

    onTextChanged: {
        if (text === currentText) return;
        previousText = currentText;
        currentText = text;
        flipAnim.restart();
    }

    NumberAnimation {
        id: flipAnim
        target: cardRoot
        property: "flipProgress"
        from: 0.0
        to: 1.0
        duration: 340
        easing.type: Easing.OutCubic
    }

    Rectangle {
        anchors.fill: parent
        radius: Math.max(10, Math.min(width, height) * 0.1)
        color: cardBottomColor
        border.width: 1
        border.color: cardStyle === "cream" ? "#D5CCB8" : Qt.rgba(1, 1, 1, 0.08)
        clip: true

        // Upper static half (shows new value)
        Item {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height / 2
            clip: true

            Rectangle {
                anchors.fill: parent
                color: cardTopColor
            }

            Text {
                width: cardRoot.width
                height: cardRoot.height
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: cardRoot.currentText
                color: cardRoot.cardTextColor
                font.family: cardRoot.fontFamily
                font.pixelSize: cardRoot.digitPixelSize
                font.weight: Font.Bold
            }
        }

        // Lower static half (shows previous value while top flips, then new value)
        Item {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: parent.height / 2
            clip: true

            Rectangle {
                anchors.fill: parent
                color: cardBottomColor
            }

            Text {
                width: cardRoot.width
                height: cardRoot.height
                y: -cardRoot.height / 2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: cardRoot.flipProgress < 0.5 ? cardRoot.previousText : cardRoot.currentText
                color: cardRoot.cardTextColor
                font.family: cardRoot.fontFamily
                font.pixelSize: cardRoot.digitPixelSize
                font.weight: Font.Bold
            }
        }

        // Animated folding flap
        Item {
            visible: cardRoot.flipProgress < 1.0
            anchors.left: parent.left
            anchors.right: parent.right
            y: cardRoot.flipProgress < 0.5 ? 0 : parent.height / 2
            height: parent.height / 2
            clip: true

            transform: Scale {
                origin.x: cardRoot.width / 2
                origin.y: cardRoot.flipProgress < 0.5 ? cardRoot.height / 2 : 0
                yScale: cardRoot.flipProgress < 0.5 ? Math.max(0.02, 1.0 - cardRoot.flipProgress * 2.0) : Math.max(0.02, (cardRoot.flipProgress - 0.5) * 2.0)
            }

            Rectangle {
                anchors.fill: parent
                color: cardRoot.flipProgress < 0.5 ? cardRoot.cardTopColor : cardRoot.cardBottomColor
            }

            Text {
                width: cardRoot.width
                height: cardRoot.height
                y: cardRoot.flipProgress < 0.5 ? 0 : -cardRoot.height / 2
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: cardRoot.flipProgress < 0.5 ? cardRoot.previousText : cardRoot.currentText
                color: cardRoot.cardTextColor
                font.family: cardRoot.fontFamily
                font.pixelSize: cardRoot.digitPixelSize
                font.weight: Font.Bold
            }
        }

        // Center hinge line + side notches
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            height: Math.max(2, Math.round(parent.height * 0.018))
            color: cardRoot.hingeColor
        }

        Rectangle {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(4, parent.width * 0.04)
            height: Math.max(8, parent.height * 0.1)
            radius: 2
            color: cardRoot.hingeColor
        }
        Rectangle {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(4, parent.width * 0.04)
            height: Math.max(8, parent.height * 0.1)
            radius: 2
            color: cardRoot.hingeColor
        }

        // AM/PM or label badge
        Text {
            visible: cardRoot.cornerBadge !== ""
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.margins: Math.max(8, parent.width * 0.08)
            text: cardRoot.cornerBadge
            color: cardRoot.accentColor
            font.family: cardRoot.fontFamily
            font.pixelSize: Math.max(11, cardRoot.digitPixelSize * 0.16)
            font.weight: Font.Bold
        }
    }
}
