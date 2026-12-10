pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
Node {
 id: park
 objectName: "sakuraParkScene"
 property bool animate: true
 property bool lampGlowEnabled: true
 property string weatherMode: "Blossom"
 readonly property bool raining: weatherMode === "Rain"

 property bool rainEnhancement: true
 Shortcut { sequence: "F5"; enabled: park.visible && park.raining; onActivated: park.rainEnhancement = !park.rainEnhancement }
 PrincipledMaterial { id: wetPaver; baseColor: "#929bac"; roughness: .57; specularAmount: .27 }
 FileInstancing { id: rainLandings; source: "RainLandings.xml" }
 Model {
    objectName: "rainStreakBatch"
    visible: park.raining && park.rainEnhancement
    source: "#Cube"; instancing: rainLandings
    castsShadows: false; receivesShadows: false; castsReflections: false
    materials: CustomMaterial {
        shadingMode: CustomMaterial.Unshaded
        cullMode: Material.NoCulling
        sourceBlend: CustomMaterial.SrcAlpha; destinationBlend: CustomMaterial.OneMinusSrcAlpha
        depthDrawMode: Material.NeverDepthDraw
        property real phase: park.rainPhase
        vertexShader: "RainStreak.vert"
        fragmentShader: "RainStreak.frag"
    }
 }
 Model {
    objectName: "rainSplashBatch"
    visible: park.raining && park.rainEnhancement
    source: "#Rectangle"; instancing: rainLandings
    castsShadows: false; receivesShadows: false; castsReflections: false
    materials: CustomMaterial {
        shadingMode: CustomMaterial.Unshaded
        cullMode: Material.NoCulling
        sourceBlend: CustomMaterial.SrcAlpha; destinationBlend: CustomMaterial.OneMinusSrcAlpha
        depthDrawMode: Material.NeverDepthDraw
        property real phase: park.rainPhase
        vertexShader: "RainSplash.vert"
        fragmentShader: "RainSplash.frag"
    }
 }

 property real rainPhase: 0
 FrameAnimation {
     running: park.animate && park.raining
     onTriggered: park.rainPhase = (park.rainPhase + Math.min(frameTime,.05)*1.44) % 1
 }
    Model {
        source: "#Rectangle"
        visible: park.lampGlowEnabled
        castsShadows: false; receivesShadows: false; castsReflections: false
        instancing: FileInstancing { source: "../app/sakura-lamp-halos.xml" }
        materials: CustomMaterial {
        shadingMode: CustomMaterial.Unshaded
        cullMode: Material.NoCulling
        sourceBlend: CustomMaterial.SrcAlpha
        destinationBlend: CustomMaterial.One
        sourceAlphaBlend: CustomMaterial.Zero
        destinationAlphaBlend: CustomMaterial.One
        depthDrawMode: Material.NeverDepthDraw
        property color glowTint: "#ffc389"
        property real power: .36
        vertexShader: "../app/LanternBillboard.vert"
        fragmentShader: "../app/LocalLampGlow.frag"
    }
    }
    Model {
        source: "#Rectangle"
        visible: park.lampGlowEnabled
        castsShadows: false; receivesShadows: false; castsReflections: false
        instancing: FileInstancing { source: "../app/sakura-lamp-pools.xml" }
        materials: CustomMaterial {
        shadingMode: CustomMaterial.Unshaded
        cullMode: Material.NoCulling
        sourceBlend: CustomMaterial.SrcAlpha
        destinationBlend: CustomMaterial.One
        sourceAlphaBlend: CustomMaterial.Zero
        destinationAlphaBlend: CustomMaterial.One
        depthDrawMode: Material.NeverDepthDraw
        property color glowTint: "#ffc28a"
        property real power: .38
        property real wetness: park.raining && park.rainEnhancement ? 1 : 0
        vertexShader: "../app/LocalLampInstances.vert"
        fragmentShader: "RainWetLamp.frag"
    }
    }
 property real phase: 0
 FrameAnimation { running: park.animate; onTriggered: park.phase = (park.phase + Math.min(frameTime, .05)*.64) % 6.283185 }
 PrincipledMaterial { id: parkBlocks; baseColor: "white"; roughness: .8 }
 PrincipledMaterial { id: gravel; baseColor: park.raining ? "#394858" : "#45455b"; roughness: park.raining ? .62 : .96 }
 // Extended terrain, uneven stone clusters and the transposed original cherry tree.
 FileInstancing { id: groveGeometry; source: "../app/sakura-geometry.xml" }
 FileInstancing { id: groveOutlines; source: "../app/sakura-outlines.xml" }
 PrincipledMaterial { id: terrainBase; lighting: PrincipledMaterial.NoLighting; baseColor: park.raining ? "#202839" : "#252437" }
 PrincipledMaterial { id: ink; lighting: PrincipledMaterial.NoLighting; baseColor: "white" }
 Model { source: "#Cube"; y: -.58; scale: Qt.vector3d(1.08,.005,1.2); materials: [terrainBase] }
 Model { source: "#Cube"; instancing: groveGeometry; materials: [parkBlocks] }
 Model { objectName: "windshieldBlossomGrove"; source: "#Cube"; castsShadows: false; castsReflections: false; instancing: FileInstancing { source: "../app/sakura-windshield-grove.xml" }
     materials: [parkBlocks] }
 Model { source: "#Cube"; instancing: groveOutlines; materials: [ink] }
 // Tiny blossoms stand above the blocks, rather than looking like colored rocks.
 FileInstancing { id: stoneBlooms; source: "../app/sakura-stone-blooms.xml" }
 Model { source: "#Cube"; instancing: stoneBlooms; materials: [parkBlocks] }
 FileInstancing { id: pavers; source: "../app/sakura-pavers.xml" }
 FileInstancing { id: paverJoins; source: "../app/sakura-paver-joins.xml" }
 // Recessed bedding under the pavers keeps the lower terrain continuous.
 Model { source: "#Cube"; y: -.447; scale: Qt.vector3d(.105,.0084,.239); materials: [gravel] }
 Model { source: "#Cube"; instancing: pavers; materials: [park.raining && park.rainEnhancement ? wetPaver : parkBlocks] }
 Model { source: "#Cube"; instancing: paverJoins; materials: [ink] }
 Model { source: "#Cube"; materials: [parkBlocks]; instancing: InstanceList { instances: [
InstanceListEntry { position: Qt.vector3d(-5,1.5,-2); scale: Qt.vector3d(0.0025,0.03,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(-4.75,3,-2); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-5.302,3.526,-1.723); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-4.95,2.865,-2.568); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-4.556,2.509,-1.421); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-5.876,3.262,-2.155); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-4.114,3.423,-2.564); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-5.314,2.629,-0.831); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-5.631,2.672,-3.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-4.765,3.455,-1.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-5.379,3.21,-1.844); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-4.758,2.49,-2.516); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-4.781,2.921,-1.303); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-5.77,3.53,-2.446); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-3.974,2.942,-2.225); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-5.696,2.485,-1.01); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-5.176,3.19,-3.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-4.809,3.466,-1.839); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-5.41,2.69,-1.983); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-4.596,2.614,-2.402); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-5.034,3.41,-1.271); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-7,1.9,1); scale: Qt.vector3d(0.0025,0.038,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(-6.75,3.8,1); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-7.302,4.326,1.277); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-6.95,3.665,0.432); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-6.556,3.309,1.579); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.876,4.062,0.845); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-6.114,4.223,0.436); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-7.314,3.429,2.169); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.631,3.472,-0.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-6.765,4.255,1.086); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.379,4.01,1.156); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-6.758,3.29,0.484); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-6.781,3.721,1.697); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.77,4.33,0.554); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-5.974,3.742,0.775); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.696,3.285,1.99); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-7.176,3.99,-0.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-6.809,4.266,1.161); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.41,3.49,1.017); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-6.596,3.414,0.598); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.034,4.21,1.729); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-6.4,1.55,-3.35); scale: Qt.vector3d(0.0025,0.031,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(-6.15,3.1,-3.35); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-6.702,3.626,-3.073); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-6.35,2.965,-3.918); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-5.956,2.609,-2.771); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.276,3.362,-3.505); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-5.514,3.523,-3.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-6.714,2.729,-2.181); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.031,2.772,-4.566); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-6.165,3.555,-3.264); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-6.779,3.31,-3.194); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-6.158,2.59,-3.866); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-6.181,3.021,-2.653); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.17,3.63,-3.796); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-5.374,3.042,-3.575); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.096,2.585,-2.36); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-6.576,3.29,-4.709); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-6.209,3.566,-3.189); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-6.81,2.79,-3.333); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-5.996,2.714,-3.752); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-6.434,3.51,-2.621); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-7.5,2.1,-5); scale: Qt.vector3d(0.0025,0.042,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(-7.25,4.2,-5); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-7.802,4.726,-4.723); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.45,4.065,-5.568); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-7.056,3.709,-4.421); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-8.376,4.462,-5.155); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-6.614,4.623,-5.564); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-7.814,3.829,-3.831); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-8.131,3.872,-6.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-7.265,4.655,-4.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.879,4.41,-4.844); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-7.258,3.69,-5.516); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-7.281,4.121,-4.303); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-8.27,4.73,-5.446); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-6.474,4.142,-5.225); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-8.196,3.685,-4.01); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-7.676,4.39,-6.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-7.309,4.666,-4.839); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-7.91,3.89,-4.983); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-7.096,3.814,-5.402); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-7.534,4.61,-4.271); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(4.5,1.5,-5); scale: Qt.vector3d(0.0025,0.03,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(4.75,3,-5); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },

InstanceListEntry { position: Qt.vector3d(4.198,3.526,-4.723); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(4.55,2.865,-5.568); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(4.944,2.509,-4.421); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(3.624,3.262,-5.155); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(5.386,3.423,-5.564); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(4.186,2.629,-3.831); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(3.869,2.672,-6.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(4.735,3.455,-4.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(4.121,3.21,-4.844); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(4.742,2.49,-5.516); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(4.719,2.921,-4.303); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(3.73,3.53,-5.446); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(5.526,2.942,-5.225); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(3.804,2.485,-4.01); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(4.324,3.19,-6.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(4.691,3.466,-4.839); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(4.09,2.69,-4.983); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(4.904,2.614,-5.402); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(4.466,3.41,-4.271); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(6.3,2,-1); scale: Qt.vector3d(0.0025,0.04,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(6.55,4,-1); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(5.998,4.526,-0.723); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(6.35,3.865,-1.568); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(6.744,3.509,-0.421); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(5.424,4.262,-1.155); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(7.186,4.423,-1.564); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(5.986,3.629,0.169); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(5.669,3.672,-2.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(6.535,4.455,-0.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(5.921,4.21,-0.844); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(6.542,3.49,-1.516); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(6.519,3.921,-0.303); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(5.53,4.53,-1.446); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(7.326,3.942,-1.225); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(5.604,3.485,-0.01); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(6.124,4.19,-2.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(6.491,4.466,-0.839); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(5.89,3.69,-0.983); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(6.704,3.614,-1.402); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(6.266,4.41,-0.271); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(8.5,1.75,2); scale: Qt.vector3d(0.0025,0.035,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(8.75,3.5,2); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(8.198,4.026,2.277); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(8.55,3.365,1.432); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(8.944,3.009,2.579); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(7.624,3.762,1.845); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(9.386,3.923,1.436); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(8.186,3.129,3.169); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(7.869,3.172,0.784); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(8.735,3.955,2.086); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(8.121,3.71,2.156); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(8.742,2.99,1.484); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(8.719,3.421,2.697); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(7.73,4.03,1.554); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(9.526,3.442,1.775); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(7.804,2.985,2.99); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(8.324,3.69,0.641); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(8.691,3.966,2.161); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(8.09,3.19,2.017); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(8.904,3.114,1.598); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(8.466,3.91,2.729); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-10,2.5,7); scale: Qt.vector3d(0.0025,0.05,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(-9.75,5,7); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-10.302,5.526,7.277); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-9.95,4.865,6.432); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-9.556,4.509,7.579); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-10.876,5.262,6.845); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-9.114,5.423,6.436); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-10.314,4.629,8.169); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-10.631,4.672,5.784); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-9.765,5.455,7.086); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-10.379,5.21,7.156); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-9.758,4.49,6.484); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-9.781,4.921,7.697); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-10.77,5.53,6.554); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-8.974,4.942,6.775); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-10.696,4.485,7.99); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-10.176,5.19,5.641); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-9.809,5.466,7.161); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-10.41,4.69,7.017); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-9.596,4.614,6.598); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-10.034,5.41,7.729); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(9,2.4,-7); scale: Qt.vector3d(0.0025,0.048,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(9.25,4.8,-7); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(8.698,5.326,-6.723); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(9.05,4.665,-7.568); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(9.444,4.309,-6.421); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(8.124,5.062,-7.155); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(9.886,5.223,-7.564); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(8.686,4.429,-5.831); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(8.369,4.472,-8.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(9.235,5.255,-6.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(8.621,5.01,-6.844); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },

InstanceListEntry { position: Qt.vector3d(9.242,4.29,-7.516); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(9.219,4.721,-6.303); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(8.23,5.33,-7.446); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(10.026,4.742,-7.225); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(8.304,4.285,-6.01); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(8.824,4.99,-8.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(9.191,5.266,-6.839); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(8.59,4.49,-6.983); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(9.404,4.414,-7.402); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(8.966,5.21,-6.271); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-11,2.6,-8); scale: Qt.vector3d(0.0025,0.052000000000000005,0.0025); color: "#5b3752" },
InstanceListEntry { position: Qt.vector3d(-10.75,5.2,-8); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-11.302,5.726,-7.723); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-10.95,5.065,-8.568); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-10.556,4.709,-7.421); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-11.876,5.462,-8.155); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-10.114,5.623,-8.564); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-11.314,4.829,-6.831); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-11.631,4.872,-9.216); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-10.765,5.655,-7.914); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-11.379,5.41,-7.844); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-10.758,4.69,-8.516); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-10.781,5.121,-7.303); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-11.77,5.73,-8.446); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-9.974,5.142,-8.225); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-11.696,4.685,-7.01); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-11.176,5.39,-9.359); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#dd74b1" },
InstanceListEntry { position: Qt.vector3d(-10.809,5.666,-7.839); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#f194cf" },
InstanceListEntry { position: Qt.vector3d(-11.41,4.89,-7.983); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ae4b89" },
InstanceListEntry { position: Qt.vector3d(-10.596,4.814,-8.402); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#ffc0e4" },
InstanceListEntry { position: Qt.vector3d(-11.034,5.61,-7.271); scale: Qt.vector3d(0.0072,0.0052,0.0072); color: "#c769aa" },
InstanceListEntry { position: Qt.vector3d(-4.4,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(-2.8,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(-2,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(-1.2,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(-0.4,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(0.4,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(1.2,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(2,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(2.8,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(3.6,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(4.4,0.025,-5); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(-4.4,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(-2.8,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(-2,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(-1.2,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(-0.4,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(0.4,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(1.2,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(2,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(2.8,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(3.6,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#79637b" },
InstanceListEntry { position: Qt.vector3d(4.4,0.025,-3.9); scale: Qt.vector3d(0.0066,0.00055,0.0099); color: "#665c78" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,-10); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,-10); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,-10); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,-10); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,-7); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,-7); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,-7); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,-7); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,-4); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,-4); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,-4); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,-4); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,-1); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,-1); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,-1); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,-1); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,2); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,2); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,2); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,2); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,5); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,5); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,5); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,5); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,8); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,8); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,8); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,8); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.32,11); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(-3.6,0.69,11); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" },
InstanceListEntry { position: Qt.vector3d(3.6,0.32,11); scale: Qt.vector3d(0.0014,0.0064,0.0014); color: "#3d3b52" },
InstanceListEntry { position: Qt.vector3d(3.6,0.69,11); scale: Qt.vector3d(0.0025,0.00135,0.0025); color: "#f7ad83" }
] } }
 Repeater3D {
   model: park.raining ? (park.rainEnhancement ? 0 : 42) : 24
   delegate: Model {
     required property int index
     source: "#Cube"
     x: -7.5 + (index*3.13)%15 + (park.raining ? .9*dropPhase : .35*Math.sin(park.phase + index))
     readonly property real dropPhase: (index*.61803+park.rainPhase)%1
     y: park.raining ? .25+4.8*(1-dropPhase) : .35 + (index*.75)%4 + .25*Math.sin(park.phase*2 + index)
     z: -6 + (index*2.69)%13
     eulerRotation.z: park.raining ? 10 : park.phase * 57 + 20*index
     scale: park.raining ? Qt.vector3d(.00011,.0015,.00011) : Qt.vector3d(.00045,.00016,.00045)
     materials: PrincipledMaterial { lighting: PrincipledMaterial.NoLighting; baseColor: park.raining ? "#9abac9" : "#f5b0d7" }
   }
 }
}
