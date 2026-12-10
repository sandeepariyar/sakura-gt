pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rule
    property color ink: "#70828d"
    property real insetStep: 24
    property real rise: 5
    property real weight: 1
    implicitHeight: rise+weight
    Rectangle { width: rule.insetStep; height: rule.weight; color: rule.ink }
    Rectangle { x: rule.insetStep; width: rule.weight; height: rule.height; color: rule.ink }
    Rectangle { x: rule.insetStep+rule.weight; y: rule.rise; width: Math.max(0,rule.width-2*(rule.insetStep+rule.weight)); height: rule.weight; color: rule.ink }
    Rectangle { x: rule.width-rule.insetStep-rule.weight; width: rule.weight; height: rule.height; color: rule.ink }
    Rectangle { x: rule.width-rule.insetStep; width: rule.insetStep; height: rule.weight; color: rule.ink }
}