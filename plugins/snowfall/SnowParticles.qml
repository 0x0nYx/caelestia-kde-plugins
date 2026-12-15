pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Particles

Item {
    id: root

    required property int count
    required property real speed
    required property real wind
    required property color tint
    property bool active: true
    property bool pointerActive: false
    property real pointerX: 0
    property real pointerY: 0
    property bool foxActive: false
    property real foxX: 0
    property real foxY: 0

    ParticleSystem {
        id: particles
        objectName: "snowSystem"
        running: root.active && root.width > 0 && root.height > 0
    }

    Repeater {
        model: 3

        Emitter {
            id: emitter
            required property int index

            objectName: "snowEmitter" + index
            readonly property int layerCount: Math.floor(root.count / 3) + (index < root.count % 3 ? 1 : 0)
            readonly property real layerSpeed: root.speed * (0.75 + index * 0.25)
            readonly property int lifetime: Math.max(1000, Math.round((root.height + 20) / layerSpeed * 1000))

            system: particles
            width: root.width
            y: -10
            emitRate: layerCount * 1000 / lifetime
            lifeSpan: lifetime
            startTime: lifetime
            maximumEmitted: layerCount + 1
            size: 5
            sizeVariation: 2
            velocity: PointDirection {
                y: emitter.layerSpeed
                xVariation: root.wind
            }
        }
    }

    Wander {
        system: particles
        anchors.fill: parent
        xVariance: 8
        yVariance: 0
        pace: 8
        affectedParameter: Wander.Position
    }

    Attractor {
        objectName: "pointerWind"
        system: particles
        enabled: root.active && root.pointerActive
        x: root.pointerX - width / 2
        y: root.pointerY - height / 2
        width: 140
        height: 140
        pointX: width / 2
        pointY: height / 2
        strength: -80
        affectedParameter: Attractor.Velocity
        proportionalToDistance: Attractor.Constant
    }

    Attractor {
        system: particles
        enabled: root.active && root.foxActive
        x: root.foxX - width / 2
        y: root.foxY - height / 2
        width: 110
        height: 110
        pointX: width / 2
        pointY: height / 2
        strength: -35
        affectedParameter: Attractor.Velocity
        proportionalToDistance: Attractor.Constant
    }

    ImageParticle {
        system: particles
        source: "flake.svg"
        color: root.tint
        alpha: 0.65
        alphaVariation: 0.25
        entryEffect: ImageParticle.None
    }
}
