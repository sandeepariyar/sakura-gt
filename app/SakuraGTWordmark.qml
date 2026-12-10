pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes
Shape {
    id: mark
    width: 144
    height: 35
    property color ink: "#f7f6f7"
    property color accent: "#f5cbdc"
    objectName: "sakuraGtWordmark"
    Accessible.role: Accessible.StaticText
    Accessible.name: "Sakura GT"
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        fillColor: "transparent"; strokeColor: mark.ink; strokeWidth: 1.65
        capStyle: ShapePath.FlatCap; joinStyle: ShapePath.RoundJoin
        PathSvg {
            path: "M13 4 H4 L2 6 V9 L4 11 H10 L13 13 V16 L11 18 H2 " +
                  "M18 18 L23 4 H25 L30 18 M20 13 H28 " +
                  "M36 4 V18 M36 12 L46 4 M39 10 L47 18 " +
                  "M53 4 V15 L56 18 H62 L65 15 V4 " +
                  "M72 18 V4 H81 L84 7 V10 L81 12 H72 M78 12 L85 18 " +
                  "M90 18 L95 4 H97 L102 18 M92 13 H100"
        }
    }
    ShapePath {
        fillColor: "transparent"; strokeColor: mark.accent; strokeWidth: 1.65
        capStyle: ShapePath.FlatCap; joinStyle: ShapePath.RoundJoin
        PathSvg { path: "M123 4 H115 L112 7 V15 L115 18 H122 L125 15 V12 H120 M130 4 H139 V6 H142 M136 4 V18" }
    }
    TextMetrics {
        id: creditMetrics
        font.family: credit.font.family
        font.pixelSize: credit.font.pixelSize
        font.weight: credit.font.weight
        text: credit.text
    }
    Text {
        id: credit
        objectName: "sakuraGtCreator"
        x: 1; y: 22; width: 141
        text: "SANDEEP PARIYAR"
        Accessible.name: "Sandeep Pariyar"
        color: "#d0c8d6"
        font.pixelSize: 9
        font.weight: Font.Medium
        font.letterSpacing: Math.max(1, (width - creditMetrics.advanceWidth) / text.length)
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.NoWrap
    }

}
