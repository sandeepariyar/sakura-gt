import QtQuick

QtObject {
    id: route
    readonly property real entry: 38
    readonly property real radius: 11
    readonly property real exit: entry + radius * Math.PI / 2
    readonly property real exitZ: entry + radius
    readonly property real cornerSpeed: 26
    property real metersDriven: 0
    property bool turnLeft: false
    readonly property real turnSign: turnLeft ? 1 : -1
    readonly property string turnName: turnLeft ? "left" : "right"
    property real cameraYaw: 0
    readonly property bool inTurn: metersDriven >= entry && metersDriven < exit
    readonly property bool pastTurn: metersDriven >= exit
    readonly property var pose: at(metersDriven)
    readonly property real meters: Math.max(0, entry - metersDriven)
    readonly property int displayMeters: Math.max(0, meters <= 10 ? Math.ceil(meters) : Math.ceil(meters / 5) * 5)
    readonly property string instruction: pastTurn ? "Continue straight" : inTurn ? "Turning " + turnName : "Turn " + turnName
    readonly property string arrow: pastTurn ? "\u2191" : turnLeft ? "\u21b0" : "\u21b1"
    readonly property var leg: ({street: "Gridline Avenue"})
    readonly property real speedLimit: pastTurn ? 64 : Math.min(64, 3.6 * Math.sqrt(Math.pow(cornerSpeed/3.6,2) + 2 * 12 * Math.max(0,entry-metersDriven)))
    function at(s: real): var {
        if (s < entry) return { x: 0, z: s, yaw: 0 }
        if (s < exit) {
            let a=(s-entry)/radius
            return { x: turnSign*radius*(1-Math.cos(a)), z: entry+radius*Math.sin(a), yaw: turnSign*a*180/Math.PI }
        }
        return { x: turnSign*(radius+(s-exit)), z: exitZ, yaw: turnSign*90 }
    }
    function marker(s: real, offset: real): vector3d {
        const p=at(s), a=p.yaw*Math.PI/180
        return Qt.vector3d(p.x+offset*Math.cos(a),.018,p.z-offset*Math.sin(a))
    }
    function advance(distance: real, dt: real): void {
        if (!isFinite(distance)||!isFinite(dt)||dt<=0) return
        metersDriven=Math.max(-18,metersDriven+distance)
        cameraYaw += (pose.yaw-cameraYaw)*(1-Math.exp(-dt/.32))
    }
    function restart(): void { metersDriven=0; cameraYaw=0 }
}