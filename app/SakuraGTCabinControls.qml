pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

Column {
    id: cabin
    required property var carUi
    required property color tint
    required property string weather
    signal weatherSelected(string preset)
    signal viewSelected(string view)
    signal toggleFlow()
    spacing: 5
    Text { text: "V I E W"; color: cabin.tint; font.pixelSize: 10 }
    Row {
        spacing: 2
        SakuraGTAction {
            objectName: "cabinExterior"; label: "Exterior"; height: 36
            selected: !cabin.carUi.inspectCabin && cabin.carUi.cameraMode !== "Top"; tint: cabin.tint
            onActivated: cabin.viewSelected("Exterior")
        }
        SakuraGTAction {
            objectName: "cabinInterior"; label: "Interior"; height: 36
            selected: cabin.carUi.inspectCabin && !cabin.carUi.cabinAirflow; tint: cabin.tint
            onActivated: cabin.viewSelected("Interior")
        }
        SakuraGTAction {
            objectName: "cabinTop"; label: "Top"; height: 36
            selected: cabin.carUi.cameraMode === "Top"; tint: cabin.tint
            onActivated: cabin.viewSelected("Top")
        }
    }
    Rectangle { width: parent.width; height: 1; color: "#445262" }
    Row {
        spacing: 7
        Text {
            text: "A I R F L O W"; color: cabin.tint; font.pixelSize: 10
            anchors.verticalCenter: parent.verticalCenter
        }
        SakuraGTAction {
            objectName: "cabinAirflowToggle"; label: cabin.carUi.cabinAirflow ? "On" : "Show"; height: 34
            symbol: "climate"; selected: cabin.carUi.cabinAirflow === true; tint: cabin.tint
            enabled: cabin.carUi.canExplore
            onActivated: cabin.toggleFlow()
        }
    }
    Row {
        spacing: 3
        SakuraGTAction { objectName: "cabinFanDown"; label: "−"; height: 34; implicitWidth: 42; enabled: cabin.carUi.fan>0; onActivated: --cabin.carUi.fan }
        Text { text: "Fan " + cabin.carUi.fan; color: "#e7e8ee"; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
        SakuraGTAction { objectName: "cabinFanUp"; label: "+"; height: 34; implicitWidth: 42; enabled: cabin.carUi.fan<5; onActivated: ++cabin.carUi.fan }
        SakuraGTAction { objectName: "cabinCooler"; label: "−"; height: 34; implicitWidth: 38; enabled: cabin.carUi.leftTemp>16; onActivated: --cabin.carUi.leftTemp }
        Text { text: cabin.carUi.leftTemp + "°"; color: "#e7e8ee"; font.pixelSize: 14; anchors.verticalCenter: parent.verticalCenter }
        SakuraGTAction { objectName: "cabinWarmer"; label: "+"; height: 34; implicitWidth: 38; enabled: cabin.carUi.leftTemp<30; onActivated: ++cabin.carUi.leftTemp }
    }
    Slider {
        id: ventAim
        objectName: "cabinVentAim"
        background: Rectangle {
            x: ventAim.leftPadding
            y: ventAim.topPadding+ventAim.availableHeight/2-1
            width: ventAim.availableWidth; height: 2; radius: 1
            color: "#627587"
            Rectangle { x: parent.width/2; anchors.verticalCenter: parent.verticalCenter; width: 1; height: 8; color: "#95a0ab" }
        }
        handle: Rectangle {
            x: ventAim.leftPadding+ventAim.visualPosition*(ventAim.availableWidth-width)
            y: ventAim.topPadding+ventAim.availableHeight/2-height/2
            width: 11; height: 11; radius: 6
            color: ventAim.enabled ? cabin.tint : "#6b7786"
            border.width: ventAim.activeFocus ? 1 : 0
            border.color: "white"
        }
        width: parent.width; height: 27
        from: -1; to: 1
        value: cabin.carUi.cabinAim ?? 0
        enabled: cabin.carUi.cabinAirflow === true
        Accessible.name: "Aim vent airflow"
        onMoved: cabin.carUi.cabinAim = value
    }
    Rectangle { width: parent.width; height: 1; color: "#445262" }
    Text { text: "S C E N E   W E A T H E R"; color: cabin.tint; font.pixelSize: 10 }
    Row {
        spacing: 8
        SakuraGTAction { objectName: "cabinWeatherBlossom"; label: "Blossom"; height: 39; selected: cabin.weather === "Blossom"; tint: cabin.tint; onActivated: cabin.weatherSelected("Blossom") }
        SakuraGTAction { objectName: "cabinWeatherRain"; label: "Rain"; height: 39; selected: cabin.weather === "Rain"; tint: cabin.tint; onActivated: cabin.weatherSelected("Rain") }
    }
}
