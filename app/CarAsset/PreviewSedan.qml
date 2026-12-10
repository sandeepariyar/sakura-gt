import QtQuick
import QtQuick3D
Node {
    id: car
    property int environmentReflectionMode: 3
    property bool sakuraReflection: true
    property bool sakuraExteriorReflection: false
    readonly property int reflectionAccent: environmentReflectionMode !== 3 ? 0
        : sakuraReflection ? (sakuraExteriorReflection ? 4 : 1) : 2
    readonly property vector3d frontBadgeAnchor: Qt.vector3d(0,.63,2.24)
    property real wheelTravel: 0
    property real frontWheelSteerLF: 0
    property real frontWheelSteerRF: 0
    property real headlightPower: 1
    property bool headlightPrototype: false
    property bool lampGlint: false
    property bool lfOpen: false
    property bool rfOpen: false
    property bool lrOpen: false
    property bool rrOpen: false
    property real roofCut: 0
    property real canopyOpen: 0
    readonly property real lfSwing: lfOpen ? 50 : 0
    readonly property real rfSwing: rfOpen ? 50 : 0
    readonly property real lrSwing: lrOpen ? 50 : 0
    readonly property real rrSwing: rrOpen ? 50 : 0
    PrincipledMaterial { id: paint; baseColor: "#e5dedc"; metalness: .30; roughness: .27; clearcoatAmount: .88 }
    PrincipledMaterial { id: glass; baseColor: "#222036"; metalness: .22; roughness: .13; clearcoatAmount: 1 }
    PrincipledMaterial { id: leather; baseColor: "#ac8064"; roughness: .76 }
    PrincipledMaterial { id: rim; baseColor: "#5e656b"; metalness: .75; roughness: .32 }
    PrincipledMaterial { id: tire; baseColor: "#18171a"; roughness: .88 }
    PrincipledMaterial { id: lamp; baseColor: "#fff2dd"; emissiveFactor: Qt.vector3d(1,.75,.48).times(car.headlightPower) }
    Model { source: "#Sphere"; y: .49; scale: Qt.vector3d(.020,.0086,.047); materials: [paint] }
    Model { source: "#Sphere"; y: .47; z: 1.65; scale: Qt.vector3d(.019,.007,.0155); materials: [paint] }
    Model { source: "#Sphere"; y: 1.02+car.canopyOpen*.5; x: car.canopyOpen*.82; z: -.14; scale: Qt.vector3d(.016,.0082,.027); visible: car.roofCut<.5; materials: [glass] }
    Model { source: "#Cube"; y: .88; z: .70; scale: Qt.vector3d(.0138,.0028,.0032); materials: [tire] }
    Repeater3D {
        model: 4
        delegate: Node {
            id: wheel
            required property int index
            x: index<2 ? .86 : -.86
            z: index%2===0 ? 1.43 : -1.42
            y: .33
            eulerRotation.y: index%2===0 ? (index<2 ? car.frontWheelSteerLF : car.frontWheelSteerRF) : 0
            Node {
                eulerRotation.x: car.wheelTravel*174
                Model { source: "#Cylinder"; eulerRotation.z: 90; scale: Qt.vector3d(.0065,.0029,.0065); materials: [tire] }
                Model { source: "#Cylinder"; x: wheel.index<2 ? .15 : -.15; eulerRotation.z: 90; scale: Qt.vector3d(.0045,.0005,.0045); materials: [rim] }
            }
        }
    }
    Repeater3D {
        model: 4
        delegate: Node {
            id: door
            required property int index
            x: index<2 ? .82 : -.82
            z: index%2===0 ? .98 : -.12
            y: .69
            eulerRotation.y: (index<2 ? -1 : 1)*[car.lfSwing,car.lrSwing,car.rfSwing,car.rrSwing][index]
            Behavior on eulerRotation.y { NumberAnimation { duration: 360; easing.type: Easing.InOutCubic } }
            Model { source: "#Cube"; z: -.31; scale: Qt.vector3d(.0016,.0048,.0071); materials: [paint] }
            Model { source: "#Cube"; x: door.index<2 ? -.43 : .43; y: .17; z: -.43; scale: Qt.vector3d(.0043,.0036,.0032); materials: [leather] }
        }
    }
    Repeater3D {
        model: 2
        delegate: Model {
            required property int index
            source: "#Sphere"; x: index===0 ? .55 : -.55; y: .62; z: 2.26
            scale: Qt.vector3d(.0065,.0008,.0012); materials: [lamp]
        }
    }
}