pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import QtQuick3D
import QtMultimedia
import "CarAsset" as Vehicle

ApplicationWindow {
    id: app
    width: 1440; height: 780; minimumWidth: 1050; minimumHeight: 640
    visible: true; color: "#090e1a"
    title: "Sakura GT"
    Component.onCompleted: if (canPreviewPark) parkPreviewOrbit.restart()
    readonly property alias vehicleAsset: car
    readonly property alias blueprintScene: city
    readonly property alias navigationRoute: routeModel
    property bool sceneAvailable: true
    property bool cinematicGrade: false
    property bool economicalParkEdges: false
    property bool cityDistanceDetail: false
    property int reflectionMode: 3
    property bool sakuraReflectionPolish: true
    property bool contactShadowEnabled: true
    property real gradeStrength: 1.0
    property bool freezeScene: false
    property bool gradeBenchExternalMotion: false
    property real gradeBenchOrbit: 0
    property real parkedOrbitYaw: 0
    property bool parkSweepActive: false
    property real parkSweep: 1
    readonly property bool badgeArrival: Qt.application.arguments.indexOf("--badge-arrival") >= 0
    readonly property real badgeArrivalWeight: badgeArrival && parkSweepActive
        ? easeAir(.24,.56,parkSweep)*(1-easeAir(.67,1,parkSweep)) : 0
    readonly property real badgeArrivalSeconds: 3.35
    readonly property vector3d badgeArrivalTarget: Qt.vector3d(0,.67,2.24+parkOffset)
    function projectBadgeViewport(): vector3d { return stage.mapFrom3DScene(badgeArrivalTarget) }
    property real parkRoll: 1
    property real parkRollStart: 0
    property bool parkHasRolled: false
    property real parkVeil: 0
    readonly property real parkRollDistance: 3.2
    readonly property int parkRollDuration: 1300
    readonly property real displaySpeed: parked && parkSweepActive
        ? 7200*parkRollDistance/parkRollDuration*Math.sqrt(Math.max(0,1-parkRoll)) : speed
    readonly property real parkOffset: -parkRollDistance*(1-parkRoll)
    property real incomingParkYaw: 0
    property real incomingParkPitch: -11
    property real incomingParkDistance: 15.8
    property real incomingParkFov: 30
    readonly property real parkNearDistance: Math.min(incomingParkDistance,7.7)
    readonly property real parkFitFov: 2*Math.atan(Math.tan(incomingParkFov*Math.PI/360)*incomingParkDistance/parkNearDistance)*180/Math.PI
    property real parkYawBias: 0
    readonly property alias parkCameraRig: rig
    readonly property alias parkCameraLens: lens
    function prepareParkSweep(): void {
        const relative = rig.eulerRotation.y-drivePose.eulerRotation.y
        incomingParkYaw=((relative+180)%360+360)%360-180
        incomingParkPitch=rig.eulerRotation.x
        incomingParkDistance=lens.z
        incomingParkFov=lens.fieldOfView
        parkYawBias=360*Math.round((incomingParkYaw-36)/360)
        parkSweep=0
        parkRoll=0
        parkRollStart=wheelTravel
        parkHasRolled=true
        parkSweepActive=true
        cameraMode="Wide"
    }
    function finishParkSweep(): void {
        parkArrival.stop()
        parkRoll=1
        parkSweep=1
        parkSweepActive=false
    }
    function blendPark(a: real,b: real): real {
        return a+(b-a)*(badgeArrival ? easeAir(0,.57,parkSweep) : parkSweep)
    }
    FrameAnimation {
        id: badgeArrivalClock
        running: app.badgeArrival && app.parkSweepActive && app.parked
        onTriggered: {
            // A stalled render must not advance several visible camera poses in one frame.
            const p=Math.min(1,app.parkSweep+Math.min(frameTime,.024)/app.badgeArrivalSeconds)
            const rollT=Math.min(1,p*app.badgeArrivalSeconds*1000/app.parkRollDuration)
            app.parkRoll=1-(1-rollT)*(1-rollT)
            app.parkSweep=p
            if (p>=1) app.parkSweepActive=false
        }
    }
    // Briefly veil the scene swap; wheel travel and the camera settle independently.
    SequentialAnimation {
        id: parkHandoff
        NumberAnimation { target: app; property: "parkVeil"; to: 1; duration: 185; easing.type: Easing.InQuad }
        ScriptAction {
            script: {
                app.prepareParkSweep()
                street.active=false
                app.gear="P"
                app.speed=0
                if (!app.badgeArrival) parkArrival.restart()
            }
        }
        NumberAnimation { target: app; property: "parkVeil"; to: 0; duration: 420; easing.type: Easing.OutCubic }
    }
    function cancelParkHandoff(): void {
        if (parkHandoff.running) parkHandoff.stop()
        parkVeil=0
        if (parkSweepActive) finishParkSweep()
    }
    ParallelAnimation {
        id: parkArrival
        NumberAnimation { target: app; property: "parkSweep"; from: 0; to: 1; duration: 1830; easing.type: Easing.InOutCubic }
        NumberAnimation { target: app; property: "parkRoll"; from: 0; to: 1; duration: app.parkRollDuration; easing.type: Easing.OutQuad }
        onFinished: app.parkSweepActive=false
    }
    onFocusDoorChanged: if (parkSweepActive && focusDoor >= 0) finishParkSweep()
    onInspectCabinChanged: if (parkSweepActive && inspectCabin) finishParkSweep()
    readonly property bool canPreviewPark: canExplore && cameraMode === "Wide"
        && overlay.page === "" && !overlay.doorMarkers && !inspectCabin && focusDoor < 0 && !freezeScene && !gradeBenchExternalMotion && !parkSweepActive && !airflowCameraUsing
    onCanPreviewParkChanged: {
        if (canPreviewPark) parkPreviewOrbit.restart()
        else { parkPreviewOrbit.stop(); parkedOrbitYaw = 0 }
    }
    SequentialAnimation {
        id: parkPreviewOrbit
        PauseAnimation { duration: 750 }
        NumberAnimation { target: app; property: "parkedOrbitYaw"; to: 2.8; duration: 2250; easing.type: Easing.InOutSine }
        NumberAnimation { target: app; property: "parkedOrbitYaw"; to: -2.4; duration: 3000; easing.type: Easing.InOutSine }
        NumberAnimation { target: app; property: "parkedOrbitYaw"; to: 0; duration: 1800; easing.type: Easing.InOutSine }
    }
    readonly property alias gradeRenderStats: stage.renderStats

    property string gear: "P"
    property string styleMode: "Comfort"
    property string cameraMode: "Wide"
    property bool parked: gear === "P"
    readonly property bool canExplore: parked && !parkSweepActive && Math.abs(speed) < .05
    property bool inspectCabin: false
    property bool cabinAirflow: false
    property real cabinAim: 0
    readonly property bool airflowCabinView: cabinAirflow && canExplore && inspectCabin
    property real airflowCameraTravel: 0
    property vector3d airflowStartEye: Qt.vector3d(5.3,2.38,7.3)
    property real airflowStartYaw: 36
    property real airflowStartPitch: -11
    property real airflowStartFov: 30
    readonly property bool airflowCameraUsing: parked && (airflowCabinView || airflowCameraTravel > .0001)
    readonly property bool airflowCameraSettled: airflowCabinView && airflowCameraTravel > .9999 && !airflowCameraMove.running
    readonly property real cabinLightMix: easeAir(.65,1,airflowCameraTravel)
    readonly property real airflowCanopy: airflowCameraUsing ? easeAir(.36,.66,airflowCameraTravel)*(1-easeAir(.91,1,airflowCameraTravel)) : 0
    readonly property bool cabinFlowActive: airflowCameraSettled && fan > 0 && visible && sceneAvailable
    onAirflowCabinViewChanged: {
        if (airflowCabinView) {
            if (airflowCameraTravel <= .0001) {
                airflowStartEye = lens.scenePosition
                airflowStartYaw = rig.eulerRotation.y
                airflowStartPitch = rig.eulerRotation.x
                airflowStartFov = lens.fieldOfView
            }
            moveAirflowCamera(1)
        } else if (parked) moveAirflowCamera(0)
    }
    onParkedChanged: if (!parked) {
        airflowCameraMove.stop()
        airflowCameraTravel = 0
    }
    function easeAir(a: real, b: real, t: real): real {
        const u=Math.max(0,Math.min(1,(t-a)/(b-a)))
        return u*u*(3-2*u)
    }
    function airMix(a: real,b: real,t: real): real { return a+(b-a)*t }
    function airflowEye(t: real): vector3d {
        if (t <= .56) {
            const start=airflowStartEye
            const u=easeAir(0,.56,t)
            const a0=Math.atan2(start.x,start.z)
            const rear=Math.PI
            const r=airMix(Math.hypot(start.x,start.z),2.85,u)
            const angle=airMix(a0,rear,u)
            return Qt.vector3d(Math.sin(angle)*r,airMix(start.y,2.06,u),Math.cos(angle)*r)
        }
        const u=easeAir(.56,.82,t)
        const d=easeAir(.74,1,t)
        return Qt.vector3d(0,airMix(2.06,1.145,d),airMix(-2.85,-.69,u))
    }
    function moveAirflowCamera(next: real): void {
        airflowCameraMove.stop()
        const distance=Math.abs(next-airflowCameraTravel)
        if (distance<.0001) { airflowCameraTravel=next; return }
        airflowCameraMove.from=airflowCameraTravel
        airflowCameraMove.to=next
        airflowCameraMove.duration=Math.max(150,Math.round((next>0 ? 1080 : 810)*distance))
        airflowCameraMove.start()
    }
    NumberAnimation {
        id: airflowCameraMove
        target: app; property: "airflowCameraTravel"
        easing.type: Easing.Linear
    }
    property bool openFrontLeft: false
    property bool openFrontRight: false
    property bool openRearLeft: false
    property bool openRearRight: false
    readonly property var doorKeys: ["openFrontLeft", "openRearLeft", "openFrontRight", "openRearRight"]
    property int lastTappedDoor: -1
    readonly property int focusDoor: {
        if (!canExplore || inspectCabin) return -1
        const opened = [openFrontLeft, openRearLeft, openFrontRight, openRearRight]
        if (opened[lastTappedDoor]) return lastTappedDoor
        return opened.indexOf(true)
    }
    function toggleParkDoor(index: int): void {
        if (!canExplore || inspectCabin || index < 0 || index >= doorKeys.length) return
        const key = doorKeys[index]
        app[key] = !app[key]
        if (app[key]) lastTappedDoor = index
    }
    function pickDoor(x: real, y: real): int {
        let hit = stage.pick(x,y).objectHit
        while (hit) {
            const match = /(?:root_)?boneDoor(LF|LR|RF|RR)_/i.exec(hit.objectName || "")
            if (match) return ["LF","LR","RF","RR"].indexOf(match[1].toUpperCase())
            hit = hit.parent
        }
        return -1
    }

    function closeDoors(): void {
        openFrontLeft = false; openFrontRight = false; openRearLeft = false; openRearRight = false
    }
    function leaveExploration(): void { cabinAirflow = false; inspectCabin = false; closeDoors() }
    property bool assistants: true
    property bool lights: true
    property bool headlightEffects: true
    property bool headlightHaze: true
    property bool localLampGlow: true
    readonly property alias headlightRigForTest: headlightRig
    readonly property alias findLampView: stage
    property bool hazards: false
    property bool locked: true
    property bool hud: true
    property bool braking: false
    readonly property alias streetDemo: street
    readonly property int trafficWarning: gear === "D" ? street.warning(routeModel.metersDriven,speed) : 0
    property bool nextStreetLeft: false
    function startStreetDemo(): void {
        cancelParkHandoff()
        if (parked && parkHasRolled) wheelTravel=parkRollStart+parkRollDistance*parkRoll
        routeModel.turnLeft = app.nextStreetLeft
        app.nextStreetLeft = !app.nextStreetLeft
        braking=false; speed=0
        routeModel.restart()
        city.resetTraffic()
        street.start()
        cameraMode="Wide"
        leaveExploration()
        locked=true
        gear="D"
    }
    property bool defrost: false
    property bool heated: false
    property int target: 64
    property int leftTemp: 22
    property int rightTemp: 22
    property int fan: 2
    property int routeIndex: 0
    property real speed: 0
    // Distance from the route is the wheel phase source, including reverse and red-light stops.
    property real wheelTravel: 0
    readonly property real wheelCurveBlend: {
        const s = routeModel.metersDriven
        const enter = Math.max(0, Math.min(1, (s-routeModel.entry+2.6)/3.3))
        const leave = Math.max(0, Math.min(1, (routeModel.exit+2.1-s)/3.0))
        const t = Math.min(enter,leave)
        return t*t*(3-2*t)
    }
    function frontWheelAngle(side: real): real {
        if (parked) return -13*Math.max(0, (parkRoll-.75)/.25)
        const turnRadius = routeModel.radius - side * routeModel.turnSign * .85
        return routeModel.turnSign * Math.atan(2.965 / turnRadius) * 180 / Math.PI * wheelCurveBlend
    }
    property real distance: 0
    property real trip: 12.4
    property bool hazardPhase: false
    readonly property var routes: ["Cedar Lakeside", "Neon District", "Harbor Avenue"]
    readonly property int rangeKm: 412 + (styleMode === "Eco" ? 18 : styleMode === "Sport" ? -24 : 0) - (fan * 2 + (defrost ? 10 : 0) + (heated ? 5 : 0))
    readonly property string worldName: parked ? "SAKURA SANCTUARY" : "NEON CITY"
    function chooseGear(g: string): void {
        if (g === "P") {
            if (!parked && !parkHandoff.running) parkHandoff.restart()
            return
        }
        cancelParkHandoff()
        if (gear === g) return
        street.active=false
        if (parked && parkHasRolled) wheelTravel=parkRollStart+parkRollDistance*parkRoll
        if (parked) { routeModel.turnLeft=false; routeModel.restart(); city.resetTraffic() }
        leaveExploration(); locked=true; gear=g
    }
    Timer { interval: 380; repeat: true; running: app.hazards; onTriggered: app.hazardPhase = !app.hazardPhase }
    FrameAnimation {
        running: !app.gradeBenchExternalMotion && (Math.abs(app.speed) > .02 || (!app.braking && (app.gear === "D" || app.gear === "R")))
        onTriggered: {
            const dt = Math.min(frameTime, .05)
            const movingAllowed = Math.max(Math.abs(car.lfSwing),Math.abs(car.rfSwing),Math.abs(car.lrSwing),Math.abs(car.rrSwing)) < .2
            const aim = app.braking || !movingAllowed ? 0 : app.gear === "D" ? Math.min(app.target,routeModel.speedLimit,street.speedLimit(routeModel.metersDriven)) : app.gear === "R" ? -Math.min(14, app.target) : 0
            let rate = app.braking ? 135 : app.styleMode === "Sport" ? 70 : app.styleMode === "Eco" ? 29 : 48
            if (street.active && !app.braking) rate = aim < app.speed ? 18 : 12; if (app.parked) rate = 160
            const delta = Math.max(-rate * dt, Math.min(rate * dt, aim - app.speed))
            app.speed = Math.abs(app.speed + delta) < .02 ? 0 : app.speed + delta
            if (!app.parked) {
                app.distance = ((app.distance - app.speed * dt / 3.6) % city.chunkLength + city.chunkLength) % city.chunkLength
                app.trip += Math.abs(app.speed) * dt / 3600
                let ds=app.speed*dt/3.6
                if (street.red && app.gear === "D" && routeModel.metersDriven + ds >= street.stopPosition) {
                    ds=Math.max(0,street.stopPosition-routeModel.metersDriven)
                    app.speed=0
                }
                const priorMeters = routeModel.metersDriven
                routeModel.advance(ds,dt)
                app.wheelTravel += routeModel.metersDriven - priorMeters
                street.step(routeModel.metersDriven,app.speed,dt,!routeModel.turnLeft || routeModel.pastTurn)
            }
        }
    }

    View3D {
        id: stage
        visible: app.sceneAvailable
        transform: Translate { x: app.cinematicGrade ? -2*stage.width : -overlay.streetSceneShift }
        objectName: "nativeVoxelScene"
        anchors.fill: parent
        anchors.rightMargin: overlay.stableMapViewport ? 0 : overlay.streetViewportInset
        camera: app.airflowCameraUsing ? airflowLens : lens
        environment: SceneEnvironment {
            backgroundMode: SceneEnvironment.Color
            clearColor: app.parked ? "#201a37" : "#101c38"
            antialiasingMode: SceneEnvironment.MSAA; antialiasingQuality: app.parked && app.economicalParkEdges ? SceneEnvironment.Medium : SceneEnvironment.High

            probeExposure: app.airMix(1.68,.78,app.cabinLightMix)
            probeOrientation: Qt.vector3d(0, 12, 0)
            tonemapMode: SceneEnvironment.TonemapModeAces
        }
        Node {
            id: rig
            x: app.airMix(drivePose.x + (app.focusDoor < 0 ? 0 : app.focusDoor < 2 ? .18 : -.18),app.badgeArrivalTarget.x,app.badgeArrivalWeight)
            z: app.airMix(drivePose.z + (app.focusDoor < 0 ? 0 : app.focusDoor % 2 === 0 ? .31 : -.44),app.badgeArrivalTarget.z,app.badgeArrivalWeight)
            Behavior on x { enabled: app.parked && !app.parkSweepActive; NumberAnimation { duration: 720; easing.type: Easing.InOutCubic } }
            Behavior on z { enabled: app.parked && !app.parkSweepActive; NumberAnimation { duration: 720; easing.type: Easing.InOutCubic } }
            y: app.airMix(.63,app.badgeArrivalTarget.y,app.badgeArrivalWeight)
            eulerRotation.x: app.parked && app.parkSweepActive ? app.airMix(app.blendPark(app.incomingParkPitch,-11) - 24*Math.sin(Math.PI*app.parkSweep),-21,app.badgeArrivalWeight) : app.inspectCabin ? -62 : app.cameraMode === "Top" ? -65 : app.cameraMode === "Chase" ? -14 : -11
            eulerRotation.y: app.parked && app.parkSweepActive ? app.airMix(app.blendPark(app.incomingParkYaw,36+app.parkYawBias),11+app.parkYawBias,app.badgeArrivalWeight) : app.inspectCabin ? 32+app.parkYawBias : app.cameraMode === "Chase" ? 162 + (app.parked ? 0 : routeModel.cameraYaw) : app.cameraMode === "Front" ? 5 + (app.parked ? 0 : routeModel.cameraYaw) : app.parked ? (app.parkYawBias + (app.focusDoor < 0 ? (overlay.doorMarkers ? 59 : 36) + app.gradeBenchOrbit + app.parkedOrbitYaw : [49,61,-42,-56][app.focusDoor])) : -162 + routeModel.cameraYaw
            Behavior on eulerRotation.x { enabled: !app.parkSweepActive; NumberAnimation { duration: 540; easing.type: Easing.InOutCubic } }
            Behavior on eulerRotation.y { enabled: app.parked && !app.gradeBenchExternalMotion && !parkPreviewOrbit.running && !app.parkSweepActive; NumberAnimation { duration: 540; easing.type: Easing.InOutCubic } }
            PerspectiveCamera {
                id: lens
                z: app.parked && app.parkSweepActive ? app.airMix(app.blendPark(app.parkNearDistance,9.2),2.24,app.badgeArrivalWeight) : app.inspectCabin ? 7.4 : app.cameraMode === "Top" ? 11.6 : app.cameraMode === "Chase" ? 10.1 : app.parked ? (app.focusDoor >= 0 ? 9.6 : overlay.doorMarkers ? 9.65 : 9.2) : 15.8
                fieldOfView: app.parked && app.parkSweepActive ? app.airMix(app.blendPark(app.parkFitFov,30),34,app.badgeArrivalWeight) : app.inspectCabin ? 36 : app.cameraMode === "Top" ? 32 : 30
                clipNear: .1; clipFar: 115
                Behavior on z { enabled: !app.parkSweepActive; NumberAnimation { duration: 540; easing.type: Easing.InOutCubic } }
            }
        }
        DirectionalLight { eulerRotation: Qt.vector3d(-42,-33,0); brightness: .66; color: "#fff5eb" }
        DirectionalLight { eulerRotation: Qt.vector3d(-43,143,0); brightness: app.airMix(.33,.08,app.cabinLightMix); color: "#c5e0ff" }

        JunctionCity { id: city; objectName: "voxelBlueprintCity"; visible: !app.parked; driverX: drivePose.x; route: routeModel; scenario: street; trafficAnimated: !app.freezeScene; distanceDetail: app.cityDistanceDetail }
        SakuraPark { visible: app.parked; weatherMode: overlay.cabinWeather || "Blossom"; lampGlowEnabled: app.localLampGlow; animate: visible && app.visible && !app.freezeScene }

        Node {
            id: drivePose
            x: app.parked ? 0 : routeModel.pose.x
            z: app.parked ? app.parkOffset : routeModel.pose.z
            eulerRotation.y: app.parked ? 0 : routeModel.pose.yaw
        Model {
            source: "#Rectangle"; y: app.parked ? .009 : .016; eulerRotation.x: -90
            visible: app.contactShadowEnabled; castsShadows: false; castsReflections: false
            scale: Qt.vector3d(.0395,.0632,1)
            materials: PrincipledMaterial {
                lighting: PrincipledMaterial.NoLighting
                baseColorMap: Texture { source: "assets/SakuraGT_Contact_Shadow.png"; generateMipmaps: true; mipFilter: Texture.Linear }
                alphaMode: PrincipledMaterial.Blend; opacity: app.parked ? .88 : .84; depthDrawMode: Material.NeverDepthDraw
            }
        }
        Loader3D {
            active: app.reflectionMode === 2
            y: 1.05
            sourceComponent: Component {
                ReflectionProbe {
                    quality: ReflectionProbe.Low
                    refreshMode: ReflectionProbe.EveryFrame
                    timeSlicing: ReflectionProbe.IndividualFaces
                    boxSize: Qt.vector3d(15, 8, 24)
                    parallaxCorrection: false
                }
            }
        }
        PerspectiveCamera {
            id: airflowLens
            objectName: "airflowCabinCamera"
            position: app.airflowEye(app.airflowCameraTravel)
            eulerRotation: Qt.vector3d(
                app.airMix(app.airMix(app.airflowStartPitch,-25,app.easeAir(0,.56,app.airflowCameraTravel)),-14,app.easeAir(.63,1,app.airflowCameraTravel)),
                app.airMix(app.airflowStartYaw,180,app.easeAir(0,.56,app.airflowCameraTravel)),0)
            fieldOfView: app.airMix(app.airflowStartFov,62,app.easeAir(.18,.95,app.airflowCameraTravel))
            clipNear: .045
            clipFar: 115
        }
        Vehicle.PreviewSedan {
            id: car; objectName: "originalLucidAsset"; y: .07
            wheelTravel: app.parked && app.parkHasRolled ? app.parkRollStart+app.parkRollDistance*app.parkRoll : app.wheelTravel
            frontWheelSteerLF: app.frontWheelAngle(1)
            frontWheelSteerRF: app.frontWheelAngle(-1)
            Behavior on frontWheelSteerLF { enabled: app.parkSweepActive || !app.parked && routeModel.metersDriven < 1; NumberAnimation { duration: 280; easing.type: Easing.InOutCubic } }
            Behavior on frontWheelSteerRF { enabled: app.parkSweepActive || !app.parked && routeModel.metersDriven < 1; NumberAnimation { duration: 280; easing.type: Easing.InOutCubic } }
            environmentReflectionMode: app.reflectionMode
            sakuraReflection: app.parked
            sakuraExteriorReflection: app.sakuraReflectionPolish && app.parked && !app.inspectCabin && !app.airflowCameraUsing
            headlightPower: app.headlightEffects ? headlightRig.intensity : 1
            headlightPrototype: app.headlightEffects
            lampGlint: app.localLampGlow
            lfOpen: app.canExplore && app.openFrontLeft
            rfOpen: app.canExplore && app.openFrontRight
            lrOpen: app.canExplore && app.openRearLeft
            rrOpen: app.canExplore && app.openRearRight
            canopyOpen: app.airflowCanopy
            roofCut: !app.airflowCameraUsing && app.canExplore && app.inspectCabin ? 1 : 0
            Behavior on roofCut { enabled: !app.airflowCameraUsing; NumberAnimation { duration: 460; easing.type: Easing.InOutCubic } }
        }

        SpotLight {
            scope: car
            position: Qt.vector3d(.40, 1.37, -.28)
            eulerRotation: Qt.vector3d(-15, 154, 0)
            color: "#ffe6dd"; brightness: 1.20 * app.cabinLightMix
            coneAngle: 60; innerConeAngle: 38
            constantFade: 1; linearFade: 0; quadraticFade: 1.5
            castsShadow: false
        }
        PointLight {
            scope: car
            position: Qt.vector3d(0, 1.04, .45)
            color: app.leftTemp >= 24 ? "#ffb5ce" : "#b3f1df"
            brightness: (.04 + .18 * app.fan/5) * app.cabinLightMix
            constantFade: 1; linearFade: 0; quadraticFade: 3
            castsShadow: false
        }

        SakuraGTHeadlights {
            id: headlightRig; objectName: "horizonHeadlights"
            park: app.parked; camera: stage.camera; localGlow: app.localLampGlow
            enabledLights: app.lights && app.headlightEffects; hazeEnabled: app.headlightHaze
        }
        SpotLight {
            visible: app.lights && !app.parked && !app.headlightEffects
            position: Qt.vector3d(0, .64, 2.45)
            eulerRotation: Qt.vector3d(-13,180,0)
            color: "#d8efff"; brightness: 17; coneAngle: 73; innerConeAngle: 29
            quadraticFade: 2.8
        }
        PointLight {
            visible: !app.parked && (app.braking || (app.hazards && app.hazardPhase))
            position: Qt.vector3d(0,.24,-2.62); color: app.braking ? "#ff2948" : "#ff9f3c"
            brightness: 8; quadraticFade: 4
        }
        }
        // A restrained moving glint shares four materials across all lane markers.
        Node {
            id: markerPulse
            readonly property var palette: [marker0,marker1,marker2,marker3]
            function tint(phase: int): color {
                const f=.89+.11*Math.cos(city.trafficTime*5.2-phase*Math.PI/2)
                return app.trafficWarning === 2 ? Qt.rgba(f,.25*f,.24*f,1) : street.red ? Qt.rgba(.92*f,.62*f,.35*f,1) : Qt.rgba(.29*f,.81*f,.87*f,1)
            }
            PrincipledMaterial { id: marker0; lighting: PrincipledMaterial.NoLighting; baseColor: markerPulse.tint(0) }
            PrincipledMaterial { id: marker1; lighting: PrincipledMaterial.NoLighting; baseColor: markerPulse.tint(1) }
            PrincipledMaterial { id: marker2; lighting: PrincipledMaterial.NoLighting; baseColor: markerPulse.tint(2) }
            PrincipledMaterial { id: marker3; lighting: PrincipledMaterial.NoLighting; baseColor: markerPulse.tint(3) }
        }
        Repeater3D {
            model: 20
            delegate: Model {
                required property int index
                visible: app.assistants && !app.parked && (!street.red || sample < Math.min(street.stopLine,street.leadZ-2.2))
                source: "#Cube"
                readonly property real sample: routeModel.metersDriven + 3 + Math.floor(index / 2) * 1.34
                position: routeModel.marker(sample,index % 2 === 0 ? -1.23 : 1.23)
                eulerRotation.y: routeModel.at(sample).yaw
                scale: Qt.vector3d(.0044,.00032,.0075)
                materials: [markerPulse.palette[Math.floor(index/2)%4]]
            }
        }
    }

    ShaderEffect {
        objectName: "horizonScreenGrade"
        transform: Translate { x: -overlay.streetSceneShift }
        anchors.fill: parent
        anchors.rightMargin: overlay.stableMapViewport ? 0 : overlay.streetViewportInset
        visible: app.sceneAvailable && app.cinematicGrade
        blending: false
        property var source: stage
        property vector4d controls: Qt.vector4d(app.gradeStrength,.38,.175,1)
        fragmentShader: "assets/sakura-gt-grade.frag.qsb"
    }
    Shortcut { sequence: "F7"; onActivated: app.reflectionMode = app.reflectionMode === 3 ? 0 : 3 }
    Shortcut { sequence: "F8"; onActivated: app.cinematicGrade = !app.cinematicGrade }

    readonly property var mediaLibrary: [ {title:"Local demo audio", artist:"Local file", subtitle:"Optional local WAV", file:"demo.wav", art:""} ]
    property int selectedMedia: 0
    readonly property alias mediaPlayerForTest: player
    function selectMedia(index: int): void {
        if (index<0 || index>=mediaLibrary.length) return
        if (selectedMedia!==index) {
            player.stop()
            selectedMedia=index
        }
        if (String(player.source).length) player.play()
    }
    MediaPlayer {
        id: player
        source: typeof previewAudioAvailable !== "undefined" && previewAudioAvailable ? "assets/"+app.mediaLibrary[app.selectedMedia].file : ""; loops: MediaPlayer.Infinite
        audioOutput: AudioOutput { volume: .22 }
    }

    // Keyboard shifter is a simulator input, not a component of the customer cockpit.
    Shortcut { sequence: "P"; onActivated: app.chooseGear("P") }
    Shortcut { sequence: "R"; onActivated: app.chooseGear("R") }
    Shortcut { sequence: "N"; onActivated: app.chooseGear("N") }
    Shortcut { sequence: "D"; onActivated: app.chooseGear("D") }
    JunctionRoute { id: routeModel }
    StreetScenario { id: street; turnEntry: routeModel.entry }
    Rectangle {
        objectName: "sanctuaryArrivalVeil"
        anchors.fill: parent
        color: "#161121"
        opacity: app.parkVeil
        visible: opacity > 0
    }

    SakuraGTPerspectiveAirflow {
        objectName: "sanctuaryShaderAirflow"
        anchors.fill: parent
        projectionView: stage
        shotReady: app.airflowCameraSettled && stage.visible
        frozen: app.freezeScene
        steer: app.cabinAim
        driverRoutes: Qt.vector3d(app.cabinFlowActive ? app.fan/5 : 0, 0, 0)
        passengerRoutes: driverRoutes
        driverTemp: app.leftTemp
        passengerTemp: app.leftTemp
    }

    Item {
        id: aimHandle
        objectName: "cabinAirflowAim"
        visible: app.cabinFlowActive && projected.z > 0
        z: 1
        width: 48; height: 48
        property vector3d projected: Qt.vector3d(0, 0, -1)
        function track(): void {
            projected = stage.mapFrom3DScene(Qt.vector3d(-app.cabinAim * .31, .98, -.08))
        }
        Connections { target: app; function onCabinFlowActiveChanged() { if (app.cabinFlowActive) aimHandle.track() } }
        x: projected.x - width / 2
        y: projected.y - height / 2
        Connections {
            target: app
            function onCabinAimChanged() { if (app.cabinFlowActive) aimHandle.track() }
            function onWidthChanged() { if (app.cabinFlowActive) Qt.callLater(aimHandle.track) }
            function onHeightChanged() { if (app.cabinFlowActive) Qt.callLater(aimHandle.track) }
        }
        Rectangle {
            anchors.centerIn: parent
            width: 32; height: 25; radius: 8
            color: aimTouch.containsMouse || aimTouch.pressed ? "#d92a5152" : "#b4192a2b"
            border.color: "#87bfd1ca"
            Text { anchors.centerIn: parent; text: "‹ · ›"; color: "#e5fff2"; font.pixelSize: 13; font.bold: true }
        }
        Accessible.role: Accessible.Slider
        Accessible.name: "Aim cabin airflow"
        Accessible.description: "Drag horizontally to aim the vents"
        MouseArea {
            id: aimTouch
            anchors.fill: parent
            hoverEnabled: true
            preventStealing: true
            cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real startX: 0
            property real startAim: 0
            onPressed: function(mouse) {
                aimHandle.forceActiveFocus()
                startX = mapToItem(app.contentItem, mouse.x, mouse.y).x
                startAim = app.cabinAim
            }
            onPositionChanged: function(mouse) {
                if (pressed)
                    app.cabinAim = Math.max(-1, Math.min(1, startAim + (mapToItem(app.contentItem, mouse.x, mouse.y).x - startX) / 92))
            }
        }
        Keys.onLeftPressed: app.cabinAim = Math.max(-1, app.cabinAim - .2)
        Keys.onRightPressed: app.cabinAim = Math.min(1, app.cabinAim + .2)
    }
    SakuraGTCockpit {
        id: overlay
        objectName: "horizonCockpit"
        anchors.fill: parent
        carUi: app; route: routeModel; scene: stage
        musicPlaying: player.playbackState === MediaPlayer.PlayingState
        musicPosition: player.position
        musicDuration: player.duration
        mediaMuted: player.audioOutput.muted
        onToggleMute: player.audioOutput.muted = !player.audioOutput.muted
        mediaTracks: app.mediaLibrary
        currentMediaIndex: app.selectedMedia
        onTrackMedia: function(index) { app.selectMedia(index) }
        onSeekMusic: function(fraction) { if(player.seekable && isFinite(fraction)) player.position=Math.round(player.duration*Math.max(0,Math.min(1,fraction))) }
        onToggleMusic: player.playbackState === MediaPlayer.PlayingState ? player.pause() : player.play()
    }
}






