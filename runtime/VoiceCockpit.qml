pragma ComponentBehavior: Bound
import QtQuick
import QtQuick3D
import QtQuick.Controls.Basic
import "../app"

Item {
    Timer {
        property int step: 0
        property bool passed: true
        running: Qt.application.arguments.indexOf("--weather-check") >= 0
        interval: 1550; repeat: true
        onTriggered: {
            if (step === 0) {
                passed = passed && weatherGroup.visible
                h.cabinWeather = "Rain"
                h.toggleSanctuaryAirflow()
            } else if (step === 1) {
                passed = passed && !weatherGroup.visible && h.carUi.airflowCameraUsing && h.cabinWeather === "Rain"
                h.toggleSanctuaryAirflow()
            } else if (step === 2) {
                console.warn("SAKURA_WEATHER_CHECK", passed && weatherGroup.visible && !h.carUi.airflowCameraUsing && h.cabinWeather === "Rain")
                stop()
            }
            step++
        }
    }
    id: h
    required property var carUi
    required property var route
    required property View3D scene
    property bool hasPlayedTrack: false
    onMusicPlayingChanged: if (musicPlaying) hasPlayedTrack = true
    property bool musicPlaying
    property real musicPosition
    property real musicDuration
    property bool mediaMuted
    signal toggleMute()
    property var mediaTracks: []
    property int currentMediaIndex: 0
    signal trackMedia(int index)
    signal seekMusic(real fraction)
    signal toggleMusic()
    property string page: ""
    property string cabinWeather: "Blossom"
    readonly property bool sanctuaryHome: carUi.parked && page === ""
    onPageChanged: if (page !== "" && carUi.cabinAirflow) {
        carUi.cabinAirflow = false
        carUi.inspectCabin = false
    }
    function sanctuaryView(view: string): void {
        carUi.cabinAirflow = false
        carUi.inspectCabin = view === "Interior"
        carUi.cameraMode = "Wide"
        doorMarkers = false
    }
    function toggleSanctuaryAirflow(): void {
        const next = !carUi.cabinAirflow
        carUi.closeDoors()
        doorMarkers = false
        carUi.cameraMode = "Wide"
        carUi.inspectCabin = next
        if (next && carUi.fan === 0) carUi.fan = 2
        carUi.cabinAirflow = next
    }
    property bool doorMarkers: false
    readonly property bool parkDoorsOpen: carUi.openFrontLeft || carUi.openFrontRight || carUi.openRearLeft || carUi.openRearRight
    readonly property bool showDetail: page === "Vehicle" || page === "Climate" || page === "Momo"
    readonly property string wantedDetail: showDetail ? page : ""
    property string presentedDetail: ""
    property real detailProgress: 0
    onWantedDetailChanged: syncDetail()
    function syncDetail(): void {
        if (presentedDetail === "" || detailProgress <= .001) {
            presentedDetail = wantedDetail
            if (wantedDetail === "") return
        }
        const target = presentedDetail === wantedDetail ? 1 : 0
        if (detailSlide.running && detailSlide.to === target) return
        detailSlide.stop()
        if (Math.abs(detailProgress-target)<.001) return
        detailSlide.from = detailProgress
        detailSlide.to = target
        detailSlide.duration = Math.max(100, Math.round(285*Math.abs(target-detailProgress)))
        detailSlide.start()
    }
    NumberAnimation {
        id: detailSlide
        target: h
        property: "detailProgress"
        easing.type: Easing.InOutCubic
        onFinished: if (h.detailProgress <= .001) {
            h.presentedDetail = ""
            h.syncDetail()
        }
    }

    property string reply: ""
    readonly property color ink: "#f7f6f7"
    readonly property color soft: "#c5c6cf"
    readonly property color accent: carUi.parked ? "#f5cbdc" : "#b9e8dd"
    readonly property int inset: Math.max(32, width * .045)
    property bool softMapSeam: true
    property bool stableMapViewport: true
    readonly property real streetSceneShift: stableMapViewport ? streetViewportInset*.47 : 0
    readonly property bool mapSplitOpen: page === "Navigation"
    readonly property real splitMapWidth: width >= 1500 ? width*.36 : width*.375
    property real mapSplitProgress: mapSplitOpen ? 1 : 0
    Behavior on mapSplitProgress { NumberAnimation { duration: 360; easing.type: Easing.InOutCubic } }
    // Keep a live image behind the wide map gradient. The 3D edge stops inside the opaque portion.
    readonly property real streetViewportInset: splitMapWidth*mapSplitProgress*(softMapSeam ? .43 : 1)
    readonly property real splitBoundary: width - splitMapWidth*mapSplitProgress
    readonly property real dockY: height - 90
    readonly property bool compactHud: width < 1200
    readonly property int driverHudTop: Math.round(height*.19)
    readonly property int driverHudWidth: compactHud ? 204 : 242
    readonly property int driverHudSpeedBand: compactHud ? 97 : 115
    function openPage(name: string): void {
        page = page === name ? "" : name
        reply = ""
    }
    Connections {
        target: h.carUi
        function onGearChanged() { h.page = ""; h.reply = ""; h.doorMarkers = false }
    }

    Item {
        anchors.fill: parent
        enabled: h.carUi.canExplore && !h.carUi.inspectCabin
                 && h.page === ""
        TapHandler {
            acceptedButtons: Qt.LeftButton
            onTapped: function(point) {
                if (!parent.enabled) return
                for (let i=0;i<doorHotspots.count;i++) {
                    const marker=doorHotspots.itemAt(i)
                    if (marker && marker.visible && marker.contains(marker.mapFromItem(h,point.position.x,point.position.y))) return
                }
                const door = h.carUi.pickDoor(point.position.x, point.position.y)
                if (door < 0) return
                h.carUi.toggleParkDoor(door)
            }
        }
    }

    Rectangle {
        width: Math.min(h.width*.55, 650); height: parent.height; rotation: 180
        opacity: h.sanctuaryHome && h.carUi.canExplore ? (h.carUi.airflowCabinView ? 0 : .38) : 1
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#00070b14" } GradientStop { position: 0.62; color: "#a308101e" } GradientStop { position: 1; color: "#ee080e19" } }
    }
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        height: 110
        gradient: Gradient { GradientStop { position: 0; color: "#cf090d18" } GradientStop { position: 1; color: "#00090d18" } }
    }
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom
        height: 145
        gradient: Gradient { GradientStop { position: 0; color: "#0009101b" } GradientStop { position: .6; color: "#e009101b" } GradientStop { position: 1; color: "#ff090f1a" } }
    }

    SakuraGTWordmark { x: h.inset; y: 33; ink: "#f6b8d0"; accent: "#fff3f8" }
    Text {
        x: (h.splitBoundary-width)/2; y: 37
        visible: !h.sanctuaryHome || h.carUi.airflowCabinView
        text: h.carUi.parked ? "S A K U R A   S A N C T U A R Y" : "N E O N   C I T Y"
        font.pixelSize: 12; font.weight: Font.Medium; color: h.soft
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: h.inset; y: 34
        z: 3; text: "SIMULATION"; font.pixelSize: 11; font.letterSpacing: 2; color: h.soft
    }

    SakuraGTAction {
        objectName: "streetDemoButton"; z: 3
        anchors.right: parent.right
        anchors.rightMargin: h.inset - 10
        y: 49
        label: h.carUi.streetDemo.active ? "Replay street demo" : "Street demo"
        symbol: "media"
        tint: h.accent
        selected: h.carUi.streetDemo.active
        onActivated: { h.page=""; h.reply=""; h.carUi.startStreetDemo() }
    }

    SakuraGTNavigationMap {
        objectName: "miniRouteMap"
        visible: h.page === "" && h.carUi.gear === "D" && h.carUi.trafficWarning < 2 && h.mapSplitProgress<.20
        x: h.width-h.inset-width; y: h.dockY-height-17
        width: Math.min(230,h.width*.205); height: 149
        route: h.route; parked: false; expanded: false
        accent: h.accent; aheadRed: h.carUi.streetDemo.red
        onOpenRequested: h.openPage("Navigation")
    }
    Rectangle {
        objectName: "mapSeamFade"
        visible: h.softMapSeam && h.mapSplitProgress > .001
        width: Math.min(h.width,(h.splitMapWidth+Math.min(235,h.width*.17))*h.mapSplitProgress)
        x: h.width-width; height: h.dockY
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0; color: "#00111925" }
            GradientStop { position: .28; color: "#24111925" }
            GradientStop { position: .47; color: "#a4111925" }
            GradientStop { position: .59; color: "#111925" }
            GradientStop { position: 1; color: "#111925" }
        }
    }
    Rectangle {
        objectName: "navigationZone"
        visible: h.mapSplitProgress > .001
        x: h.splitBoundary; width: h.width-x; height: h.dockY
        color: h.softMapSeam ? "transparent" : "#0c1724"
        clip: true
        Rectangle { visible: !h.softMapSeam; width: 1; height: parent.height; color: "#52647a" }
        SakuraGTNavigationMap {
            id: expandedNav
            objectName: "navigationPage"
            visible: h.mapSplitProgress > .012
            enabled: h.mapSplitOpen
            opacity: Math.max(0,Math.min(1,(h.mapSplitProgress-.12)/.77))
            transform: Translate { x: 18*(1-expandedNav.opacity) }
            x: h.softMapSeam ? Math.min(54,h.width*.038)*h.mapSplitProgress : 1; y: 145
            width: Math.max(1,parent.width-x)
            height: Math.max(100,h.dockY-y-12)
            route: h.route; parked: h.carUi.parked; expanded: true; blendWithScene: h.softMapSeam
            accent: h.accent; aheadRed: h.carUi.streetDemo.red
        }
    }

    Item {
        x: h.inset; y: h.driverHudTop; width: h.driverHudWidth; height: h.driverHudSpeedBand+23
        objectName: "horizonSpeed"
        visible: !h.sanctuaryHome || !h.carUi.canExplore
        FontLoader { id: speedFont; objectName: "speedDisplayFont"; source: "" }
        Text {
            id: speedDigits; objectName: "speedDigits"
            text: String(Math.round(Math.abs(h.carUi.displaySpeed))).padStart(2,"0")
            y: -12; color: h.ink; font.family: speedFont.status === FontLoader.Ready ? speedFont.name : "Bahnschrift"; font.weight: speedFont.status === FontLoader.Ready ? Font.Normal : Font.Medium
            font.pixelSize: h.compactHud ? 91 : 108
        }
        Text {
            objectName: "speedUnits"; x: Math.max(h.compactHud ? 112 : 133,speedDigits.implicitWidth+10); anchors.baseline: speedDigits.baseline; anchors.baselineOffset: -11
            text: "km/h"; font.pixelSize: 15; color: h.soft
        }
        Row {
            y: h.driverHudSpeedBand-9; spacing: 11
            Text { text: h.carUi.parked && h.carUi.parkRoll < 1 ? "D" : h.carUi.gear; color: h.accent; font.pixelSize: 19; font.weight: Font.DemiBold }
            Rectangle { width: 1; height: 17; color: "#6086879b"; anchors.verticalCenter: parent.verticalCenter }
            Text { text: h.carUi.rangeKm + " km range"; color: h.soft; font.pixelSize: 16 }
        }
    }

    Item {
        objectName: "driverRouteHud"; x: h.inset; y: h.driverHudTop+h.driverHudSpeedBand+25; width: h.driverHudWidth; height: 157
        visible: !h.carUi.parked && h.carUi.gear === "D"
        SakuraGTSteppedRule { objectName: "driverSteppedRule"; y: -rise; width: parent.width; insetStep: h.compactHud ? 16 : 20; rise: 5; ink: "#70828d" }
        Text { y: 10; text: h.route.arrow; color: h.accent; font.pixelSize: 31 }
        Text { x: 37; y: 11; objectName: "junctionCue"; text: h.carUi.streetDemo.waiting ? "Stopped" : h.route.pastTurn ? "Straight" : h.route.inTurn ? "Now" : h.route.displayMeters + " m"; color: h.ink; font.pixelSize: h.compactHud ? 25 : 28; font.weight: Font.Medium }
        Text { x: 0; y: 50; width: parent.width; elide: Text.ElideRight; text: h.route.leg.street; color: h.soft; font.pixelSize: 15 }
        Rectangle {
            objectName: "trafficWarningBadge"
            x: 0; y: 93; height: 28; width: warningText.implicitWidth+22; radius: 5
            visible: h.carUi.trafficWarning > 0
            color: h.carUi.trafficWarning===2 ? "#762a32" : "#604521"
            border.color: h.carUi.trafficWarning===2 ? "#fa8e88" : "#dcad6d"
            Accessible.name: warningText.text
            Text {
                id: warningText
                anchors.centerIn: parent
                text: h.carUi.trafficWarning===2 ? "Brake · Closing fast" : "Vehicle ahead · Increase gap"
                color: "#fff3eb"; font.pixelSize: 13; font.weight: Font.DemiBold
            }
        }
        Row {
            y: 123; spacing: 9
            Accessible.name: h.carUi.styleMode + ", lane guides " + (h.carUi.assistants ? "on" : "off")
            Text { objectName: "driveStyleStatus"; text: h.carUi.styleMode; color: h.accent; font.pixelSize: 13; font.weight: Font.DemiBold }
            Rectangle { width: 1; height: 13; color: "#738296"; anchors.verticalCenter: parent.verticalCenter }
            SakuraGTGlyph { name: "lane"; ink: h.carUi.assistants ? h.accent : h.soft; width: 17; height: 17 }
            Text { objectName: "laneGuideStatus"; text: h.carUi.assistants ? "Guides on" : "Guides off"; color: h.soft; font.pixelSize: 13 }
        }
        Text { x: 0; y: 72; objectName: "streetGuidance"; text: h.carUi.streetDemo.waiting ? "Red light · Cross traffic" : h.carUi.streetDemo.red ? "Red light ahead" : h.route.instruction; color: h.carUi.streetDemo.red ? "#ffa9a3" : h.soft; font.pixelSize: 13 }
    }
    Item {
        id: sanctuaryLabel
        x: h.inset; y: h.driverHudTop + 7
        width: h.driverHudWidth; height: 120
        visible: h.sanctuaryHome && h.carUi.canExplore && !h.carUi.airflowCabinView
        Text {
            text: "P  /  PARKED"
            color: "#ffd1e1"; font.pixelSize: 11; font.letterSpacing: 2.8; font.weight: Font.DemiBold
        }
        Text {
            id: sanctuaryHeading
            y: 20; text: "Sakura\nSanctuary"
            color: "#fff1f6"; font.pixelSize: h.compactHud ? 31 : 41
            font.weight: Font.Light; lineHeightMode: Text.FixedHeight; lineHeight: h.compactHud ? 36 : 45
            style: Text.Outline; styleColor: "#191325"
        }
        SakuraGTSteppedRule { objectName: "driverSteppedRule"; id: sanctuaryRule; y: sanctuaryHeading.y+sanctuaryHeading.implicitHeight+12; width: 83; insetStep: 10; rise: 5; ink: "#c5e1a3bf" }
        Text {
            y: sanctuaryRule.y+14
            text: h.carUi.rangeKm + " km of range"; color: "#f6dce9"; font.pixelSize: 14
        }
    }

    Item {
        id: sanctuaryActions
        objectName: "sanctuaryHomeActions"
        anchors.fill: parent
        visible: h.sanctuaryHome && h.carUi.canExplore
        z: 2

        Column {
            id: weatherGroup
            objectName: "sanctuarySceneControls"
            visible: !h.carUi.airflowCameraUsing
            anchors.right: parent.right; anchors.rightMargin: h.inset
            anchors.top: parent.top; anchors.topMargin: 119
            spacing: 5
            Text { text: "SCENE"; color: "#f5c9db"; font.pixelSize: 10; font.letterSpacing: 2.4; anchors.right: parent.right }
            Row {
                spacing: 4
                SceneChoice {
                    objectName: "sanctuaryWeatherBlossom"; label: "Blossoms"; symbol: "\u273f"
                    selected: h.cabinWeather === "Blossom"
                    onActivated: h.cabinWeather = "Blossom"
                }
                SceneChoice {
                    objectName: "sanctuaryWeatherRain"; label: "Rain"; symbol: "\u2602"
                    selected: h.cabinWeather === "Rain"
                    onActivated: h.cabinWeather = "Rain"
                }
            }
        }

        Column {
            id: sanctuaryVehicleControls
            objectName: "sanctuaryVehicleControls"
            x: h.inset; y: h.dockY-height-24
            spacing: 8
            visible: !h.carUi.airflowCameraUsing
            Text { text: "CAR CONTROLS"; color: "#f5c9db"; font.pixelSize: 10; font.letterSpacing: 2.4 }
            Row {
                spacing: 8
                SanctuaryAction {
                    objectName: "horizonExplore"
                    label: h.parkDoorsOpen ? "Close doors" : h.doorMarkers ? "Hide markers" : "Doors"
                    symbol: "door"; selected: h.doorMarkers || h.parkDoorsOpen
                    onActivated: {
                        if (h.parkDoorsOpen) {
                            h.carUi.closeDoors()
                            h.doorMarkers = false
                        } else {
                            const next = !h.doorMarkers
                            h.sanctuaryView("Exterior")
                            h.doorMarkers = next
                        }
                    }
                }
                SanctuaryAction {
                    objectName: "cabinAirflowToggle"; label: "Airflow"; symbol: "climate"
                    onActivated: h.toggleSanctuaryAirflow()
                }
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: h.dockY-72; color: "#fff0f8"; font.pixelSize: 14
            text: "Tap a door on the car"
            visible: h.doorMarkers && !h.carUi.inspectCabin && !h.parkDoorsOpen
        }
        Column {
            objectName: "sanctuaryViewControls"
            anchors.right: parent.right; anchors.rightMargin: h.inset
            y: h.dockY-height-24
            spacing: 7
            visible: !h.carUi.airflowCameraUsing
            Text { text: "CAMERA"; color: "#f5c9db"; font.pixelSize: 10; font.letterSpacing: 2.4; anchors.right: parent.right }
            Row {
                spacing: 4
                SceneChoice {
                    objectName: "sanctuaryExterior"; label: "Exterior"; symbol: "vehicle"
                    selected: !h.carUi.inspectCabin
                    onActivated: h.sanctuaryView("Exterior")
                }
                SceneChoice {
                    objectName: "horizonLookInside"; label: "Interior"; symbol: "look"
                    selected: h.carUi.inspectCabin
                    onActivated: h.sanctuaryView("Interior")
                }
            }
        }
        Item {
            id: airControls
            objectName: "sanctuaryAirControls"
            anchors.fill: parent
            visible: h.carUi.airflowCabinView
            Column {
                x: h.inset; y: h.driverHudTop+4; spacing: 7
                Text { text: "AIRFLOW"; color: "#f5c9db"; font.pixelSize: 11; font.letterSpacing: 2.8 }
                Text { text: h.carUi.airflowCameraSettled ? "Drag the air to aim" : "Entering cabin"; color: "#faf0f5"; font.pixelSize: h.compactHud ? 16 : 20; font.weight: Font.Medium }
            }
            AirSlider {
                objectName: "sanctuaryFan"
                x: h.inset; y: h.dockY-height-27
                width: h.compactHud ? 176 : 235
                enabled: h.carUi.airflowCameraSettled; opacity: enabled ? 1 : 0
                title: "Fan"
                reading: h.carUi.fan === 0 ? "Off" : String(h.carUi.fan)
                from: 0; to: 5; value: h.carUi.fan
                low: "#926580"; high: "#f9c4da"
                onMoved: h.carUi.fan = Math.round(value)
            }
            SanctuaryAction {
                objectName: "sanctuaryAirflowDone"
                anchors.horizontalCenter: parent.horizontalCenter
                y: h.dockY-height-27
                label: "Done"; symbol: "vehicle"; selected: true
                onActivated: h.sanctuaryView("Exterior")
            }
            AirSlider {
                objectName: "sanctuaryTemperature"
                anchors.right: parent.right; anchors.rightMargin: h.inset
                y: h.dockY-height-27
                width: h.compactHud ? 176 : 235
                enabled: h.carUi.airflowCameraSettled; opacity: enabled ? 1 : 0
                title: "Temperature"
                reading: h.carUi.leftTemp + "\u00b0"
                from: 16; to: 30; value: h.carUi.leftTemp
                low: "#a9e3dd"; high: "#ffb9cf"
                onMoved: h.carUi.leftTemp = Math.round(value)
            }
        }
    }

    component SceneChoice: SakuraGTAction {
        steppedSurface: true; height: 45; tint: "#ffd0e1"
    }

    component SanctuaryAction: SakuraGTAction {
        width: Math.max(92, implicitWidth+3); height: 48
        steppedSurface: true; tint: "#ffd0e1"
    }

    component AirSlider: Slider {
        id: petalSlider
        required property string title
        required property string reading
        required property color low
        required property color high
        height: 66; topPadding: 21; bottomPadding: 2
        stepSize: 1; snapMode: Slider.SnapAlways
        Accessible.name: title
        Text {
            text: petalSlider.title; color: "#fff1f6"; font.pixelSize: 16; font.weight: Font.DemiBold
        }
        Text {
            anchors.right: parent.right
            text: petalSlider.reading; color: "#ffd3e4"; font.pixelSize: 20; font.weight: Font.DemiBold
        }
        background: Rectangle {
            x: petalSlider.leftPadding; y: 43
            width: petalSlider.availableWidth; height: 8; radius: 4
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0; color: petalSlider.low }
                GradientStop { position: 1; color: petalSlider.high }
            }
        }
        handle: Rectangle {
            x: petalSlider.leftPadding+petalSlider.visualPosition*(petalSlider.availableWidth-width)
            y: 35; width: 24; height: 24; radius: 12
            color: "#fff1f8"; border.color: petalSlider.pressed ? "#d95294" : "#865675"; border.width: 2
        }
    }


    Item {
        id: miniPlayer
        objectName: "nowPlayingMini"
        readonly property var song: h.mediaTracks[h.currentMediaIndex]
        x: h.inset
        y: h.carUi.parked && sanctuaryActions.visible ? sanctuaryVehicleControls.y-height-13 : h.dockY-height-17
        width: h.compactHud ? 245 : 277
        height: 54
        z: 3
        visible: h.page === "" && h.hasPlayedTrack && !!song && !h.carUi.airflowCameraUsing
        Rectangle { anchors.fill: parent; radius: 5; color: "#de171d2a"; border.width: 1; border.color: "#68788496" }
        Item {
            id: songArea
            x: 7; y: 5; height: 44; width: parent.width-99
            activeFocusOnTab: miniPlayer.visible
            Accessible.role: Accessible.Button
            Accessible.name: "Open Media, " + (miniPlayer.song ? miniPlayer.song.title : "")
            Accessible.onPressAction: h.openPage("Media")
            Keys.onReturnPressed: h.openPage("Media")
            Keys.onSpacePressed: h.openPage("Media")
            TapHandler { onTapped: h.openPage("Media") }
            Image {
                width: 40; height: 40; anchors.verticalCenter: parent.verticalCenter
                source: miniPlayer.song && miniPlayer.song.art ? "../app/assets/" + miniPlayer.song.art : ""
                sourceSize.width: 80; sourceSize.height: 80
                fillMode: Image.PreserveAspectCrop
            }
            Column {
                x: 50; width: parent.width-x-5
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                Text { text: h.musicPlaying ? "NOW PLAYING" : "PAUSED"; color: "#efbcd4"; font.pixelSize: 9; font.letterSpacing: 1.15 }
                Text {
                    width: parent.width; elide: Text.ElideRight
                    text: miniPlayer.song ? miniPlayer.song.title : ""
                    color: h.ink; font.pixelSize: 15; font.weight: Font.DemiBold
                }
            }
        }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 5
            anchors.verticalCenter: parent.verticalCenter
            spacing: 1
            Button {
                id: miniToggle
                objectName: "miniMediaPlayPause"
                width: 44; height: 44
                Accessible.name: h.musicPlaying ? "Pause" : "Play"
                background: Rectangle { radius: 4; color: miniToggle.down ? "#64425c" : miniToggle.hovered || miniToggle.activeFocus ? "#403349" : "transparent" }
                contentItem: Item { Image { id: miniPlayIcon; anchors.centerIn: parent; width: 24; height: 24; sourceSize: Qt.size(48,48); source: h.musicPlaying ? "MiniPause.svg" : "MiniPlay.svg" } }
                onClicked: h.toggleMusic()
            }
            Button {
                id: miniNext
                objectName: "miniMediaNext"
                width: 44; height: 44
                Accessible.name: "Next track"
                background: Rectangle { radius: 4; color: miniNext.down ? "#64425c" : miniNext.hovered || miniNext.activeFocus ? "#403349" : "transparent" }
                contentItem: Item { Image { id: miniNextIcon; anchors.centerIn: parent; width: 24; height: 24; sourceSize: Qt.size(48,48); source: "MiniNext.svg" } }
                onClicked: if (h.mediaTracks.length > 1) h.trackMedia((h.currentMediaIndex+1)%h.mediaTracks.length)
            }
        }
    }

    Timer {
        property int step: 0
        property int track: 0
        property bool passed: true
        running: Qt.application.arguments.indexOf("--mini-check") >= 0
        interval: 1350; repeat: true
        onTriggered: {
            if (step===0) {
                passed=passed && !miniPlayer.visible
                if(!h.mediaMuted) h.toggleMute()
                h.toggleMusic()
            } else if(step===1) {
                passed=passed && miniPlayer.visible && h.musicPlaying && h.carUi.parked
                miniToggle.clicked()
            } else if(step===2) {
                passed=passed && miniPlayer.visible && !h.musicPlaying && miniPlayIcon.status===Image.Ready && miniNextIcon.status===Image.Ready && Math.abs(miniPlayIcon.mapToItem(miniPlayer,0,12).y-miniNextIcon.mapToItem(miniPlayer,0,12).y)<.1
                track=h.currentMediaIndex
                miniNext.clicked()
            } else if(step===3) {
                passed=passed && miniPlayer.visible && h.musicPlaying && h.currentMediaIndex===(track+1)%h.mediaTracks.length
                h.carUi.chooseGear("D")
            } else {
                passed=passed && miniPlayer.visible && !h.carUi.parked
                h.openPage("Media")
                passed=passed && !miniPlayer.visible && h.page==="Media"
                console.warn("SAKURA_MINI_CHECK",passed)
                stop()
            }
            step++
        }
    }


    // One temporary passenger-side surface, not a row of floating panels.
    Item {
        id: detail
        z: 2
        x: h.width-width-h.inset+(width+h.inset+94)*(1-h.detailProgress)
        width: Math.min(325, h.width*.30)
        height: 273
        objectName: "horizonDetailSurface"
        y: h.dockY-height-18
        opacity: h.detailProgress
        visible: h.presentedDetail !== ""
        enabled: h.presentedDetail === h.wantedDetail && h.detailProgress >= .94
        Rectangle {
            visible: h.presentedDetail !== "Momo"; anchors.top: parent.top; anchors.bottom: parent.bottom; anchors.right: parent.right
            anchors.rightMargin: -h.inset; width: parent.width+90
            gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#0009101b" } GradientStop { position: .40; color: "#e9111925" } GradientStop { position: 1; color: "#fa111925" } }
        }
        Item {
            anchors.fill: parent; anchors.margins: 19
            Text { id: heading; x: h.presentedDetail === "Momo" ? (parent.width-width)/2 : 0; text: h.presentedDetail; font.pixelSize: 27; font.weight: Font.DemiBold; color: h.ink }
            SakuraGTAction { anchors.right: parent.right; y: -7; label: "✕"; objectName: "horizonDismiss"; onActivated: h.page = "" }
            Rectangle { visible: h.presentedDetail !== "Momo"; width: parent.width; height: 1; y: 47; color: "#46505b" }
            Loader {
                id: detailControls
                objectName: "horizonDetailControls"
                anchors.top: parent.top; anchors.topMargin: 58; anchors.left: parent.left; anchors.right: parent.right
                opacity: Math.max(0,Math.min(1,(h.detailProgress-.30)/.60))
                transform: Translate { y: 12*(1-detailControls.opacity) }
                sourceComponent: h.presentedDetail === "Climate" ? climate : h.presentedDetail === "Vehicle" ? vehicle : h.presentedDetail === "Momo" ? momo : null
            }
        }
    }


    Component {
        id: climate
        Column {
            spacing: 12
            Text { text: "Cabin temperature"; color: h.soft; font.pixelSize: 14 }
            Row {
                SakuraGTAction { label: "−"; onActivated: h.carUi.leftTemp = Math.max(16,h.carUi.leftTemp-1) }
                Text { text: h.carUi.leftTemp+"°"; font.pixelSize: 44; color: h.ink; width: 79; horizontalAlignment: Text.AlignHCenter }
                SakuraGTAction { objectName: "horizonWarmer"; label: "+"; onActivated: h.carUi.leftTemp = Math.min(30,h.carUi.leftTemp+1) }
            }
            Row {
                SakuraGTAction { label: "Fan "+h.carUi.fan; selected: h.carUi.fan>0; onActivated: h.carUi.fan = (h.carUi.fan+1)%6 }
                SakuraGTAction { label: "Defrost"; selected: h.carUi.defrost; onActivated: h.carUi.defrost = !h.carUi.defrost }
            }
            Rectangle { height: 2; width: parent.width*.82*(h.carUi.fan/5); color: h.accent; Behavior on width { NumberAnimation { duration: 180 } } }
        }
    }
    property real mediaReveal: page === "Media" ? 1 : 0
    Behavior on mediaReveal { NumberAnimation { duration: 535; easing.type: Easing.Linear } }
    SakuraGTMediaDeck {
        id: mediaDeck
        z: 2
        visible: h.mediaReveal > .001 || h.page === "Media"
        enabled: h.page === "Media"
        reveal: h.mediaReveal
        x: h.inset+230
        width: h.width-h.inset-x
        height: Math.max(220,Math.min(274,h.height*.36))
        y: h.dockY-height-12
        tracks: h.mediaTracks
        currentTrack: h.currentMediaIndex
        playing: h.musicPlaying
        muted: h.mediaMuted
        positionMs: h.musicPosition
        durationMs: h.musicDuration
        accent: h.accent
        onTrackSelected: function(index) { h.trackMedia(index) }
        onToggleRequested: h.toggleMusic()
        onMuteRequested: h.toggleMute()
        onSeekRequested: function(fraction) { h.seekMusic(fraction) }
    }
    Component {
        id: vehicle
        Column {
            spacing: 3
            Text { text: "Drive mode"; color: h.soft; font.pixelSize: 14 }
            Row {
                Repeater {
                    model: ["Eco","Comfort","Sport"]
                    SakuraGTAction {
                        required property string modelData
                        objectName: "driveStyle"+modelData; label: modelData; selected: h.carUi.styleMode === modelData
                        onActivated: h.carUi.styleMode = modelData
                    }
                }
            }
            Text { text: "Visibility"; color: h.soft; font.pixelSize: 14 }
            Row {
                SakuraGTAction { label: "Lights"; symbol: "lights"; selected: h.carUi.lights; onActivated: h.carUi.lights = !h.carUi.lights }
                SakuraGTAction { objectName: "vehicleLaneGuideControl"; label: "Lane guides"; symbol: "lane"; selected: h.carUi.assistants; onActivated: h.carUi.assistants = !h.carUi.assistants }
            }
        }
    }
    Component {
        id: momo
        MomoPod { width: parent.width; cockpit: h; controller: momoVoice }
    }

    Repeater {
        id: doorHotspots
        model: [
            { key: "openFrontLeft", name: "Left front door", x: 1.0, z: .7 },
            { key: "openRearLeft", name: "Left rear door", x: 1.0, z: -.65 },
            { key: "openFrontRight", name: "Right front door", x: -1.0, z: .7 },
            { key: "openRearRight", name: "Right rear door", x: -1.0, z: -.65 }
        ]
        delegate: Item {
            id: hotspot
            required property var modelData
            required property int index
            objectName: "horizonDoor"+index
            property point screenPoint: Qt.point(0,0)
            readonly property bool opened: h.carUi[modelData.key]
            visible: h.page==="" && (h.doorMarkers || opened) && h.carUi.canExplore && h.scene.visible && !h.carUi.inspectCabin
            FrameAnimation {
                running: hotspot.visible
                onTriggered: {
                    const p = h.scene.mapFrom3DScene(Qt.vector3d(hotspot.modelData.x,.84,hotspot.modelData.z))
                    hotspot.screenPoint = Qt.point(p.x,p.y + (hotspot.index>=2 ? -28 : 23))
                }
            }
            x: Math.max(h.inset+258, Math.min(h.width-h.inset-50, screenPoint.x-23))
            y: Math.max(98, Math.min(h.dockY-72,screenPoint.y-23))
            z: 1; width: 46; height: 46
            Accessible.role: Accessible.Button
            Accessible.name: (opened ? "Close " : "Open ")+modelData.name
            Accessible.onPressAction: if (visible) h.carUi.toggleParkDoor(index)
            activeFocusOnTab: visible
            Keys.onReturnPressed: h.carUi.toggleParkDoor(index)
            Keys.onSpacePressed: h.carUi.toggleParkDoor(index)
            SakuraGTGlyph {
                anchors.centerIn: parent
                width: 39; height: 39
                name: hotspot.opened ? "doorMinus" : "doorPlus"
                ink: hotspot.opened ? "#17202a" : h.accent
                body: hotspot.opened || hover.hovered || hotspot.activeFocus ? (hotspot.opened ? h.accent : "#ec202b3b") : "#c918202d"
            }
            HoverHandler { id: hover }
            TapHandler { onTapped: h.carUi.toggleParkDoor(hotspot.index) }
        }
    }

    Item {
        x: h.inset; y: h.dockY; width: h.width - 2*h.inset; height: 65; z: 4
        Rectangle { x: -h.inset; width: h.width; height: h.height-h.dockY; color: "#0a1422"; opacity: h.mapSplitProgress }
        SakuraGTSteppedRule { objectName: "dockSteppedRule"; y: -rise; width: parent.width; insetStep: h.compactHud ? 21 : 29; rise: 6; ink: "#8c8294a4" }
        SakuraGTAction {
            objectName: "horizonClimate"; dockIndicator: true; y: 10; label: h.carUi.leftTemp + "°  Climate"; symbol: "climate"; selected: h.page === "Climate"; tint: h.accent
            onActivated: h.openPage("Climate")
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; y: 10; spacing: h.compactHud ? 3 : 8
            SakuraGTAction {
                objectName: "horizonHome"; dockIndicator: true; label: "Home"; symbol: "home"; selected: h.carUi.parked && h.page === ""; tint: h.accent
                onActivated: {
                    h.page=""; h.doorMarkers=false
                    if (!h.carUi.parked) h.carUi.chooseGear("P")
                    else { h.carUi.leaveExploration(); h.carUi.cameraMode="Wide" }
                }
            }
            SakuraGTAction {
                objectName: "simulationModeToggle"; dockIndicator: true; label: "Drive"; symbol: "lane"; tint: h.accent
                selected: !h.carUi.parked && h.page === ""
                onActivated: { h.page=""; if (h.carUi.parked) { h.carUi.cameraMode="Wide"; h.carUi.chooseGear("D") } }
            }
            SakuraGTAction { objectName: "navigationButton"; dockIndicator: true; label: "Map"; symbol: "navMap"; selected: h.page === "Navigation"; tint: h.accent; onActivated: h.openPage("Navigation") }
            SakuraGTAction { objectName: "horizonMedia"; dockIndicator: true; label: "Media"; symbol: "media"; selected: h.page === "Media"; tint: h.accent; onActivated: h.openPage("Media") }
            SakuraGTAction { objectName: "horizonVehicle"; dockIndicator: true; label: "Vehicle"; symbol: "vehicle"; selected: h.page === "Vehicle"; tint: h.accent; onActivated: h.openPage("Vehicle") }
        }
        SakuraGTAction {
            anchors.right: parent.right; y: 10; label: h.carUi.parked ? "Momo" : "Momo · Park only"; symbol: "momo"
            objectName: "horizonMomo"; dockIndicator: true; selected: h.page === "Momo"; tint: h.accent
            enabled: h.carUi.canExplore
            onActivated: h.openPage("Momo")
        }
    }
}

