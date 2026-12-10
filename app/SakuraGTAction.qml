pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Shapes

Item {
    id: action
    property string label
    property string symbol
    property bool selected: false
    property bool dockIndicator: false
    property bool steppedSurface: false
    property color ink: "#edf0f7"
    property color tint: "#b9e8dd"
    signal activated()
    implicitHeight: 52; implicitWidth: Math.max(54, caption.implicitWidth + (symbol ? 44 : 26))
    activeFocusOnTab: enabled
    opacity: enabled ? 1 : .4
    Accessible.role: Accessible.Button
    Accessible.name: label
    Accessible.onPressAction: if (enabled) activated()
    Rectangle {
        anchors.fill: parent; radius: 8; visible: !action.steppedSurface
        color: hit.pressed ? "#394453" : pointer.hovered || action.activeFocus ? "#27323e" : "transparent"
        Behavior on color { ColorAnimation { duration: 130 } }
    }
    Shape {
        id: steppedFace
        objectName: "steppedActionFace"
        anchors.fill: parent
        visible: action.steppedSurface
        ShapePath {
            strokeWidth: 1
            strokeColor: action.selected || action.activeFocus ? "#e4f4b4d2" : "#79f6c6df"
            fillColor: hit.pressed ? "#d16d4967" : action.selected || pointer.hovered ? "#9d59415e" : "#93322945"
            startX: .5; startY: .5
            PathLine { x: steppedFace.width-11; y: .5 }
            PathLine { x: steppedFace.width-11; y: 7.5 }
            PathLine { x: steppedFace.width-.5; y: 7.5 }
            PathLine { x: steppedFace.width-.5; y: steppedFace.height-.5 }
            PathLine { x: .5; y: steppedFace.height-.5 }
            PathLine { x: .5; y: .5 }
        }
    }
    Row {
        anchors.centerIn: parent; spacing: 9
        SakuraGTGlyph {
            id: badge
            name: action.symbol
            ink: action.selected ? action.tint : action.symbol === "momo" ? "#c7e9df" : action.ink
            width: 21; height: 21; visible: known
            anchors.verticalCenter: parent.verticalCenter
        }
        Text { visible: action.symbol !== "" && !badge.known; text: action.symbol; color: action.selected ? action.tint : action.ink; font.pixelSize: 17; anchors.verticalCenter: parent.verticalCenter }
        Text { id: caption; text: action.label; color: action.selected ? action.tint : action.ink; font.pixelSize: 15; font.weight: Font.Medium; anchors.verticalCenter: parent.verticalCenter }
    }
    Item {
        objectName: "actionUnderline"
        anchors.horizontalCenter: parent.horizontalCenter; anchors.bottom: parent.bottom
        width: action.dockIndicator ? 33 : 18; height: action.dockIndicator ? 5 : 2
        visible: action.selected || action.activeFocus
        Rectangle { width: action.dockIndicator ? 22 : parent.width; height: 2; radius: action.dockIndicator ? 0 : 1; color: action.tint }
        Rectangle { x: 21; width: 2; height: 5; visible: action.dockIndicator; color: action.tint }
        Rectangle { x: 23; y: 3; width: 10; height: 2; visible: action.dockIndicator; color: action.tint }
    }
    HoverHandler { id: pointer }
    TapHandler { id: hit; onTapped: action.activated() }
    Keys.onReturnPressed: activated()
    Keys.onSpacePressed: activated()
}