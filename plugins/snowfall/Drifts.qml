pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    required property string snowColour
    required property real bottomDepth
    property bool active: true
    property real progress: 0
    property var dents: []
    readonly property real brushRadius: 42
    readonly property real dentSpacing: 12
    readonly property real growth: 0.45 + 0.55 * Math.sqrt(Math.max(0, Math.min(1, progress)))
    readonly property real bankTop: root.height - root.bottomDepth * root.growth
    property double lastTick: 0

    function digAt(x: real): void {
        if (root.width <= 0 || !isFinite(x))
            return;
        const centre = Math.max(0, Math.min(root.width, x));
        const next = root.dents.slice();
        const first = Math.max(0, Math.floor((centre - root.brushRadius) / root.dentSpacing));
        const last = Math.min(Math.ceil(root.width / root.dentSpacing), Math.ceil((centre + root.brushRadius) / root.dentSpacing));
        for (let i = first; i <= last; ++i) {
            const distance = Math.abs(i * root.dentSpacing - centre) / root.brushRadius;
            const weight = Math.max(0, 1 - distance * distance);
            next[i] = Math.min(0.65, (next[i] || 0) + weight * 0.17);
        }
        root.dents = next;
    }

    function ridgeAt(x: real): real {
        const position = x / root.dentSpacing;
        const index = Math.floor(position);
        const fraction = position - index;
        const dent = (root.dents[index] || 0) * (1 - fraction) + (root.dents[index + 1] || 0) * fraction;
        const ridge = 0.34 + 0.13 * Math.sin(x / 190 + 0.8) + 0.09 * Math.sin(x / 73 + 1.4) + 0.04 * Math.sin(x / 32);
        return Math.max(0.1, Math.min(0.94, ridge + dent));
    }

    onActiveChanged: lastTick = 0

    Timer {
        interval: 1000
        repeat: true
        running: root.active && root.progress < 1
        onTriggered: {
            const now = Date.now();
            if (root.lastTick > 0)
                root.progress = Math.min(1, root.progress + Math.min(2000, Math.max(0, now - root.lastTick)) / 1800000);
            root.lastTick = now;
        }
    }

    Canvas {
        id: bank

        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
        }
        height: Math.max(1, root.bottomDepth)
        property color paintFill: root.snowColour
        onPaintFillChanged: requestPaint()

        transform: Scale {
            origin.y: bank.height
            yScale: root.growth
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        Connections {
            target: root
            function onDentsChanged() { bank.requestPaint(); }
        }

        onPaint: {
            const ctx = bank.getContext("2d");
            ctx.reset();
            ctx.clearRect(0, 0, bank.width, bank.height);
            if (bank.width <= 0)
                return;
            const bottom = bank.height;
            const gradient = ctx.createLinearGradient(0, 0, 0, bottom);
            gradient.addColorStop(0, Qt.rgba(bank.paintFill.r, bank.paintFill.g, bank.paintFill.b, 0.98));
            gradient.addColorStop(1, Qt.rgba(bank.paintFill.r * 0.84, bank.paintFill.g * 0.88, bank.paintFill.b * 0.94, 0.94));
            ctx.fillStyle = gradient;
            ctx.beginPath();
            ctx.moveTo(0, bottom);
            ctx.lineTo(0, bottom * root.ridgeAt(0));
            for (let x = 8; x < bank.width; x += 8)
                ctx.lineTo(x, bottom * root.ridgeAt(x));
            ctx.lineTo(bank.width, bottom * root.ridgeAt(bank.width));
            ctx.lineTo(bank.width, bottom);
            ctx.closePath();
            ctx.fill();
        }
    }
}
