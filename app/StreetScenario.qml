import QtQuick

QtObject {
    id: demo
    required property real turnEntry
    property bool active: false
    property real timeAtStop: 0
    property bool hasStopped: false
    property real elapsed: 0
    property real opposingRelease: -1
    readonly property real opposingTravelTime: opposingRelease<0 ? 0 : Math.max(0,greenAge-opposingRelease)
    readonly property real greenAt: 4.65
    readonly property real greenAge: Math.max(0, timeAtStop - greenAt)
    readonly property real queueHeadPosition: turnEntry - 5
    readonly property real leadApproach: Math.min(1, elapsed / 4.2)
    readonly property real leadZ: red ? 20 + (queueHeadPosition - 20) * (2 * leadApproach - leadApproach * leadApproach)
        : queueHeadPosition + (greenAge < 3.2 ? 2.25*greenAge*greenAge : 23.04 + (greenAge-3.2)*14.4)
    readonly property real leadSpeed: red ? 2 * (queueHeadPosition - 20) / 4.2 * (1-leadApproach)
        : Math.min(14.4, greenAge*4.5)
    readonly property real secondCrossX: crossX - 10
    readonly property bool secondCrossing: active && hasStopped && secondCrossX < 25

    // Preview thresholds only: one known simulated target and the longitudinal bumper gap.
    function warning(s: real, speed: real): int {
        if (!active || !red || hasStopped || speed < 10) return 0
        const gap=leadZ-s-4.4
        const rate=speed/3.6-leadSpeed
        if (gap <= 0) return 2
        if (speed >= 12 && rate > 1 && gap/rate < 1.6) return 2
        return rate > .5 && gap/(speed/3.6) < 1.9 ? 1 : 0
    }
    readonly property real stopPosition: queueHeadPosition - 7
    readonly property real stopLine: queueHeadPosition + 3.2
    readonly property real crossX: -32 + Math.min(timeAtStop, 5.8) * 12.5
    readonly property bool red: active && timeAtStop < greenAt
    readonly property bool crossing: active && hasStopped && crossX < 24
    readonly property bool waiting: red && hasStopped

    function start(): void {
        elapsed = 0
        opposingRelease = -1
        timeAtStop = 0
        hasStopped = false
        active = true
    }
    function speedLimit(s: real): real {
        if (!red) return active ? 53 : 1000
        return Math.min(44, 3.6 * Math.sqrt(2 * 3.2 * Math.max(0, stopPosition - s)))
    }
    function step(s: real, speed: real, dt: real, oppositeCleared: bool): void {
        if (!active) return
        elapsed += dt
        if (!hasStopped && Math.abs(stopPosition - s) < .02 && Math.abs(speed) < .05)
            hasStopped = true
        if (hasStopped) timeAtStop += dt
        if (!red && oppositeCleared && opposingRelease < 0) opposingRelease=greenAge
    }
}