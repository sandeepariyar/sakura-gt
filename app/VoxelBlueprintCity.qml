pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
Node {
    id: world
    property real distanceMeters: 0
    readonly property real chunkLength: 43.2
    readonly property int architectureCount: shellTable.instanceCount
    readonly property int outlineCount: edgeTable.instanceCount
    FileInstancing { id: shellTable; source: "city-shell.xml"; hasTransparency: true }
    FileInstancing { id: edgeTable; source: "city-edges.xml" }
    FileInstancing { id: lightTable; source: "city-lights.xml" }
    FileInstancing { id: streetTable; source: "city-ledges.xml" }
    FileInstancing { id: tileTable; source: "city-tiles.xml" }
    FileInstancing { id: trafficTable; source: "city-traffic.xml" }
    property real trafficOffset: 0
    FrameAnimation {
        running: world.visible
        onTriggered: world.trafficOffset = (world.trafficOffset + Math.min(frameTime, .05) * 7.5) % world.chunkLength
    }
    PrincipledMaterial { id: groundPaint; lighting: PrincipledMaterial.NoLighting; baseColor: "#111e34" }
    PrincipledMaterial { id: asphalt; baseColor: "#243348"; roughness: .88 }
    PrincipledMaterial { id: shellPaint; lighting: PrincipledMaterial.NoLighting; baseColor: "#162943"; alphaMode: PrincipledMaterial.Blend; opacity: .46; depthDrawMode: Material.NeverDepthDraw }
    PrincipledMaterial { id: edgePaint; lighting: PrincipledMaterial.NoLighting; baseColor: "#89b9db"; alphaMode: PrincipledMaterial.Blend; opacity: .58; depthDrawMode: Material.NeverDepthDraw }
    PrincipledMaterial { id: accents; lighting: PrincipledMaterial.NoLighting; baseColor: "white" }
    Model { source: "#Cube"; x: 5; y: -.142; scale: Qt.vector3d(1.5,.002,2.65); materials: [groundPaint] }
    Model { source: "#Cube"; x: 2.16; y: -.104; scale: Qt.vector3d(.119,.002,2.65); materials: [asphalt] }
    Repeater3D {
        model: 4
        delegate: Node {
            required property int index
            z: world.chunkLength * (index - 2) + world.distanceMeters % world.chunkLength
            Model { source: "#Cube"; instancing: shellTable; materials: [shellPaint] }
            Model { source: "#Cube"; instancing: edgeTable; materials: [edgePaint] }
            Model { source: "#Cube"; instancing: lightTable; materials: [accents] }
            Model { source: "#Cube"; instancing: streetTable; materials: [accents] }
            Model { source: "#Cube"; instancing: tileTable; materials: [accents] }
        }
    }
    Repeater3D {
        model: 4
        delegate: Model {
            required property int index
            z: world.chunkLength * (index - 2) + (world.trafficOffset + world.distanceMeters) % world.chunkLength
            source: "#Cube"; instancing: trafficTable; materials: [accents]
        }
    }
}