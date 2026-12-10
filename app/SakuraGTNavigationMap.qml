pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
import "NeonMapGeometry.js" as Neon

Item {
    id: view
    required property var route
    required property bool parked
    required property bool expanded
    property bool blendWithScene: false
    property color accent: "#b9e8dd"
    property bool aheadRed: false
    signal openRequested()
    readonly property var pose: parked ? route.at(0) : route.pose
    readonly property bool junctionZoom: !parked && !route.pastTurn && route.meters < 23
    readonly property real magnification: (expanded ? Math.max(1.65,Math.min(width/149,height/147)) : 1.68) * (junctionZoom ? 1.33 : 1)
    readonly property real heading: parked ? 0 : pose.yaw
    readonly property real mapOffsetZ: parked ? 23 : pose.z
    readonly property int westIndex: Math.max(0,Math.floor((-pose.x-78)/43.2))
    readonly property int eastIndex: Math.max(0,Math.floor((pose.x-74)/43.2))
    readonly property int tileIndex: route.turnLeft ? eastIndex : westIndex
    readonly property string baseRoad: "M-1.4 66 V-123 M"+(route.turnLeft ? -275-eastIndex*43.2 : -48)+" -49 H"+(275+westIndex*43.2)
    function routePath(): string {
        let path="M0 16"
        for (let i=0;i<=28;i++) {
            const p=route.at(route.entry+i*(route.exit-route.entry)/28)
            path+=" L"+(-p.x).toFixed(3)+" "+(-p.z).toFixed(3)
        }
        const ahead=route.at(route.exit+235+tileIndex*43.2)
        return path+" L"+(-ahead.x)+" "+(-ahead.z)
    }
    function mapPoint(x: real,z: real): point {
        const a=heading*Math.PI/180, u=pose.x-x, v=mapOffsetZ-z
        return Qt.point(origin.x+magnification*(u*Math.cos(a)-v*Math.sin(a)),
                        origin.y+magnification*(u*Math.sin(a)+v*Math.cos(a)))
    }
    Accessible.name: "Neon City simulated route map"
    Rectangle {
        anchors.fill: parent
        color: view.blendWithScene ? "transparent" : view.expanded ? "#0e1c2b" : "#df0b1929"
        radius: view.expanded ? 0 : 8
    }
    Item {
        id: viewport
        anchors.fill: parent; anchors.margins: 1
        clip: true
        Item {
            id: origin
            x: viewport.width * (view.parked ? .38 : .51)
            y: viewport.height * (view.parked ? .59 : view.expanded ? .65 : .74)
            width: 1; height: 1
            rotation: view.heading
            scale: view.magnification
            transformOrigin: Item.TopLeft
            Behavior on scale { NumberAnimation { duration: 520; easing.type: Easing.InOutCubic } }
            Item {
                x: view.pose.x
                y: view.mapOffsetZ
                Shape {
                    visible: true
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: .16; strokeColor: "#3d5b70"; fillColor: "#25394b"
                        PathSvg { path: Neon.junctionBlocks }
                    }
                    ShapePath {
                        strokeWidth: 1.65; strokeColor: "#40566a"; fillColor: "transparent"
                        PathSvg { path: "M-27 21 V-123 M27 21 V-123 M-45 -10 H48 M-45 -32 H48 M-45 -73 H48 M-45 -99 H48" }
                    }
                }
                Repeater {
                    model: view.expanded ? 5 : 3
                    delegate: Shape {
                        required property int index
                        x: 74.6+(view.westIndex+index-1)*43.2; y: -49
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: .16; strokeColor: "#3d5b70"; fillColor: "#25394b"
                            PathSvg { path: Neon.westBlocks }
                        }
                        ShapePath {
                            strokeWidth: 1.15; strokeColor: "#536c7d"; fillColor: "transparent"
                            PathSvg { path: "M19 -29 V29 M-1 -16 H42 M-1 16 H42" }
                        }
                    }
                }
                Repeater {
                    model: view.route.turnLeft ? (view.expanded ? 5 : 3) : 0
                    delegate: Shape {
                        required property int index
                        x: -70.6-(view.eastIndex+index-1)*43.2; y: -49
                        rotation: 180; transformOrigin: Item.TopLeft
                        preferredRendererType: Shape.CurveRenderer
                        ShapePath {
                            strokeWidth: .16; strokeColor: "#3d5b70"; fillColor: "#25394b"
                            PathSvg { path: Neon.westBlocks }
                        }
                        ShapePath {
                            strokeWidth: 1.15; strokeColor: "#536c7d"; fillColor: "transparent"
                            PathSvg { path: "M19 -29 V29 M-1 -16 H42 M-1 16 H42" }
                        }
                    }
                }
                Shape {
                    preferredRendererType: Shape.CurveRenderer
                    ShapePath {
                        strokeWidth: view.expanded ? 7.7 : 6.2; strokeColor: "#263d53"; fillColor: "transparent"
                        capStyle: ShapePath.FlatCap
                        PathSvg { path: view.baseRoad }
                    }
                    ShapePath {
                        strokeWidth: .4; strokeColor: "#4b6478"; fillColor: "transparent"
                        PathSvg { path: view.baseRoad }
                    }
                    ShapePath {
                        strokeWidth: 1.9; strokeColor: "#143d47"; fillColor: "transparent"
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: view.routePath() }
                    }
                    ShapePath {
                        strokeWidth: 1.1; strokeColor: view.accent; fillColor: "transparent"
                        joinStyle: ShapePath.RoundJoin
                        PathSvg { path: view.routePath() }
                    }
                }
                Rectangle {
                    visible: !view.route.pastTurn
                    x: 2; y: -view.route.exitZ-3
                    width: 4; height: 4; radius: 2; color: view.aheadRed ? "#ec766e" : view.accent
                    border.width: .5; border.color: "#142132"
                }
            }
        }
        Text {
            readonly property point loc: view.mapPoint(0,18)
            visible: view.expanded && loc.x > 24 && loc.x < viewport.width-80 && loc.y > 55 && loc.y < viewport.height-50 && !view.route.pastTurn
            x: loc.x-75; y: loc.y-24
            text: "Neon Boulevard"; font.pixelSize: 11; color: "#a9c1d0"
            style: Text.Outline; styleColor: "#102131"
        }
        Text {
            readonly property point loc: view.mapPoint(view.route.pastTurn ? view.pose.x+view.route.turnSign*45 : view.route.turnSign*32,view.route.exitZ)
            visible: view.expanded && loc.x > 45 && loc.x < viewport.width-36 && loc.y > 60 && loc.y < viewport.height-42
            x: loc.x-width*.5; y: loc.y-22
            text: "Gridline Avenue"; font.pixelSize: 11; color: "#bad2db"
            style: Text.Outline; styleColor: "#102131"
        }
        Shape {
            objectName: "mapEgoMarker"
            x: origin.x + (view.parked ? view.mapPoint(0,0).x-origin.x : 0)
            y: origin.y + (view.parked ? view.mapPoint(0,0).y-origin.y : 0)
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: 1.8; strokeColor: "#152434"; fillColor: "#f0fff9"; joinStyle: ShapePath.RoundJoin
                PathSvg { path: "M0 -9 L8 8 L0 4 L-8 8 Z" }
            }
        }
    }
    Rectangle {
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
        visible: !view.blendWithScene
        height: view.expanded ? 63 : 38; radius: 8
        gradient: Gradient { GradientStop { position: 0; color: "#ec0c1827" } GradientStop { position: 1; color: "#000c1827" } }
    }
    Text {
        x: view.expanded ? 23 : 12; y: view.expanded ? 17 : 10
        text: view.expanded ? "NEON CITY  /  MAP" : (view.junctionZoom ? "JUNCTION VIEW" : "NEON CITY")
        color: "#e5f3f5"; font.pixelSize: view.expanded ? 14 : 10; font.letterSpacing: 1.5
        font.weight: Font.DemiBold
    }
    Text {
        anchors.right: parent.right; anchors.rightMargin: view.expanded ? 23 : 12
        y: view.expanded ? 19 : 10
        visible: !view.parked
        text: view.expanded ? "HEADING UP" : "OPEN  +"
        font.pixelSize: 10; font.letterSpacing: 1.1; color: "#b2c7d4"
    }
    Text {
        x: view.expanded ? 23 : 12; anchors.bottom: parent.bottom; anchors.bottomMargin: view.expanded ? 16 : 9
        text: view.expanded ? "SIMULATED ROUTE  /  NEON CITY"
            : view.route.inTurn ? "Turning "+view.route.turnName
            : view.route.pastTurn ? "Gridline Avenue  /  Continue"
            : view.route.displayMeters+" m  /  Turn "+view.route.turnName
        font.pixelSize: view.expanded ? 11 : 9; color: "#b6c8d4"
    }
    TapHandler { enabled: !view.expanded; onTapped: view.openRequested() }
    Accessible.role: view.expanded ? Accessible.Pane : Accessible.Button
    Accessible.onPressAction: if (!expanded) openRequested()
}