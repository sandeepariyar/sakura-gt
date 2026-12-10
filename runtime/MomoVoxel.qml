pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: bot
    property string mood: "idle"
    readonly property bool lively: mood==="listening" || mood==="speaking"
    property real floatY: 0
    property bool blink: false
    SequentialAnimation on floatY {
        running: bot.visible
        loops: Animation.Infinite
        NumberAnimation { from: -2; to: 4; duration: 1500; easing.type: Easing.InOutSine }
        NumberAnimation { from: 4; to: -2; duration: 1500; easing.type: Easing.InOutSine }
    }
    Timer { interval: 3800; repeat: true; running: bot.visible; onTriggered: { bot.blink=true; unblink.restart() } }
    Timer { id: unblink; interval: 120; onTriggered: bot.blink=false }
    onBlinkChanged: pixel.requestPaint()
    onMoodChanged: pixel.requestPaint()
    Canvas {
        id: pixel
        anchors.fill: parent
        y: bot.floatY
        transform: Translate { y: bot.floatY }
        onPaint: {
            const c=getContext("2d"); c.reset()
            c.clearRect(0,0,width,height)
            c.scale(width/168,height/132)
            function poly(points, fill) {
                c.beginPath(); c.moveTo(points[0],points[1])
                for(let i=2;i<points.length;i+=2)c.lineTo(points[i],points[i+1])
                c.closePath(); c.fillStyle=fill; c.fill()
            }
            function box(x,y,w,h,d,v,f,t,s){
                poly([x,y,x+d,y-v,x+w+d,y-v,x+w,y],t)
                poly([x+w,y,x+w+d,y-v,x+w+d,y+h-v,x+w,y+h],s)
                c.fillStyle=f; c.fillRect(x,y,w,h)
            }
            let halo=c.createRadialGradient(88,69,6,88,69,62)
            halo.addColorStop(0,bot.lively?"#51ed83b9":"#27ec8ab5"); halo.addColorStop(1,"#00ea80b4")
            c.fillStyle=halo;c.fillRect(22,4,132,126)
            box(49,87,68,29,11,7,"#ac527d","#f0a3bc","#743656")
            box(50,111,19,10,7,5,"#793858","#eea1bd","#5b2946")
            box(93,111,18,10,7,5,"#793858","#eea1bd","#5b2946")
            box(35,42,18,39,11,7,"#df83a8","#ffb5ce","#a75881")
            box(107,41,18,39,10,7,"#df83a8","#ffb5ce","#8d466d")
            box(43,38,77,52,15,9,"#f1aac4","#ffe5ee","#b25f88")
            box(50,28,63,14,15,9,"#fabdd4","#fff0f5","#c9749d")
            box(57,21,49,10,13,7,"#ffd2e3","#fff0f5","#d17da2")
            poly([51,50,59,44,106,44,111,49,111,75,105,82,57,82,51,75],"#251c2c")
            poly([56,51,62,47,105,47,107,51,107,74,103,78,59,78,56,74],"#38283b")
            const eye=bot.lively?"#fff1c8":"#fff0f6"
            box(65,55,8,bot.blink?2:11,2,1,eye,"#ffffff","#d59cbd")
            box(91,55,8,bot.blink?2:11,2,1,eye,"#ffffff","#d59cbd")
            c.fillStyle="#f385ae";c.fillRect(60,69,8,3);c.fillRect(98,69,7,3)
            c.fillStyle="#ffe0ec"
            if(bot.mood==="speaking"){c.fillRect(79,67,7,7)}
            else{c.fillRect(78,68,2,3);c.fillRect(86,68,2,3);c.fillRect(80,71,6,2)}
            box(77,96,10,7,2,2,bot.lively?"#ffdbab":"#ffd0e1","#fff3f9","#b25788")
            box(111,20,7,7,3,2,"#f59bbe","#ffdae9","#aa4b77")
            box(122,12,4,4,2,1,"#eeabd1","#fff0f4","#b76294")
        }
    }
}