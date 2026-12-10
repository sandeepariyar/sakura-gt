pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
Item {
    id: icon
    property string name: ""
    property color ink: "#eef0f6"
    property color body: "transparent"
    implicitWidth: 22
    implicitHeight: 22
    readonly property var paths: ({
      momo:    "M3 8 H6 V5 H18 V8 H21 V17 L18 19 H6 L3 17 Z M9 10 V13 M15 10 V13",
      home:    "M3 11 L9 5 H15 L21 11 M6 10 V19 H10 V15 H14 V19 H18 V10",
      vehicle: "M4 13 L7 7 H17 L20 13 V18 H4 Z M7 18 V20 M17 18 V20 M7 14 H9 M15 14 H17",
      navMap:  "M4 6 L9 4 L15 7 L20 5 V18 L15 20 L9 17 L4 19 Z M9 4 V17 M15 7 V20",
      media:   "M6 5 H11 V7 L19 12 L6 19 Z",
      climate: "M3 9 H15 Q18 9 18 7 Q18 5 16 5 M3 15 H17 V17 H21",
      look:    "M3 11 H6 V8 H9 V6 H15 V8 H18 V11 H21 V13 H18 V16 H15 V18 H9 V16 H6 V13 H3 Z M10 10 H14 V14 H10 Z",
      door:    "M20 6 H8 V8 H5 V19 H19 V16 H21 V8 H20 Z M8 10 H17 V13 H8 Z M14 16 H17",
      lights:  "M4 7 H11 V9 H14 V15 H11 V17 H4 Z M17 8 H21 M17 12 H21 M17 16 H21",
      lane:    "M4 20 V17 H6 V12 H8 V6 M20 20 V17 H18 V12 H16 V6 M12 18 V15 M12 11 V8",
      play:    "M6 5 H9 V7 H13 V9 H17 V11 H20 V13 H17 V15 H13 V17 H9 V19 H6 Z",
      pause:   "M7 5 V19 M17 5 V19",
      restart: "M6 5 V9 H10 M6 9 H16 V11 H19 V16 H17 V19 H8 V17",
      sound:   "M4 10 H8 V7 H12 V5 H14 V19 H12 V17 H8 V14 H4 Z M17 8 H20 V16 H17",
      muted:   "M4 10 H8 V7 H12 V5 H14 V19 H12 V17 H8 V14 H4 Z M17 10 L21 14 M21 10 L17 14"
    })
    readonly property bool marker: name === "doorPlus" || name === "doorMinus"
    readonly property bool known: marker || typeof paths[name] === "string"
    Shape {
        width: 24; height: 24
        transform: Scale { xScale: icon.width/24; yScale: icon.height/24 }
        smooth: true
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: 1.15
            strokeColor: icon.marker ? icon.ink : "transparent"
            fillColor: icon.marker ? icon.body : "transparent"
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: "M8 3 H16 V5 H19 V8 H21 V16 H19 V19 H16 V21 H8 V19 H5 V16 H3 V8 H5 V5 H8 Z" }
        }
        ShapePath {
            strokeWidth: icon.marker ? 1.35 : 1.25
            strokeColor: icon.ink
            fillColor: "transparent"
            joinStyle: ShapePath.RoundJoin
            capStyle: ShapePath.RoundCap
            PathSvg { path: icon.marker ? (icon.name === "doorPlus" ? "M9 12 H15 M12 9 V15" : "M9 12 H15") : (icon.paths[icon.name] || "") }
        }
    }
}
