import QtQuick

// Project points sampled on the original vent geometry and cabin silhouettes.
// Update on camera settle or resize, not every animated shader frame.
Item {
    id: flow
    objectName: "perspectiveAirflow"
    property var projectionView
    property bool shotReady: true
    property bool frozen: false
    property real steer: 0
    property vector3d driverRoutes
    property vector3d passengerRoutes
    property real driverTemp: 21
    property real passengerTemp: 21
    readonly property real driverLevel: Math.max(driverRoutes.x,driverRoutes.y,driverRoutes.z)
    readonly property real passengerLevel: Math.max(passengerRoutes.x,passengerRoutes.y,passengerRoutes.z)
    property real driverPhase: 0
    property real passengerPhase: 0
    readonly property real phase: Math.max(driverPhase,passengerPhase)
    property vector2d footDriver
    property vector2d feetEndDriver
    property vector2d footPassenger
    property vector2d feetEndPassenger
    property vector2d glassDriver
    property vector2d glassEndDriver
    property vector2d glassPassenger
    property vector2d glassEndPassenger
    property bool projected: false
    readonly property alias shaderStatus: ribbons.status
    readonly property alias shaderLog: ribbons.log
    property vector2d ventLeft
    property vector2d ventMidLeft
    property vector2d ventMidRight
    property vector2d ventRight
    property vector2d wheelL
    property vector2d wheelR
    property vector2d wheelTop
    property vector2d wheelBottom
    property vector2d wheelHub
    property vector2d seatLeftA
    property vector2d seatLeftB
    property vector2d seatLeftC
    property vector2d seatRightA
    property vector2d seatRightB
    property vector2d seatRightC
    visible: shotReady && projected && (driverLevel > 0 || passengerLevel > 0)
    opacity: visible ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: 230; easing.type: Easing.OutCubic } }
    function project(x: real, y: real, z: real): vector2d {
        const p = projectionView.mapFrom3DScene(Qt.vector3d(x,y+.07,z))
        return Qt.vector2d((p.x-width*.5)/height,p.y/height)
    }
    function refresh(): void {
        if (!shotReady || !projectionView || width < 1 || height < 1) return
        ventLeft = project(0.68,0.689,0.66)
        ventMidLeft = project(0.113,0.679,0.708)
        ventMidRight = project(-0.127,0.679,0.708)
        ventRight = project(-0.58,0.685,0.672)
        wheelL = project(0.537,0.774,0.48)
        wheelR = project(0.205,0.786,0.48)
        wheelTop = project(0.378,0.928,0.529)
        wheelBottom = project(0.361,0.617,0.418)
        wheelHub = project(0.378,0.774,0.465)
        seatLeftA = project(0.28,0.923,-0.194)
        seatLeftB = project(0.213,0.909,-0.257)
        seatLeftC = project(0.165,0.856,-0.262)
        seatRightA = project(-0.28,0.923,-0.184)
        seatRightB = project(-0.212,0.905,-0.246)
        seatRightC = project(-0.162,0.852,-0.254)
        footDriver = project(0.34,0.52,0.62)
        feetEndDriver = project(0.41,0.335,0.47)
        footPassenger = project(-0.34,0.52,0.62)
        feetEndPassenger = project(-0.41,0.335,0.47)
        glassDriver = project(0.36,0.83,0.8)
        glassEndDriver = project(0.48,1.1,1.06)
        glassPassenger = project(-0.36,0.83,0.8)
        glassEndPassenger = project(-0.48,1.1,1.06)
        projected = ventRight.x > ventLeft.x && ventLeft.y > .28 && ventRight.y < .76
    }
    onShotReadyChanged: {
        if (shotReady) projectionUpdate.restart()
        else projected = false
    }
    onProjectionViewChanged: projectionUpdate.restart()
    onWidthChanged: projectionUpdate.restart()
    onHeightChanged: projectionUpdate.restart()
    Timer { id: projectionUpdate; interval: 0; onTriggered: flow.refresh() }
    FrameAnimation {
        running: flow.visible && !flow.frozen
        onTriggered: {
            const dt=Math.min(frameTime,.05)
            if (flow.driverLevel>0) flow.driverPhase+=dt*(.29+.92*flow.driverLevel)
            if (flow.passengerLevel>0) flow.passengerPhase+=dt*(.29+.92*flow.passengerLevel)
        }
    }
    ShaderEffect {
        id: ribbons
        x: (flow.width-width)*.5
        y: flow.height*regionTop
        width: Math.min(flow.width,flow.height*1.35)
        height: flow.height*(.792-regionTop)
        blending: true
        property vector3d driverRoutes: flow.driverRoutes
        property vector3d passengerRoutes: flow.passengerRoutes
        property real driverTemp: flow.driverTemp
        property real passengerTemp: flow.passengerTemp
        property real driverPhase: flow.driverPhase
        property real passengerPhase: flow.passengerPhase
        property vector2d footDriver: flow.footDriver
        property vector2d feetEndDriver: flow.feetEndDriver
        property vector2d footPassenger: flow.footPassenger
        property vector2d feetEndPassenger: flow.feetEndPassenger
        property vector2d glassDriver: flow.glassDriver
        property vector2d glassEndDriver: flow.glassEndDriver
        property vector2d glassPassenger: flow.glassPassenger
        property vector2d glassEndPassenger: flow.glassEndPassenger
        property real regionTop: flow.driverRoutes.z > 0 || flow.passengerRoutes.z > 0 ? .245 : .37
        property real regionWidth: width/Math.max(1,flow.height)
        property real regionHeight: height/Math.max(1,flow.height)
        property vector2d ventLeft: flow.ventLeft
        property vector2d ventMidLeft: flow.ventMidLeft
        property vector2d ventMidRight: flow.ventMidRight
        property vector2d ventRight: flow.ventRight
        property vector2d wheelL: flow.wheelL
        property vector2d wheelR: flow.wheelR
        property vector2d wheelTop: flow.wheelTop
        property vector2d wheelBottom: flow.wheelBottom
        property vector2d wheelHub: flow.wheelHub
        property vector2d seatLeftA: flow.seatLeftA
        property vector2d seatLeftB: flow.seatLeftB
        property vector2d seatLeftC: flow.seatLeftC
        property vector2d seatRightA: flow.seatRightA
        property vector2d seatRightB: flow.seatRightB
        property vector2d seatRightC: flow.seatRightC
        property real steer: flow.steer
        fragmentShader: "SakuraGTPerspectiveAirflow.frag.qsb"
    }
}
