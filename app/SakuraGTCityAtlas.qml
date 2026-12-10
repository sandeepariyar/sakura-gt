pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: atlas
    property real zoom: 1
    property alias sourceStatus: mapImage.status
    clip: true
    Rectangle { anchors.fill: parent; radius: 5; color: "#172135" }
    Item {
        anchors.fill: parent; anchors.margins: 1
        clip: true
        Image {
            id: mapImage
            anchors.centerIn: parent
            width: Math.max(parent.width,parent.height*1000/890)
            height: width*890/1000
            fillMode: Image.PreserveAspectFit
            source: "assets/Barcelona_Eixample_Atlas.svg"
            sourceSize.width: 1320
            asynchronous: true; smooth: true
            scale: atlas.zoom
            transform: Translate { x: pan.offset.x; y: pan.offset.y }
        }
        DragHandler {
            id: pan
            target: null
            property point offset: Qt.point(0,0)
            property point origin: Qt.point(0,0)
            onActiveChanged: if(active) origin=offset
            onActiveTranslationChanged: {
                const px=Math.max(0,(mapImage.width*atlas.zoom-parent.width)/2)
                const py=Math.max(0,(mapImage.height*atlas.zoom-parent.height)/2)
                offset=Qt.point(Math.max(-px,Math.min(px,origin.x+activeTranslation.x)),
                                Math.max(-py,Math.min(py,origin.y+activeTranslation.y)))
            }
        }
    }
    Rectangle {
        anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 91
        gradient: Gradient { GradientStop { position: 0; color: "#f2111925" } GradientStop { position: 1; color: "#00111925" } }
    }
    Column {
        x: 17; y: 14; spacing: 5
        Text { text: "BARCELONA  /  EIXAMPLE"; font.pixelSize: 13; font.letterSpacing: 1.35; font.weight: Font.DemiBold; color: "#e5f3f5" }
        Text { text: "Offline street atlas  /  No live position"; font.pixelSize: 11; color: "#dbdee7" }
    }
    Row {
        anchors.right: parent.right; anchors.rightMargin: 13
        anchors.bottom: parent.bottom; anchors.bottomMargin: 36
        spacing: 4
        SakuraGTAction { objectName: "atlasZoomOut"; steppedSurface: true; label: "-"; enabled: atlas.zoom>1; onActivated: { atlas.zoom=Math.max(1,atlas.zoom-.25); pan.offset=Qt.point(0,0) } }
        SakuraGTAction { objectName: "atlasZoomIn"; steppedSurface: true; label: "+"; enabled: atlas.zoom<2.5; onActivated: atlas.zoom=Math.min(2.5,atlas.zoom+.25) }
    }
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 32; color: "#ed111925"
    }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 15
        anchors.bottom: parent.bottom; anchors.bottomMargin: 8
        color: "#d7dce5"; font.pixelSize: 11; text: "\u00a9 OpenStreetMap contributors"
        font.underline: true
        Accessible.role: Accessible.Link
        Accessible.name: text
        Accessible.onPressAction: Qt.openUrlExternally("https://www.openstreetmap.org/copyright")
        TapHandler { onTapped: Qt.openUrlExternally("https://www.openstreetmap.org/copyright") }
    }
}