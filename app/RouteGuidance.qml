import QtQuick
QtObject {
    id: route
    readonly property var legs: [
        { action: "straight", length: 420, street: "Voxel Parkway North", note: "Continue past the gantry" },
        { action: "straight", length: 650, street: "Gridline Avenue", note: "Continue along the boulevard" },
        { action: "straight", length: 900, street: "Skyline Overpass", note: "Follow the marked lane" },
        { action: "straight", length: 280, street: "Bay 02", note: "Pass the charging area" }
    ]
    property int index: 0
    property real meters: 420
    readonly property var leg: legs[index]
    readonly property int displayMeters: Math.max(0, Math.ceil(meters / 5) * 5)
    readonly property real progress: Math.max(0, Math.min(1, 1 - meters/leg.length))
    function restart(): void { index = 0; meters = legs[0].length }
    function next(): void { index = (index + 1) % legs.length; meters = legs[index].length }
    function advance(d: real): void {
        if (!isFinite(d) || d <= 0) return
        while (d >= meters) {
            d -= meters
            next()
        }
        meters -= d
    }
}