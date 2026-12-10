pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

Column {
    id: pod
    required property var controller
    required property var cockpit
    property bool permitted: cockpit.page==="Momo" && cockpit.carUi.canExplore
    spacing: 7
    onPermittedChanged: if (!permitted) controller.cancel()
    Component.onDestruction: controller.cancel()
    function handle(phrase) {
        if(!permitted) return
        const ui=cockpit.carUi
        const p=phrase.toLowerCase()
        let reply=""
        const set=p.match(/^set (?:temperature|climate) to (\d+)$/)
        if(set) {ui.leftTemp=Math.max(16,Math.min(30,Number(set[1])));reply="Set to "+ui.leftTemp+" degrees."}
        else if(p.includes("warmer") || p.includes("up the")) {ui.leftTemp=Math.min(30,ui.leftTemp+1);reply="A little warmer. "+ui.leftTemp+" degrees."}
        else if(p.includes("cooler") || p.includes("down the")) {ui.leftTemp=Math.max(16,ui.leftTemp-1);reply="A little cooler. "+ui.leftTemp+" degrees."}
        else if(p.includes("lights")) {ui.lights=p.endsWith("on") || p.includes("on the");reply=ui.lights?"Headlights on.":"Headlights off."}
        else if(p.includes("temperature")) reply="The cabin is set to "+ui.leftTemp+" degrees."
        else if(p==="what can you do") reply="I can change the cabin temperature or switch the headlights while we're parked."
        else reply="Hi, I'm Momo. Try asking me to make it warmer."
        controller.say(reply)
    }
    Connections {
        target: pod.controller
        function onHeard(phrase) { pod.handle(phrase) }
    }
    MomoVoxel { width: 156; height: 117; anchors.horizontalCenter: parent.horizontalCenter; mood: pod.controller.state }
    Button {
        objectName: "momoTalk"
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(196, parent.width); height: 40
        text: pod.controller.state==="listening" || pod.controller.state==="starting" ? "Stop listening" : pod.controller.state==="speaking" ? "Stop voice" : "Tap to talk"
        onClicked: {
            if(pod.controller.state==="idle" || pod.controller.state==="error") pod.controller.listen()
            else pod.controller.cancel()
        }
        background: Rectangle { radius: 5; color: parent.down ? "#c981a8" : "#f1b5d1" }
        contentItem: Text { text: parent.text; color: "#281827"; font.pixelSize: 15; font.weight: Font.DemiBold; verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter }
    }
    Text {
        width: parent.width; height: 28
        horizontalAlignment: Text.AlignHCenter
        text: pod.controller.state==="idle" && pod.controller.status==="Tap to talk" ? 'Try “make it warmer”' : pod.controller.status
        color: "#ead4e4"; font.pixelSize: 13; wrapMode: Text.WordWrap
    }
}