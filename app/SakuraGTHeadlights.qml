pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
Node {
    id: lighting
    required property Camera camera
    required property bool park
    required property bool enabledLights
    property bool hazeEnabled: true
    property bool localGlow: true
    Repeater3D {
        model: 2
        delegate: Model {
            required property int index
            visible: lighting.localGlow && lighting.intensity > .002
            source: "#Rectangle"
            x: index === 0 ? -.66 : .66
            y: .57; z: 2.27
            eulerRotation.y: index === 0 ? -24 : 24
            scale: Qt.vector3d(.0092,.0047,1)
            castsShadows: false; receivesShadows: false; castsReflections: false
            materials: CustomMaterial {
        shadingMode: CustomMaterial.Unshaded
        cullMode: Material.NoCulling
        sourceBlend: CustomMaterial.SrcAlpha
        destinationBlend: CustomMaterial.One
        sourceAlphaBlend: CustomMaterial.Zero
        destinationAlphaBlend: CustomMaterial.One
        depthDrawMode: Material.NeverDepthDraw
        property color glowTint: lighting.tint
        property real power: lighting.intensity * (lighting.park ? .38 : .32)
        vertexShader: "HeadlampBillboard.vert"
        fragmentShader: "FrontLampGlow.frag"
    }
        }
    }
    property bool sustainedHaze: false // for repeatable visual and GPU tests
    property real hazeEnvelope: 0
    readonly property real hazeWeight: hazeEnabled && park ? (sustainedHaze ? 1 : hazeEnvelope) : 0
    function replayWelcomeHaze(): void {
        if (park && enabledLights) hazeMoment.restart()
        else { hazeMoment.stop(); hazeEnvelope = 0 }
    }
    SequentialAnimation {
        id: hazeMoment
        PropertyAction { target: lighting; property: "hazeEnvelope"; value: 1 }
        PauseAnimation { duration: 2400 }
        NumberAnimation { target: lighting; property: "hazeEnvelope"; to: 0; duration: 950; easing.type: Easing.InOutSine }
    }
    readonly property real intensity: welcome
    property real welcome: 0
    readonly property color tint: park ? "#ffe0c5" : "#c2eaff"
    Component.onCompleted: { welcome = enabledLights ? 1 : 0; replayWelcomeHaze() }
    onEnabledLightsChanged: { if (!enabledLights) sequence.stop(); welcome = enabledLights ? 1 : 0; replayWelcomeHaze() }
    onParkChanged: {
        replayWelcomeHaze()
        if (park && enabledLights) sequence.restart()
        else { sequence.stop(); welcome = enabledLights ? 1 : 0; replayWelcomeHaze() }
    }
    Behavior on welcome { enabled: !sequence.running; NumberAnimation { duration: 400; easing.type: Easing.InOutSine } }
    SequentialAnimation {
        id: sequence
        PropertyAction { target: lighting; property: "welcome"; value: 0 }
        PauseAnimation { duration: 100 }
        NumberAnimation { target: lighting; property: "welcome"; to: 1; duration: 620; easing.type: Easing.OutCubic }
    }
    Model {
        objectName: "headlightGroundWash"
        visible: lighting.intensity > .002
        source: "#Rectangle"
        y: lighting.park ? .034 : .045
        z: lighting.park ? 4.10 : 7.24
        eulerRotation.x: -90
        scale: lighting.park ? Qt.vector3d(.043,.036,1) : Qt.vector3d(.071,.098,1)
        castsShadows: false; receivesShadows: false; castsReflections: false
        materials: CustomMaterial {
            cullMode: Material.NoCulling
            shadingMode: CustomMaterial.Unshaded
            sourceBlend: CustomMaterial.SrcAlpha
            destinationBlend: CustomMaterial.One
            sourceAlphaBlend: CustomMaterial.Zero
            destinationAlphaBlend: CustomMaterial.One
            depthDrawMode: Material.NeverDepthDraw
            property color beamTint: lighting.tint
            property real power: lighting.intensity * (lighting.localGlow ? (lighting.park ? .76 : .57) : (lighting.park ? .62 : .45))
            vertexShader: "HeadlightWash.vert"
            fragmentShader: "HeadlightWash.frag"
        }
    }
    Repeater3D {
        model: 2
        delegate: Model {
            id: proxy
            required property int index
            objectName: "headlightHaze" + index
            visible: lighting.hazeWeight * lighting.intensity > .002
            source: "#Cube"
            x: index === 0 ? -.66 : .66
            y: .52; z: 4.06
            eulerRotation.x: 4
            scale: Qt.vector3d(.014,.0074,.033)
            castsShadows: false; receivesShadows: false; castsReflections: false
            materials: CustomMaterial {
                cullMode: Material.BackFaceCulling
            shadingMode: CustomMaterial.Unshaded
                sourceBlend: CustomMaterial.SrcAlpha
                destinationBlend: CustomMaterial.One
            sourceAlphaBlend: CustomMaterial.Zero
            destinationAlphaBlend: CustomMaterial.One
                depthDrawMode: Material.NeverDepthDraw
                property color beamTint: lighting.tint
                property real power: lighting.hazeWeight * lighting.intensity * .40
                property vector3d cameraInProxy: {
                    let modelTransform = proxy.sceneTransform
                    let cameraWorld = lighting.camera.scenePosition
                    return proxy.mapPositionFromScene(cameraWorld).times(.02)
                }
                vertexShader: "HeadlightHaze.vert"
                fragmentShader: "HeadlightHaze.frag"
            }
        }
    }
}
