import QtQuick 2.15
import Lomiri.Components 1.3
import "../ClockHelpers.js" as Helpers

Page {
    id: settingsPage
    property var clockState
    property var powerAndSensors
    property var weatherService
    property int activeTab: 0
    property string clockSubTab: "faces"
    property string styleSubTab: "colors"
    property string deskSubTab: "night"
    property string selectedFaceCategory: "all"
    property bool previewCollapsed: false
    property bool previewAutoMinimized: false
    property bool fullScreenPreviewOpen: false

    signal openPhotoPickerRequested()

    readonly property var tabs: [
        "Clock", "Style", "Widgets", "Desk"
    ]
    readonly property string currentSubTab: {
        if (activeTab === 0) return clockSubTab;
        if (activeTab === 1) return styleSubTab;
        if (activeTab === 3) return deskSubTab;
        return "";
    }
    readonly property bool isLandscapeStudio: width >= units.gu(68) && width > height * 1.15
    readonly property bool keyboardOpen: Qt.inputMethod.visible

    function syncTabContext() {
        previewAutoMinimized = (activeTab === 3 && deskSubTab === "sound");
        if (controlsFlickable) controlsFlickable.contentY = 0;
    }

    onActiveTabChanged: syncTabContext()
    onCurrentSubTabChanged: syncTabContext()

    header: PageHeader {
        id: settingsHeader
        title: "Desk Clock Studio"
        leadingActionBar.actions: [
            Action {
                iconName: "back"
                text: "Back"
                onTriggered: {
                    if (settingsPage.fullScreenPreviewOpen) {
                        settingsPage.fullScreenPreviewOpen = false;
                    } else {
                        pageStack.pop();
                    }
                }
            }
        ]
    }

    Rectangle {
        anchors.fill: parent
        color: Helpers.STUDIO.canvas
        z: -1
    }

    Item {
        id: studioBody
        anchors.top: settingsHeader.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom

        LivePreviewPane {
            id: livePreviewPane
            clockState: settingsPage.clockState
            weatherService: settingsPage.weatherService
            powerAndSensors: settingsPage.powerAndSensors
            activeTab: settingsPage.activeTab
            activeSubTab: settingsPage.currentSubTab
            isLandscapeStudio: settingsPage.isLandscapeStudio
            collapsed: settingsPage.previewCollapsed || settingsPage.previewAutoMinimized
            forceCollapsed: settingsPage.keyboardOpen
            targetDeskWidth: settingsPage.width
            targetDeskHeight: settingsPage.height
            suspendRender: settingsPage.fullScreenPreviewOpen

            x: units.gu(1.5)
            y: settingsPage.isLandscapeStudio ? units.gu(1.2) : units.gu(0.9)
            width: settingsPage.isLandscapeStudio
                ? Math.max(units.gu(28), Math.min(units.gu(48), studioBody.width * 0.43))
                : Math.max(units.gu(20), studioBody.width - units.gu(3.0))
            height: settingsPage.isLandscapeStudio
                ? Math.max(units.gu(20), studioBody.height - units.gu(2.4))
                : (effectiveCollapsed
                    ? units.gu(5.4)
                    : Math.max(units.gu(17.5), Math.min(units.gu(24), studioBody.height * 0.28)))

            Behavior on height {
                enabled: !settingsPage.isLandscapeStudio
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            onToggleCollapsedRequested: {
                if (settingsPage.previewAutoMinimized) {
                    settingsPage.previewAutoMinimized = false;
                    settingsPage.previewCollapsed = false;
                } else {
                    settingsPage.previewCollapsed = !settingsPage.previewCollapsed;
                }
            }
            onFullScreenRequested: settingsPage.fullScreenPreviewOpen = true
        }

        Item {
            id: controlsPane
            objectName: "controlsPane"
            x: settingsPage.isLandscapeStudio ? (livePreviewPane.x + livePreviewPane.width + units.gu(1.5)) : 0
            y: settingsPage.isLandscapeStudio ? 0 : (livePreviewPane.y + livePreviewPane.height + units.gu(0.4))
            width: Math.max(units.gu(20), studioBody.width - x)
            height: Math.max(units.gu(12), studioBody.height - y)

            // Clean underline primary tab bar
            Item {
                id: tabBar
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: units.gu(4.6)

                readonly property real tabSlotW: Math.max(1, (tabRow.width - Math.max(0, settingsPage.tabs.length - 1) * tabRow.spacing) / settingsPage.tabs.length)

                Row {
                    id: tabRow
                    anchors.fill: parent
                    anchors.leftMargin: units.gu(1.5)
                    anchors.rightMargin: units.gu(1.5)
                    spacing: units.gu(0.6)

                    Repeater {
                        id: tabRepeater
                        model: settingsPage.tabs.length
                        Item {
                            property bool active: settingsPage.activeTab === index
                            width: tabBar.tabSlotW
                            height: tabRow.height

                            Label {
                                anchors.centerIn: parent
                                width: parent.width - units.gu(0.8)
                                horizontalAlignment: Text.AlignHCenter
                                text: settingsPage.tabs[index]
                                color: active ? Helpers.STUDIO.textPrimary : Helpers.STUDIO.textSecondary
                                fontSize: "small"
                                font.bold: active
                                elide: Text.ElideRight
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: settingsPage.activeTab = index
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: Helpers.STUDIO.borderSubtle
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    height: units.dp(2.5)
                    radius: height / 2
                    width: Math.max(units.gu(4), tabBar.tabSlotW * 0.6)
                    x: tabRow.x + settingsPage.activeTab * (tabBar.tabSlotW + tabRow.spacing) + (tabBar.tabSlotW - width) / 2
                    color: Helpers.STUDIO.accent

                    Behavior on x {
                        NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                    }
                }
            }

            Flickable {
                id: controlsFlickable
                objectName: "controlsFlickable"
                anchors.top: tabBar.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                contentWidth: width
                contentHeight: bodyCol.implicitHeight + units.gu(4)
                clip: true

                Column {
                    id: bodyCol
                    width: parent.width - units.gu(3.6)
                    x: units.gu(1.8)
                    y: units.gu(1.2)
                    spacing: units.gu(1.3)

                    ClockTab {
                        visible: settingsPage.activeTab === 0
                        clockState: settingsPage.clockState
                        subTab: settingsPage.clockSubTab
                        selectedFaceCategory: settingsPage.selectedFaceCategory
                        onSubTabRequested: settingsPage.clockSubTab = nextSubTab
                        onCategoryRequested: settingsPage.selectedFaceCategory = nextCategory
                    }

                    StyleTab {
                        visible: settingsPage.activeTab === 1
                        clockState: settingsPage.clockState
                        subTab: settingsPage.styleSubTab
                        onSubTabRequested: settingsPage.styleSubTab = nextSubTab
                        onOpenPhotoPickerRequested: settingsPage.openPhotoPickerRequested()
                    }

                    WidgetsTab {
                        visible: settingsPage.activeTab === 2
                        clockState: settingsPage.clockState
                        weatherService: settingsPage.weatherService
                    }

                    DeskTab {
                        visible: settingsPage.activeTab === 3
                        clockState: settingsPage.clockState
                        powerAndSensors: settingsPage.powerAndSensors
                        subTab: settingsPage.deskSubTab
                        onSubTabRequested: settingsPage.deskSubTab = nextSubTab
                    }
                }
            }
        }
    }

    FullScreenPreviewOverlay {
        id: fullScreenPreview
        anchors.fill: parent
        z: 100
        visible: settingsPage.fullScreenPreviewOpen
        clockState: settingsPage.clockState
        weatherService: settingsPage.weatherService
        powerAndSensors: settingsPage.powerAndSensors
        showWidgets: livePreviewPane.effectiveShowWidgets
        showDimmer: livePreviewPane.effectiveShowDimmer

        onCloseRequested: settingsPage.fullScreenPreviewOpen = false
        onStepFaceRequested: livePreviewPane.stepFace(delta)
        onToggleWidgetsRequested: livePreviewPane.cycleLayoutPreview()
        onToggleDimmerRequested: livePreviewPane.toggleDimmerPreview()
    }
}
