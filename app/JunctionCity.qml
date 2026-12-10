pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D

Node {
    id: world
    required property real driverX
    required property var route
    required property var scenario
    function resetTraffic(): void { trafficTime=0 }
    function travel(t: real, base: real, amplitude: real, frequency: real): real {
        return base*t + amplitude/frequency*(1-Math.cos(t*frequency))
    }
    readonly property real chunkLength: 43.2
    property bool distanceDetail: false
    // Recycle only distant westbound blocks, never the junction.
    readonly property int westBand: Math.max(0,Math.floor((-driverX-78)/chunkLength))
    readonly property int eastBand: Math.max(0,Math.floor((driverX-74)/chunkLength))
    FileInstancing { id: junctionRoad; source: "junction-road.xml" }
    FileInstancing { id: junctionShell; source: "junction-shell.xml"; hasTransparency: true }
    FileInstancing { id: junctionEdge; source: "junction-edges.xml" }
    FileInstancing { id: junctionLight; source: "junction-lights.xml" }
    FileInstancing { id: westBuildings; source: "junction-west-shell.xml"; hasTransparency: true }
    FileInstancing { id: westEdges; source: "junction-west-edges.xml" }
    FileInstancing { id: westLights; source: "junction-west-lights.xml" }
    FileInstancing { id: eastLights; source: "junction-east-lights.xml" }
    FileInstancing { id: westMarks; source: "junction-west-road.xml" }
    FileInstancing { id: westFarEdges; source: "junction-west-edges-far.xml" }
    FileInstancing { id: westFarLights; source: "junction-west-lights-far.xml" }
    FileInstancing { id: eastFarLights; source: "junction-east-lights-far.xml" }
    property real trafficTime: 0
    property bool trafficAnimated: true
    FrameAnimation { running: world.visible && world.trafficAnimated; onTriggered: world.trafficTime += Math.min(frameTime, .05) }
    PrincipledMaterial { id: earth; lighting: PrincipledMaterial.NoLighting; baseColor: "#142238" }
    PrincipledMaterial { id: road; lighting: PrincipledMaterial.NoLighting; baseColor: "#293c53" }
    PrincipledMaterial { id: marks; lighting: PrincipledMaterial.NoLighting; baseColor: "white" }
    PrincipledMaterial { id: shells; lighting: PrincipledMaterial.NoLighting; baseColor: "#162943"; alphaMode: PrincipledMaterial.Blend; opacity: .46; depthDrawMode: Material.NeverDepthDraw }
    PrincipledMaterial { id: lines; lighting: PrincipledMaterial.NoLighting; baseColor: "#89b9db"; alphaMode: PrincipledMaterial.Blend; opacity: .58; depthDrawMode: Material.NeverDepthDraw }
    Model { source: "#Cube"; x: -28; y: -.22; z: 31; scale: Qt.vector3d(2.4,.002,2.4); materials: [earth] }
    Model { source: "#Cube"; x: 1.4; y: -.10; z: -16; scale: Qt.vector3d(.14,.002,1.16); materials: [road] }
    Model { source: "#Cube"; x: 1.4; y: -.10; z: 90; scale: Qt.vector3d(.14,.002,.68); materials: [road] }
    Model { source: "#Cube"; x: -2; y: -.10; z: 49; scale: Qt.vector3d(1.02,.002,.14); materials: [road] }
    Model { source: "#Cube"; instancing: junctionRoad; materials: [marks] }
    Model { source: "#Cube"; instancing: junctionShell; materials: [shells] }
    Model { source: "#Cube"; instancing: junctionEdge; materials: [lines] }
    Model { source: "#Cube"; instancing: junctionLight; materials: [marks] }
    Repeater3D {
        model: 6
        delegate: Node {
            required property int index
            readonly property bool farDetail: world.distanceDetail && Math.abs(x-world.driverX)>110
            readonly property int cell: world.westBand+index
            visible: cell >= 0
            x: -74.6 - cell*world.chunkLength
            z: 49
            eulerRotation.y: -90
            Model { source: "#Cube"; y: -.22; scale: Qt.vector3d(1.5,.002,.432); materials: [earth] }
            Model { source: "#Cube"; y: -.10; scale: Qt.vector3d(.14,.002,.432); materials: [road] }
            Model { source: "#Cube"; instancing: westMarks; materials: [marks] }
            Model { source: "#Cube"; instancing: westBuildings; materials: [shells] }
            Model { source: "#Cube"; instancing: parent.farDetail ? westFarEdges : westEdges; materials: [lines] }
            Model { source: "#Cube"; instancing: parent.farDetail ? westFarLights : westLights; materials: [marks] }
        }
    }
    Repeater3D {
        model: world.route.turnLeft ? 6 : 0
        delegate: Node {
            required property int index
            readonly property bool farDetail: world.distanceDetail && Math.abs(x-world.driverX)>110
            readonly property int cell: world.eastBand+index
            visible: cell >= 0
            x: 70.6 + cell*world.chunkLength
            z: 49
            eulerRotation.y: 90
            Model { source: "#Cube"; y: -.22; scale: Qt.vector3d(1.5,.002,.432); materials: [earth] }
            Model { source: "#Cube"; y: -.10; scale: Qt.vector3d(.14,.002,.432); materials: [road] }
            Model { source: "#Cube"; instancing: westMarks; materials: [marks] }
            Model { source: "#Cube"; instancing: westBuildings; materials: [shells] }
            Model { source: "#Cube"; instancing: parent.farDetail ? westFarEdges : westEdges; materials: [lines] }
            Model { source: "#Cube"; instancing: parent.farDetail ? eastFarLights : eastLights; materials: [marks] }
        }
    }

    // Three deliberately simple voxel silhouettes. No vehicle feed or imported car textures.
    component TrafficCar: Node {
        id: trafficCar
        property color paint: "#728fe2"
        PrincipledMaterial { id: rubber; lighting: PrincipledMaterial.NoLighting; baseColor: "#111a27" }
        Model { source: "#Cube"; y: .18; z: 1.06; scale: Qt.vector3d(.0186,.0036,.0059); castsShadows: false; materials: [rubber] }
        Model { source: "#Cube"; y: .18; z: -1.06; scale: Qt.vector3d(.0186,.0036,.0059); castsShadows: false; materials: [rubber] }
        Model { source: "#Cube"; y: .43; scale: Qt.vector3d(.0174,.0061,.037); castsShadows: false; materials: PrincipledMaterial { baseColor: trafficCar.paint; roughness: .48 } }
        Model { source: "#Cube"; y: .87; z: -.15; scale: Qt.vector3d(.0138,.0048,.0189); castsShadows: false; materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: "#283851" } }
        Model { source: "#Cube"; y: .46; z: -1.86; scale: Qt.vector3d(.014,.0008,.00045); castsShadows: false; materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: "#ff5d70" } }
        Model { source: "#Cube"; y: .46; z: 1.86; scale: Qt.vector3d(.014,.0007,.00045); castsShadows: false; materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: "#ffffe7" } }
    }
    // Same-lane car continues straight rather than mirroring the Lucid's turn.
    TrafficCar {
        objectName: "simulatedLeadVehicle"
        z: world.scenario.active ? world.scenario.leadZ : 16 + world.travel(world.trafficTime, 17.1, 2.2, .8)
        visible: z < 120
        paint: "#7398e8"
    }
    TrafficCar {
        objectName: "simulatedPassingVehicle"
        x: -3.58
        z: world.scenario.active ? Math.min(world.scenario.queueHeadPosition-1.6, -6 + 9.2*world.scenario.elapsed) + 13*world.scenario.greenAge : -13 + world.travel(world.trafficTime, 22.0, 1.6, .9)
        visible: z < 120
        paint: "#719d9b"
    }
    TrafficCar {
        objectName: "simulatedAvenueTraffic"
        x: 4.65
        z: world.scenario.active ? 83 - ((20 + world.scenario.greenAge*11) % 114) : 85-((50+world.travel(world.trafficTime, 11, 2, .53))%114)
        eulerRotation.y: 180
        paint: "#bba5d6"
    }
    TrafficCar {
        objectName: "simulatedCrossStreetTraffic"
        x: world.scenario.active ? world.scenario.crossX : world.driverX + 26 - ((world.driverX + 76 - world.travel(world.trafficTime, 10.2, 1.7, .65)) % 132 + 132) % 132
        visible: !world.scenario.active || world.scenario.crossing
        z: 53.6
        eulerRotation.y: 90
        paint: "#d9a77c"
    }
    TrafficCar {
        objectName: "streetCrossFollower"
        visible: world.scenario.secondCrossing
        x: world.scenario.secondCrossX; z: 53.6; eulerRotation.y: 90
        paint: "#759dba"
    }
    TrafficCar {
        objectName: "streetOncomingFollower"
        visible: world.scenario.active
        x: 4.65
        z: 88 - (13 * world.scenario.opposingTravelTime % 112)
        eulerRotation.y: 180
        paint: "#947bb0"
    }
    Repeater3D {
        model: world.scenario.active ? 3 : 0
        delegate: TrafficCar {
            required property int index
            objectName: "streetWestTraffic"+index
            readonly property int branchSign: world.route.turnLeft ? -1 : 1
            readonly property real bound: Math.min(-21,world.driverX*branchSign+25)
            readonly property real pathX: -36-index*19 + (index===1 ? 12 : -13-index)*world.trafficTime
            x: branchSign*(bound - ((bound-pathX)%138 + 138)%138)
            z: 49 + branchSign*(index===1 ? 4.8 : -3.4)
            eulerRotation.y: branchSign*(index===1 ? 90 : -90)
            paint: index===1 ? "#8faca9" : index===2 ? "#c58a72" : "#899bc3"
        }
    }
    Node {
        objectName: "streetSignal"
        visible: world.scenario.active
        x: -5.3; z: 43.1
        Model { source: "#Cube"; y: 1.75; scale: Qt.vector3d(.0016,.035,.0016); materials: [lines] }
        Model { source: "#Cube"; x: 1.95; y: 3.47; scale: Qt.vector3d(.04,.0012,.0012); materials: [lines] }
        Model { source: "#Cube"; x: 3.7; y: 3.14; scale: Qt.vector3d(.0044,.009,.0034); materials: [earth] }
        Model {
            source: "#Cube"; x: 3.7; y: 3.39; z: -.18; scale: Qt.vector3d(.0031,.002,.001)
            materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: world.scenario.red ? "#ff6559" : "#643536" }
        }
        Model {
            source: "#Cube"; x: 3.7; y: 2.89; z: -.18; scale: Qt.vector3d(.0031,.002,.001)
            materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: !world.scenario.red ? "#66ffd0" : "#294a48" }
        }
    }
    Model {
        visible: world.scenario.active
        source: "#Cube"; y: .012; z: world.scenario.stopLine
        scale: Qt.vector3d(.032,.00024,.00155)
        materials: [marks]
    }
}