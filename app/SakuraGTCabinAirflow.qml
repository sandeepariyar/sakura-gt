import QtQuick
import QtQuick3D

// The Lucid airflow's 3D GPU trajectories, adapted to the Sakura cabin vents.
Node {
    id: flow
    objectName: "sakuraCabinFlow"
    property real fanLevel: 0
    property real aim: 0
    property real temperature: 22
    property bool frozen: false
    property real phase: 0
    visible: fanLevel > 0

    FrameAnimation {
        running: flow.visible && !flow.frozen
        onTriggered: flow.phase += Math.min(frameTime, .05) * (.2 + .75 * flow.fanLevel)
    }
    Model {
        source: "#Rectangle"
        pickable: false
        castsShadows: false
        receivesShadows: false
        instancing: InstanceList {
            instances: [
                InstanceListEntry { customData: Qt.vector4d(0.00000,0.01724,0.01724,0) },
                InstanceListEntry { customData: Qt.vector4d(0.01393,0.18966,0.25862,1) },
                InstanceListEntry { customData: Qt.vector4d(0.02786,0.36207,0.50000,2) },
                InstanceListEntry { customData: Qt.vector4d(0.04179,0.53448,0.74138,3) },
                InstanceListEntry { customData: Qt.vector4d(0.03571,0.39655,0.60345,0) },
                InstanceListEntry { customData: Qt.vector4d(0.04964,0.56897,0.84483,1) },
                InstanceListEntry { customData: Qt.vector4d(0.06357,0.74138,0.08621,2) },
                InstanceListEntry { customData: Qt.vector4d(0.07750,0.91379,0.32759,3) },
                InstanceListEntry { customData: Qt.vector4d(0.07143,0.77586,0.18966,0) },
                InstanceListEntry { customData: Qt.vector4d(0.08536,0.94828,0.43103,1) },
                InstanceListEntry { customData: Qt.vector4d(0.09929,0.12069,0.67241,2) },
                InstanceListEntry { customData: Qt.vector4d(0.11321,0.29310,0.91379,3) },
                InstanceListEntry { customData: Qt.vector4d(0.10714,0.15517,0.77586,0) },
                InstanceListEntry { customData: Qt.vector4d(0.12107,0.32759,0.01724,1) },
                InstanceListEntry { customData: Qt.vector4d(0.13500,0.50000,0.25862,2) },
                InstanceListEntry { customData: Qt.vector4d(0.14893,0.67241,0.50000,3) },
                InstanceListEntry { customData: Qt.vector4d(0.14286,0.53448,0.36207,0) },
                InstanceListEntry { customData: Qt.vector4d(0.15679,0.70690,0.60345,1) },
                InstanceListEntry { customData: Qt.vector4d(0.17071,0.87931,0.84483,2) },
                InstanceListEntry { customData: Qt.vector4d(0.18464,0.05172,0.08621,3) },
                InstanceListEntry { customData: Qt.vector4d(0.17857,0.91379,0.94828,0) },
                InstanceListEntry { customData: Qt.vector4d(0.19250,0.08621,0.18966,1) },
                InstanceListEntry { customData: Qt.vector4d(0.20643,0.25862,0.43103,2) },
                InstanceListEntry { customData: Qt.vector4d(0.22036,0.43103,0.67241,3) },
                InstanceListEntry { customData: Qt.vector4d(0.21429,0.29310,0.53448,0) },
                InstanceListEntry { customData: Qt.vector4d(0.22821,0.46552,0.77586,1) },
                InstanceListEntry { customData: Qt.vector4d(0.24214,0.63793,0.01724,2) },
                InstanceListEntry { customData: Qt.vector4d(0.25607,0.81034,0.25862,3) },
                InstanceListEntry { customData: Qt.vector4d(0.25000,0.67241,0.12069,0) },
                InstanceListEntry { customData: Qt.vector4d(0.26393,0.84483,0.36207,1) },
                InstanceListEntry { customData: Qt.vector4d(0.27786,0.01724,0.60345,2) },
                InstanceListEntry { customData: Qt.vector4d(0.29179,0.18966,0.84483,3) },
                InstanceListEntry { customData: Qt.vector4d(0.28571,0.05172,0.70690,0) },
                InstanceListEntry { customData: Qt.vector4d(0.29964,0.22414,0.94828,1) },
                InstanceListEntry { customData: Qt.vector4d(0.31357,0.39655,0.18966,2) },
                InstanceListEntry { customData: Qt.vector4d(0.32750,0.56897,0.43103,3) },
                InstanceListEntry { customData: Qt.vector4d(0.32143,0.43103,0.29310,0) },
                InstanceListEntry { customData: Qt.vector4d(0.33536,0.60345,0.53448,1) },
                InstanceListEntry { customData: Qt.vector4d(0.34929,0.77586,0.77586,2) },
                InstanceListEntry { customData: Qt.vector4d(0.36321,0.94828,0.01724,3) },
                InstanceListEntry { customData: Qt.vector4d(0.35714,0.81034,0.87931,0) },
                InstanceListEntry { customData: Qt.vector4d(0.37107,0.98276,0.12069,1) },
                InstanceListEntry { customData: Qt.vector4d(0.38500,0.15517,0.36207,2) },
                InstanceListEntry { customData: Qt.vector4d(0.39893,0.32759,0.60345,3) },
                InstanceListEntry { customData: Qt.vector4d(0.39286,0.18966,0.46552,0) },
                InstanceListEntry { customData: Qt.vector4d(0.40679,0.36207,0.70690,1) },
                InstanceListEntry { customData: Qt.vector4d(0.42071,0.53448,0.94828,2) },
                InstanceListEntry { customData: Qt.vector4d(0.43464,0.70690,0.18966,3) },
                InstanceListEntry { customData: Qt.vector4d(0.42857,0.56897,0.05172,0) },
                InstanceListEntry { customData: Qt.vector4d(0.44250,0.74138,0.29310,1) },
                InstanceListEntry { customData: Qt.vector4d(0.45643,0.91379,0.53448,2) },
                InstanceListEntry { customData: Qt.vector4d(0.47036,0.08621,0.77586,3) },
                InstanceListEntry { customData: Qt.vector4d(0.46429,0.94828,0.63793,0) },
                InstanceListEntry { customData: Qt.vector4d(0.47821,0.12069,0.87931,1) },
                InstanceListEntry { customData: Qt.vector4d(0.49214,0.29310,0.12069,2) },
                InstanceListEntry { customData: Qt.vector4d(0.50607,0.46552,0.36207,3) },
                InstanceListEntry { customData: Qt.vector4d(0.50000,0.32759,0.22414,0) },
                InstanceListEntry { customData: Qt.vector4d(0.51393,0.50000,0.46552,1) },
                InstanceListEntry { customData: Qt.vector4d(0.52786,0.67241,0.70690,2) },
                InstanceListEntry { customData: Qt.vector4d(0.54179,0.84483,0.94828,3) },
                InstanceListEntry { customData: Qt.vector4d(0.53571,0.70690,0.81034,0) },
                InstanceListEntry { customData: Qt.vector4d(0.54964,0.87931,0.05172,1) },
                InstanceListEntry { customData: Qt.vector4d(0.56357,0.05172,0.29310,2) },
                InstanceListEntry { customData: Qt.vector4d(0.57750,0.22414,0.53448,3) },
                InstanceListEntry { customData: Qt.vector4d(0.57143,0.08621,0.39655,0) },
                InstanceListEntry { customData: Qt.vector4d(0.58536,0.25862,0.63793,1) },
                InstanceListEntry { customData: Qt.vector4d(0.59929,0.43103,0.87931,2) },
                InstanceListEntry { customData: Qt.vector4d(0.61321,0.60345,0.12069,3) },
                InstanceListEntry { customData: Qt.vector4d(0.60714,0.46552,0.98276,0) },
                InstanceListEntry { customData: Qt.vector4d(0.62107,0.63793,0.22414,1) },
                InstanceListEntry { customData: Qt.vector4d(0.63500,0.81034,0.46552,2) },
                InstanceListEntry { customData: Qt.vector4d(0.64893,0.98276,0.70690,3) },
                InstanceListEntry { customData: Qt.vector4d(0.64286,0.84483,0.56897,0) },
                InstanceListEntry { customData: Qt.vector4d(0.65679,0.01724,0.81034,1) },
                InstanceListEntry { customData: Qt.vector4d(0.67071,0.18966,0.05172,2) },
                InstanceListEntry { customData: Qt.vector4d(0.68464,0.36207,0.29310,3) },
                InstanceListEntry { customData: Qt.vector4d(0.67857,0.22414,0.15517,0) },
                InstanceListEntry { customData: Qt.vector4d(0.69250,0.39655,0.39655,1) },
                InstanceListEntry { customData: Qt.vector4d(0.70643,0.56897,0.63793,2) },
                InstanceListEntry { customData: Qt.vector4d(0.72036,0.74138,0.87931,3) },
                InstanceListEntry { customData: Qt.vector4d(0.71429,0.60345,0.74138,0) },
                InstanceListEntry { customData: Qt.vector4d(0.72821,0.77586,0.98276,1) },
                InstanceListEntry { customData: Qt.vector4d(0.74214,0.94828,0.22414,2) },
                InstanceListEntry { customData: Qt.vector4d(0.75607,0.12069,0.46552,3) },
                InstanceListEntry { customData: Qt.vector4d(0.75000,0.98276,0.32759,0) },
                InstanceListEntry { customData: Qt.vector4d(0.76393,0.15517,0.56897,1) },
                InstanceListEntry { customData: Qt.vector4d(0.77786,0.32759,0.81034,2) },
                InstanceListEntry { customData: Qt.vector4d(0.79179,0.50000,0.05172,3) },
                InstanceListEntry { customData: Qt.vector4d(0.78571,0.36207,0.91379,0) },
                InstanceListEntry { customData: Qt.vector4d(0.79964,0.53448,0.15517,1) },
                InstanceListEntry { customData: Qt.vector4d(0.81357,0.70690,0.39655,2) },
                InstanceListEntry { customData: Qt.vector4d(0.82750,0.87931,0.63793,3) },
                InstanceListEntry { customData: Qt.vector4d(0.82143,0.74138,0.50000,0) },
                InstanceListEntry { customData: Qt.vector4d(0.83536,0.91379,0.74138,1) },
                InstanceListEntry { customData: Qt.vector4d(0.84929,0.08621,0.98276,2) },
                InstanceListEntry { customData: Qt.vector4d(0.86321,0.25862,0.22414,3) },
                InstanceListEntry { customData: Qt.vector4d(0.85714,0.12069,0.08621,0) },
                InstanceListEntry { customData: Qt.vector4d(0.87107,0.29310,0.32759,1) },
                InstanceListEntry { customData: Qt.vector4d(0.88500,0.46552,0.56897,2) },
                InstanceListEntry { customData: Qt.vector4d(0.89893,0.63793,0.81034,3) },
                InstanceListEntry { customData: Qt.vector4d(0.89286,0.50000,0.67241,0) },
                InstanceListEntry { customData: Qt.vector4d(0.90679,0.67241,0.91379,1) },
                InstanceListEntry { customData: Qt.vector4d(0.92071,0.84483,0.15517,2) },
                InstanceListEntry { customData: Qt.vector4d(0.93464,0.01724,0.39655,3) },
                InstanceListEntry { customData: Qt.vector4d(0.92857,0.87931,0.25862,0) },
                InstanceListEntry { customData: Qt.vector4d(0.94250,0.05172,0.50000,1) },
                InstanceListEntry { customData: Qt.vector4d(0.95643,0.22414,0.74138,2) },
                InstanceListEntry { customData: Qt.vector4d(0.97036,0.39655,0.98276,3) },
                InstanceListEntry { customData: Qt.vector4d(0.96429,0.25862,0.84483,0) },
                InstanceListEntry { customData: Qt.vector4d(0.97821,0.43103,0.08621,1) },
                InstanceListEntry { customData: Qt.vector4d(0.99214,0.60345,0.32759,2) },
                InstanceListEntry { customData: Qt.vector4d(1.00607,0.77586,0.56897,3) }
            ]
        }
        materials: CustomMaterial {
            shadingMode: CustomMaterial.Unshaded
            cullMode: Material.NoCulling
            depthDrawMode: Material.NeverDepthDraw
            sourceBlend: CustomMaterial.SrcAlpha
            destinationBlend: CustomMaterial.OneMinusSrcAlpha
            vertexShader: "SakuraCabinFlow.vert"
            fragmentShader: "SakuraCabinFlow.frag"
            property real flowTime: flow.phase
            property real flowAmount: flow.fanLevel
            property real flowAim: flow.aim
            property real flowWarmth: Math.max(0, Math.min(1, (flow.temperature - 19) / 8))
        }
    }
}