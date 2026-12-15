pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    property string cordColor: "#dfe6f2"
    property bool active: true
    property bool animated: true
    readonly property var bulbColors: ["#ff6b5e", "#ffc94d", "#6ee7a8", "#7ec8f2"]
    readonly property var colorPattern: [0, 1, 2, 3, 1, 0, 3, 2, 1, 3, 0, 2]
    readonly property var sagPattern: [0.78, 1, 0.87, 0.94, 0.72, 0.96, 0.83]
    readonly property var offsetPattern: [-0.12, 0.08, -0.05, 0.13, -0.09, 0.04, 0.11]
    property var bulbStates: ({})

    readonly property int bulbCount: Math.max(6, Math.round(root.width / 92))
    readonly property real endInset: Math.min(18, root.width * 0.08)
    readonly property real spacing: Math.max(0, root.width - 2 * root.endInset) / root.bulbCount
    readonly property real sag: Math.max(8, Math.min(26, root.spacing * 0.3))
    readonly property real bulbSize: Math.max(6, Math.min(10, root.spacing * 0.28))
    readonly property real cordTop: 14
    readonly property real wireHeight: 4

    implicitHeight: root.cordTop + root.sag + root.wireHeight + root.bulbSize * 2

    function spanSag(index: int): real {
        return root.sag * root.sagPattern[index % root.sagPattern.length];
    }

    function spanOffset(index: int): real {
        return root.spacing * root.offsetPattern[index % root.offsetPattern.length];
    }

    function clickAt(x: real, y: real): bool {
        for (let i = 0; i < bulbs.count; ++i) {
            const bulb = bulbs.itemAt(i);
            if (bulb && x >= bulb.x && x <= bulb.x + bulb.width && y >= bulb.y && y <= bulb.y + bulb.height) {
                const next = Object.assign({}, root.bulbStates);
                next[i] = next[i] === false;
                root.bulbStates = next;
                return true;
            }
        }
        return false;
    }

    Canvas {
        id: cord

        anchors.fill: parent

        property string penColor: root.cordColor
        onPenColorChanged: cord.requestPaint()
        onWidthChanged: cord.requestPaint()
        onHeightChanged: cord.requestPaint()

        onPaint: {
            const ctx = cord.getContext("2d");
            ctx.clearRect(0, 0, cord.width, cord.height);
            ctx.globalAlpha = 0.55;
            ctx.strokeStyle = cord.penColor;
            ctx.lineWidth = 1.6;
            ctx.lineCap = "round";
            ctx.beginPath();
            ctx.moveTo(root.endInset, root.cordTop);
            for (let i = 0; i < root.bulbCount; ++i) {
                const left = root.endInset + i * root.spacing;
                ctx.quadraticCurveTo(left + root.spacing / 2 + root.spanOffset(i), root.cordTop + root.spanSag(i) * 2, left + root.spacing, root.cordTop);
            }
            ctx.stroke();
            ctx.beginPath();
            ctx.moveTo(root.endInset + 2, root.cordTop);
            ctx.arc(root.endInset, root.cordTop, 2, 0, Math.PI * 2);
            ctx.moveTo(root.width - root.endInset + 2, root.cordTop);
            ctx.arc(root.width - root.endInset, root.cordTop, 2, 0, Math.PI * 2);
            ctx.fillStyle = cord.penColor;
            ctx.fill();
        }
    }

    Repeater {
        id: bulbs
        model: root.bulbCount

        Item {
            id: bulb

            required property int index

            objectName: "garlandBulb" + index
            readonly property color bulbColor: root.bulbColors[root.colorPattern[index % root.colorPattern.length]]
            readonly property bool lit: root.bulbStates[index] !== false
            property real twinkle: 0.58
            readonly property real brightness: root.animated && root.active ? twinkle : 0.8

            x: root.endInset + (index + 0.5) * root.spacing + root.spanOffset(index) / 2 - width / 2
            y: root.cordTop + root.spanSag(index)
            width: root.bulbSize * 2
            height: root.wireHeight + width

            SequentialAnimation on twinkle {
                objectName: "twinkleAnimation"
                loops: Animation.Infinite
                running: root.active && root.animated

                PauseAnimation {
                    duration: (bulb.index * 271) % 1500
                }

                NumberAnimation {
                    from: 0.58
                    to: 0.95
                    duration: 1800 + (bulb.index * 431) % 1600
                    easing.type: Easing.InOutSine
                }

                NumberAnimation {
                    from: 0.95
                    to: 0.58
                    duration: 2400 + (bulb.index * 617) % 2200
                    easing.type: Easing.InOutSine
                }
            }

            Rectangle {
                width: 1.2
                height: root.wireHeight
                anchors.horizontalCenter: parent.horizontalCenter
                color: root.cordColor
                opacity: 0.55
            }

            Rectangle {
                id: glow

                y: root.wireHeight
                width: parent.width
                height: width
                radius: width / 2
                anchors.horizontalCenter: parent.horizontalCenter
                color: bulb.bulbColor
                opacity: bulb.lit ? 0.06 + 0.16 * bulb.brightness : 0
            }

            Rectangle {
                objectName: "bulbSocket"
                y: root.wireHeight
                width: root.bulbSize * 0.45
                height: root.bulbSize * 0.55
                radius: width * 0.25
                anchors.horizontalCenter: parent.horizontalCenter
                color: root.cordColor
                opacity: 0.8
            }

            Rectangle {
                objectName: "bulbCore"
                width: root.bulbSize
                height: root.bulbSize * 1.2
                radius: width / 2
                anchors.centerIn: glow
                color: bulb.bulbColor
                opacity: bulb.lit ? 0.55 + 0.45 * bulb.brightness : 0.15
            }
        }
    }
}
