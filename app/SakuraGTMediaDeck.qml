pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic

Item {
    id: deck
    objectName: "mediaDeck"
    required property var tracks
    required property int currentTrack
    required property bool playing
    required property bool muted
    required property real positionMs
    required property real durationMs
    property real reveal: 1
    property color accent: "#b9e8dd"
    signal trackSelected(int index)
    signal toggleRequested()
    signal muteRequested()
    signal seekRequested(real fraction)
    implicitHeight: 225

    readonly property var song: (tracks && tracks[currentTrack]) || null
    readonly property int inset: Math.max(12, Math.round(width * .025))
    readonly property int coverSize: Math.round(Math.max(103, Math.min(140, width*.122)))
    readonly property int playerWidth: Math.round(Math.max(304, Math.min(412, width * .39)))
    readonly property int rowY: height - coverSize - 25
    function entrance(start: real, span: real): real {
        const t=Math.max(0,Math.min(1,(reveal-start)/span))
        return t*t*(3-2*t)
    }
    function clockText(ms: real): string {
        const s=Math.max(0,Math.floor(ms/1000))
        return Math.floor(s/60)+":"+String(s%60).padStart(2,"0")
    }

    Rectangle {
        id: player
        opacity: deck.entrance(.55,.38)
        transform: Translate { y: 29 * (1-player.opacity) }
        objectName: "mediaDeckPlayerCard"
        x: deck.width-deck.inset-width; y: deck.rowY
        width: deck.playerWidth; height: deck.coverSize
        radius: 5; color: "#e4151e2c"; border.color: "#72667787"; border.width: 1

        Image {
            x: 1; y: 1; width: parent.height-2; height: width
            source: deck.song && deck.song.art ? "assets/"+deck.song.art : ""
            fillMode: Image.PreserveAspectFit
            sourceSize.width: 256; sourceSize.height: 256
            asynchronous: true
        }
        Item {
            x: deck.coverSize + 13; y: (player.height-height)/2
            width: parent.width-x-12; height: 100
            Text {
                width: parent.width
                text: deck.song ? deck.song.title : "No track selected"
                color: "#f0f3f7"; font.pixelSize: deck.width < 840 ? 16 : 20
                font.weight: Font.Medium; elide: Text.ElideRight
            }
            Text {
                y: 24; width: parent.width
                text: deck.song ? deck.song.subtitle : ""
                color: "#b0c2d0"; font.pixelSize: 11; elide: Text.ElideRight
            }
            Slider {
                id: scrubber
                objectName: "mediaDeckSeek"
                x: 0; y: 38; width: parent.width; height: 20; padding: 3
                from: 0; to: 1; enabled: deck.durationMs > 0
                Accessible.name: "Playback position"
                Binding {
                    target: scrubber; property: "value"
                    value: deck.durationMs > 0 ? Math.max(0,Math.min(1,deck.positionMs/deck.durationMs)) : 0
                    when: !scrubber.pressed
                    restoreMode: Binding.RestoreNone
                }
                onMoved: deck.seekRequested(value)
                background: Rectangle {
                    x: scrubber.leftPadding; y: scrubber.topPadding+scrubber.availableHeight/2-height/2
                    width: scrubber.availableWidth; height: 3; radius: 2; color: "#52647a"
                    Rectangle { width: scrubber.visualPosition*parent.width; height: parent.height; radius: 2; color: deck.accent }
                }
                handle: Rectangle {
                    x: scrubber.leftPadding+scrubber.visualPosition*(scrubber.availableWidth-width)
                    y: scrubber.topPadding+scrubber.availableHeight/2-height/2
                    width: 9; height: 9; radius: 5; color: deck.accent
                    border.color: scrubber.activeFocus ? "white" : "transparent"
                }
            }
            Text { y: 58; text: deck.clockText(deck.positionMs); color: "#adbfcc"; font.pixelSize: 10 }
            Text { anchors.right: parent.right; y: 58; text: deck.clockText(deck.durationMs); color: "#adbfcc"; font.pixelSize: 10 }
            Row {
                y: 74; spacing: 9
                SakuraGTAction {
                    objectName: "mediaDeckPlay"; height: 25
                    label: deck.playing ? "Pause" : "Play"; symbol: deck.playing ? "pause" : "media"
                    tint: deck.accent; selected: deck.playing; enabled: !!deck.song
                    onActivated: deck.toggleRequested()
                }
                SakuraGTAction {
                    objectName: "mediaDeckMute"; height: 25
                    label: deck.muted ? "Unmute" : "Mute"; symbol: deck.muted ? "muted" : "sound"
                    tint: deck.accent; onActivated: deck.muteRequested()
                }
            }
        }
    }

    Item {
        x: deck.inset; y: deck.rowY
        opacity: deck.reveal

        width: player.x-x-22; height: deck.coverSize+19
        Text {
            y: -22; text: "L O C A L   L I B R A R Y"
            color: deck.accent; font.pixelSize: 10; font.weight: Font.DemiBold
        }
        Text {
            anchors.right: parent.right; y: -22
            text: (deck.tracks ? deck.tracks.length : 0)+" tracks"
            color: "#c5d3dd"; font.pixelSize: 11
        }
        ListView {
            id: library
            objectName: "mediaDeckLibrary"
            anchors.fill: parent
            orientation: ListView.Horizontal
            flickableDirection: Flickable.HorizontalFlick
            spacing: 10; clip: true; boundsBehavior: Flickable.StopAtBounds
            model: deck.tracks || []
            ScrollBar.horizontal: ScrollBar { policy: ScrollBar.AsNeeded; height: 4; z: 2 }
            WheelHandler {
                target: null
                onWheel: function(e) {
                    const d=e.pixelDelta.x || e.pixelDelta.y || e.angleDelta.x || e.angleDelta.y
                    if (!d || library.contentWidth <= library.width) return
                    library.contentX=Math.max(0,Math.min(library.contentWidth-library.width,library.contentX-d))
                    e.accepted=true
                }
            }
            delegate: Item {
                id: tile
                required property int index
                required property var modelData
                readonly property bool chosen: index===deck.currentTrack
                readonly property int firstInView: Math.max(0,Math.floor(library.contentX/(deck.coverSize+library.spacing)))
                readonly property real entranceDelay: .055 + .085*Math.min(5,Math.max(0,index-firstInView))
                opacity: deck.entrance(entranceDelay,.36)
                transform: Translate { y: 22*(1-tile.opacity) }
                objectName: "mediaDeckTrack"+index
                width: deck.coverSize; height: deck.coverSize
                activeFocusOnTab: true
                Accessible.role: Accessible.Button
                Accessible.name: (chosen ? "Current track, " : "Play ")+modelData.title
                Accessible.onPressAction: deck.trackSelected(tile.index)
                Keys.onReturnPressed: deck.trackSelected(index)
                Keys.onSpacePressed: deck.trackSelected(index)
                Image {
                    objectName: "mediaDeckCover"+tile.index
                    anchors.fill: parent
                    source: tile.modelData.art ? "assets/"+tile.modelData.art : ""
                    fillMode: Image.PreserveAspectFit
                    sourceSize.width: 256; sourceSize.height: 256
                    asynchronous: true
                }
                Rectangle {
                    anchors.fill: parent; color: "transparent"
                    visible: tile.chosen || tile.activeFocus || hover.hovered
                    border.width: tile.chosen ? 2 : 1; border.color: deck.accent
                }
                Text {
                    y: parent.height+2; width: parent.width
                    text: tile.modelData.title; color: tile.chosen ? deck.accent : "#edf1f6"
                    style: Text.Outline; styleColor: "#071019"
                    font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight
                }
                HoverHandler { id: hover }
                TapHandler { onTapped: deck.trackSelected(tile.index) }
            }
        }
    }
}
