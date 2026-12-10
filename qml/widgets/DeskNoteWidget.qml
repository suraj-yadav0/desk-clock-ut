import QtQuick 2.15
import Lomiri.Components 1.3 as Lomiri
import "../ClockHelpers.js" as Helpers

Item {
    id: noteRoot
    property var clockState

    readonly property var checklist: {
        try {
            var parsed = JSON.parse(clockState.deskChecklistJson);
            if (Array.isArray(parsed)) return parsed;
        } catch (e) {}
        return [];
    }

    function toggleItem(idx) {
        var list = checklist.slice();
        if (idx < 0 || idx >= list.length) return;
        list[idx] = { text: list[idx].text, done: !list[idx].done };
        clockState.deskChecklistJson = JSON.stringify(list);
    }

    Column {
        anchors.fill: parent
        spacing: units.gu(1.2)

        Rectangle {
            width: parent.width
            height: Math.max(units.gu(6.5), noteTxt.implicitHeight + units.gu(2.2))
            radius: units.gu(1.4)
            color: Helpers.rgba(clockState.effectiveAccent, 0.1)
            border.width: 1
            border.color: Helpers.rgba(clockState.effectiveAccent, 0.22)

            Text {
                id: noteTxt
                anchors.fill: parent
                anchors.margins: units.gu(1.2)
                text: clockState.deskNoteText
                color: clockState.effectiveFg
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                font.family: clockState.fontFamily
                font.pixelSize: units.dp(14)
                verticalAlignment: Text.AlignVCenter
            }
        }

        Column {
            width: parent.width
            spacing: units.gu(0.8)

            Repeater {
                model: Math.min(4, noteRoot.checklist.length)
                Rectangle {
                    property var itemData: noteRoot.checklist[index]
                    width: parent.width
                    height: units.gu(4.2)
                    radius: units.gu(1)
                    color: Helpers.rgba(clockState.effectiveFg, 0.06)

                    Row {
                        anchors.fill: parent
                        anchors.leftMargin: units.gu(1.2)
                        anchors.rightMargin: units.gu(1.2)
                        spacing: units.gu(1)

                        Rectangle {
                            width: units.gu(2.2)
                            height: units.gu(2.2)
                            radius: units.gu(0.6)
                            anchors.verticalCenter: parent.verticalCenter
                            color: itemData.done ? clockState.effectiveAccent : "transparent"
                            border.width: 1.5
                            border.color: itemData.done ? clockState.effectiveAccent : clockState.effectiveFg

                            Lomiri.Icon {
                                anchors.centerIn: parent
                                width: units.gu(1.5)
                                height: units.gu(1.5)
                                name: "tick"
                                visible: !!itemData.done
                                color: clockState.effectiveLightTheme ? "#FFFFFF" : "#0B0F17"
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - units.gu(3.6)
                            text: itemData.text
                            color: clockState.effectiveFg
                            opacity: itemData.done ? 0.45 : 0.92
                            font.strikeout: !!itemData.done
                            font.family: clockState.fontFamily
                            font.pixelSize: units.dp(14)
                            elide: Text.ElideRight
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !clockState.touchLocked
                        onClicked: noteRoot.toggleItem(index)
                    }
                }
            }
        }
    }
}
