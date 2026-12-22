import QtQuick 2.15
import Lomiri.Components 1.3
import Lomiri.Content 1.3

Page {
    id: pickerPage
    property var clockState
    property var activeTransfer: null

    header: PageHeader {
        id: pickerHeader
        title: "Choose Wallpaper Photo"
        leadingActionBar.actions: [
            Action {
                iconName: "back"
                text: "Back"
                onTriggered: {
                    if (pickerPage.activeTransfer) {
                        pickerPage.activeTransfer.state = ContentTransfer.Aborted;
                    }
                    pageStack.pop();
                }
            }
        ]
    }

    ContentPeerPicker {
        id: peerPicker
        anchors.top: pickerHeader.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        visible: parent.visible
        contentType: ContentType.Pictures
        handler: ContentHandler.Source

        onPeerSelected: {
            peer.selectionType = ContentTransfer.Single;
            pickerPage.activeTransfer = peer.request();
        }

        onCancelPressed: {
            pageStack.pop();
        }
    }

    Connections {
        target: pickerPage.activeTransfer
        function onStateChanged() {
            var tr = pickerPage.activeTransfer;
            if (!tr) return;
            if (tr.state === ContentTransfer.Charged) {
                if (tr.items.length > 0 && clockState) {
                    clockState.customPhotoUrl = String(tr.items[0].url);
                    clockState.bgMode = "photo";
                }
                tr.finalize();
                pickerPage.activeTransfer = null;
                pageStack.pop();
            } else if (tr.state === ContentTransfer.Aborted) {
                pickerPage.activeTransfer = null;
                pageStack.pop();
            }
        }
    }

    Component.onDestruction: {
        if (activeTransfer && activeTransfer.state !== ContentTransfer.Finalized && activeTransfer.state !== ContentTransfer.Aborted) {
            activeTransfer.state = ContentTransfer.Aborted;
        }
    }
}
