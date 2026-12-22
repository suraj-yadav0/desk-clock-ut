import QtQuick 2.15

Item {
    id: fontRegistry
    visible: false
    width: 0
    height: 0

    FontLoader { id: antonioLoader; source: Qt.resolvedUrl("../../assets/fonts/Antonio-Bold.ttf") }
    FontLoader { id: poppinsLoader; source: Qt.resolvedUrl("../../assets/fonts/Poppins-Regular.ttf") }
    FontLoader { id: interLoader; source: Qt.resolvedUrl("../../assets/fonts/InterVariable.ttf") }
    FontLoader { id: latoBoldLoader; source: Qt.resolvedUrl("../../assets/fonts/Lato-Bold.ttf") }
    FontLoader { id: latoLightLoader; source: Qt.resolvedUrl("../../assets/fonts/Lato-Light.ttf") }
    FontLoader { id: notoSerifLoader; source: Qt.resolvedUrl("../../assets/fonts/NotoSerifDisplay-Bold.ttf") }
    FontLoader { id: notoMonoLoader; source: Qt.resolvedUrl("../../assets/fonts/NotoMono-Regular.ttf") }

    readonly property string antonioFamily: antonioLoader.status === FontLoader.Ready ? antonioLoader.name : "Ubuntu Sans"
    readonly property string poppinsFamily: poppinsLoader.status === FontLoader.Ready ? poppinsLoader.name : "Ubuntu Sans"
    readonly property string interFamily: interLoader.status === FontLoader.Ready ? interLoader.name : "Ubuntu Sans"
    readonly property string latoFamily: latoBoldLoader.status === FontLoader.Ready ? latoBoldLoader.name : "Ubuntu Sans"
    readonly property string notoSerifFamily: notoSerifLoader.status === FontLoader.Ready ? notoSerifLoader.name : "DejaVu Serif"
    readonly property string notoMonoFamily: notoMonoLoader.status === FontLoader.Ready ? notoMonoLoader.name : "Ubuntu Mono"
}
