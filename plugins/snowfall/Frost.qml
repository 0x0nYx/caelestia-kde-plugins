pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    required property real edgeDepth
    required property color tint

    readonly property int depth: Math.max(1, Math.round(root.edgeDepth))
    property var cleared: []

    function clearBetween(x1: real, y1: real, x2: real, y2: real): void {
        const distance = Math.hypot(x2 - x1, y2 - y1);
        const steps = Math.max(1, Math.ceil(distance / 16));
        const next = root.cleared.slice();
        const previousCount = next.length;
        for (let i = 0; i <= steps; ++i) {
            const x = x1 + (x2 - x1) * i / steps;
            const y = y1 + (y2 - y1) * i / steps;
            if (x <= root.depth || x >= root.width - root.depth || y <= root.depth || y >= root.height - root.depth)
                next.push(Qt.point(x, y));
        }
        if (next.length === previousCount)
            return;
        if (next.length > 256)
            next.splice(0, next.length - 256);
        root.cleared = next;
    }

    Repeater {
        model: 4

        Canvas {
            id: edge

            required property int index
            readonly property bool horizontal: index < 2
            x: index === 3 ? root.width - width : 0
            y: index === 1 ? root.height - height : 0
            width: horizontal ? root.width : root.depth
            height: horizontal ? root.depth : root.height
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            Connections {
                target: root
                function onClearedChanged() { edge.requestPaint(); }
                function onTintChanged() { edge.requestPaint(); }
            }

            onPaint: {
                const ctx = edge.getContext("2d");
                ctx.reset();
                ctx.clearRect(0, 0, edge.width, edge.height);
                const reverse = edge.index === 1 || edge.index === 3;
                const gradient = edge.horizontal
                    ? ctx.createLinearGradient(0, reverse ? edge.height : 0, 0, reverse ? 0 : edge.height)
                    : ctx.createLinearGradient(reverse ? edge.width : 0, 0, reverse ? 0 : edge.width, 0);
                gradient.addColorStop(0, root.tint);
                gradient.addColorStop(0.5, Qt.rgba(root.tint.r, root.tint.g, root.tint.b, root.tint.a * 0.3));
                gradient.addColorStop(1, Qt.rgba(root.tint.r, root.tint.g, root.tint.b, 0));
                ctx.fillStyle = gradient;
                ctx.fillRect(0, 0, edge.width, edge.height);
                ctx.globalCompositeOperation = "destination-out";
                ctx.fillStyle = "black";
                for (const point of root.cleared) {
                    ctx.beginPath();
                    ctx.arc(point.x - edge.x, point.y - edge.y, 28, 0, Math.PI * 2);
                    ctx.fill();
                }
                ctx.globalCompositeOperation = "source-over";
            }
        }
    }
}
