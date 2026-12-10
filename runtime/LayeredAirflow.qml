pragma ComponentBehavior: Bound
import QtQuick

import SakuraLab 1.0

Item {
    id: lab
    anchors.fill: parent
    z: 2
    property Item gradeLayer: null
    property Item cockpitUi: null
    function findScreenGrade(item: Item, name: string): Item {
        if (!item || item === lab) return null
        if (item.objectName === name) return item
        for (let k=0;k<item.children.length;k++){
            const found=findScreenGrade(item.children[k],name)
            if(found) return found
        }
        return null
    }
    onParentChanged: if (parent) { lab.gradeLayer=lab.findScreenGrade(parent,"horizonScreenGrade"); lab.cockpitUi=lab.findScreenGrade(parent,"horizonCockpit") }
    property bool sanctuaryNightGrade: true
    readonly property bool nightCabin: sanctuaryNightGrade && host.cinematicGrade && host.parked &&
        host.inspectCabin && !host.airflowCameraUsing
    readonly property bool nightRain: sanctuaryNightGrade && host.cinematicGrade && host.parked &&
        !host.inspectCabin && !host.airflowCameraUsing && host.focusDoor < 0 &&
        !!cockpitUi && cockpitUi.cabinWeather === "Rain"
    property bool sanctuaryEdgeFade: true
    property bool horizonFade: true
    property bool driveEdgeFade: true
    property bool deepDriveFade: true
    readonly property bool driveEdgeActive: driveEdgeFade && !host.parked && host.cinematicGrade
    readonly property bool sanctuaryEdgeActive: sanctuaryEdgeFade && host.parked &&
        !host.inspectCabin && !host.airflowCameraUsing && host.cinematicGrade
    Binding {
        target: lab.gradeLayer
        property: "fragmentShader"
        value: String(labUrl) + (lab.nightCabin ? "sanctuary-interior-grade.frag.qsb" : lab.nightRain ? "sanctuary-rain-grade.frag.qsb" : lab.driveEdgeActive ? (lab.deepDriveFade ? "neon-city-defined.frag.qsb" : "neon-city-balanced.frag.qsb") : ((lab.horizonFade && host.sanctuaryKeyActive === 2 && host.focusDoor < 0) ? "sanctuary-horizon.frag.qsb" : "sanctuary-edge.frag.qsb"))
        when: lab.gradeLayer !== null && (lab.nightCabin || lab.nightRain || lab.sanctuaryEdgeActive || lab.driveEdgeActive)
        restoreMode: Binding.RestoreBindingOrValue
    }

    Binding {
        target: sanctuaryBackdropMaterial
        property: "baseColor"
        value: "#a99bad"
        when: host.sanctuaryKeyActive === 2
        restoreMode: Binding.RestoreBindingOrValue
    }

    property bool doubleGlow: true
    readonly property bool glowActive: doubleGlow && host.parked &&
        !host.inspectCabin && !host.airflowCameraUsing && host.localLampGlow
    Repeater {
        model: lanternGlowMaterials
        delegate: Item {
            id: lantern
            required property var modelData
            Binding {
                target: lantern.modelData; property: "fragmentShader"
                value: String(labUrl)+"LanternDoubleGlow.frag"; when: lab.glowActive
                restoreMode: Binding.RestoreBindingOrValue
            }
        }
    }
    Repeater {
        model: headlampGlowMaterials
        delegate: Item {
            id: headlamp
            required property var modelData
            Binding {
                target: headlamp.modelData; property: "fragmentShader"
                value: String(labUrl)+"HeadlampDoubleGlow.frag"; when: lab.glowActive
                restoreMode: Binding.RestoreBindingOrValue
            }
        }
    }

    property vector3d vent: Qt.vector3d(0,0,-1)
    readonly property bool inCabin: host.airflowCameraSettled

    readonly property bool styleBuild: flow.stylePreset !== undefined
    readonly property bool fourVentBuild: flow.outletCount !== undefined

    property var outletsProjected: []
    property real outletsLeft: 0
    property real outletsTop: 0
    property real outletsWidth: 0
    readonly property bool showFour: outletsProjected.length===4
    function locateFour(): void {
        const points=[
            sceneView.mapFrom3DScene(Qt.vector3d(.68,.759,.66)),
            sceneView.mapFrom3DScene(Qt.vector3d(.113,.749,.708)),
            sceneView.mapFrom3DScene(Qt.vector3d(-.127,.749,.708)),
            sceneView.mapFrom3DScene(Qt.vector3d(-.58,.755,.672))
        ]
        if (points.some(p=>p.z<=0)) {lab.outletsProjected=[];return}
        const pad=lab.height*.125
        const w=points[3].x-points[0].x+2*pad
        if(w<=2*pad){lab.outletsProjected=[];return}
        const left=points[0].x-pad
        const top=Math.min(...points.map(p=>p.y))-lab.height*.045
        lab.outletsLeft=left;lab.outletsTop=top;lab.outletsWidth=w
        lab.outletsProjected=points.map(p=>Qt.vector2d((p.x-left)/w,(p.y-top)/(lab.height*.40)))
    }
    Binding {
        target: flow
        property: "outlets"
        when: lab.showFour
        value: lab.outletsProjected
    }

    function locate(): void {
        if(inCabin){vent=sceneView.mapFrom3DScene(Qt.vector3d(.113,.749,.708)); lab.locateFour()}
    }
    onInCabinChanged: if(inCabin) Qt.callLater(lab.locate)
    onWidthChanged: if(inCabin) Qt.callLater(lab.locate)
    onHeightChanged: if(inCabin) Qt.callLater(lab.locate)
    Binding {
        target: baselineFlow
        property: "visible"
        value: false
        when: true
        restoreMode: Binding.RestoreBindingOrValue
    }
    FluidView {
        id: flow
        objectName: "stage2LiveFluid"
        visible: running
        running: lab.inCabin && lab.showFour && host.fan>0 && lab.vent.z>0
        fan: host.fan/5
        aim: host.cabinAim
        temperature: host.leftTemp
        seat: true
        width: lab.showFour ? lab.outletsWidth : lab.height*.54
        height: lab.height*.40
        x: lab.showFour ? lab.outletsLeft : lab.vent.x-width*.5
        y: lab.showFour ? lab.outletsTop : lab.vent.y-height*.12
    }

    Binding { target: host; property: "liveFluidNight"; value: true }
    FrameAnimation {
        running: flow.running
        onTriggered: flow.presentFrame()
    }
    Timer {
        interval: 550
        running: Qt.application.arguments.indexOf("--airflow-preview") >= 0
        onTriggered: { lab.cockpitUi.toggleSanctuaryAirflow(); host.fan=4 }
    }
    Timer {
        interval: 1900
        running: Qt.application.arguments.indexOf("--camera-options-qa") >= 0
        onTriggered: {
            const exit=lab.findScreenGrade(lab.cockpitUi,"sanctuaryExterior")
            const inside=lab.findScreenGrade(lab.cockpitUi,"horizonLookInside")
            const top=lab.findScreenGrade(lab.cockpitUi,"cabinTop")
            if (!exit || !inside || top) { console.warn("SAKURA_CAMERA_OPTIONS_FAIL"); return }
            inside.activated()
            const i=host.inspectCabin && host.cameraMode === "Wide"
            exit.activated()
            const e=!host.inspectCabin && host.cameraMode === "Wide"
            console.warn("SAKURA_CAMERA_OPTIONS",i,e)
        }
    }
}
