pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    required property string snowColor
    required property real bottomDepth
    property bool active: true
    property real progress: 0
    property var dents: []
    readonly property real brushRadius: 42
    readonly property real dentSpacing: 12
    readonly property real growth: 0.45 + 0.55 * Math.sqrt(Math.max(0, Math.min(1, progress)))
    readonly property real bankTop: root.height - root.bottomDepth * root.growth
    property double lastTick: 0

    function disturb(x: real, strength: real, radius: real): void {
        if (root.width <= 0 || !isFinite(x))
            return;
        const center = Math.max(0, Math.min(root.width, x));
        const next = root.dents.slice();
        const extent = Math.max(root.dentSpacing, radius);
        const first = Math.max(0, Math.floor((center - extent * 1.8) / root.dentSpacing));
        const last = Math.min(Math.ceil(root.width / root.dentSpacing), Math.ceil((center + extent * 1.8) / root.dentSpacing));
        for (let i = first; i <= last; ++i) {
            const distance = Math.abs(i * root.dentSpacing - center) / extent;
            const weight = distance < 1 ? Math.pow(1 - distance * distance, 2) : -0.22 * Math.max(0, 1 - Math.abs(distance - 1.35) / 0.45);
            next[i] = Math.max(-0.15, Math.min(0.65, (next[i] || 0) + weight * strength));
        }
        root.dents = next;
        if (root.active)
            settleTimer.start();
    }

    function digAt(x: real): void {
        root.disturb(x, 0.14, root.brushRadius);
    }

    function digBetween(from: real, to: real): void {
        const distance = Math.abs(to - from);
        if (distance === 0)
            return;
        const steps = Math.max(1, Math.ceil(distance / (root.dentSpacing * 0.75)));
        const strength = 0.055 * distance / (steps * root.dentSpacing * 0.75);
        for (let i = 1; i <= steps; ++i)
            root.disturb(from + (to - from) * i / steps, strength, root.brushRadius);
    }

    function surfaceY(x: real): real {
        return root.height - root.bottomDepth * root.growth * (1 - root.ridgeAt(x));
    }

    function ridgeAt(x: real): real {
        const position = x / root.dentSpacing;
        const index = Math.max(0, Math.floor(position));
        const fraction = position - index;
        const dent = (root.dents[index] || 0) * (1 - fraction) + (root.dents[index + 1] || 0) * fraction;
        const drift = 0.238 + 0.106 * Math.cos((x - 210) / 237) + 0.064 * Math.cos((x - 510) / 98)
            + 0.027 * Math.cos((x - 47) / 48) + 0.011 * Math.cos((x + 115) / 22) + 0.003 * Math.sin(x / 9.2)
            - 0.041 * Math.max(0, Math.cos((x - 745) / 107)) ** 8
            + 0.038 * Math.max(0, Math.cos((x - 1253) / 86)) ** 10;
        return Math.max(0.17, Math.min(0.84, drift + dent * 0.89));
    }

    onActiveChanged: {
        lastTick = 0;
        if (active && dents.some(value => value))
            settleTimer.start();
        else
            settleTimer.stop();
    }

    Timer {
        id: settleTimer
        interval: 100
        repeat: true
        onTriggered: {
            const dt = 0.1;
            const old = root.dents;
            const next = old.slice();
            let remaining = false;
            for (let i = 0; i < old.length; ++i) {
                const current = old[i] || 0;
                const left = i > 0 ? (old[i - 1] || 0) : current;
                const right = i + 1 < old.length ? (old[i + 1] || 0) : current;
                let value = current + (left + right - 2 * current) * 0.12;
                if (root.active)
                    value *= Math.exp(-dt / 90);
                if (Math.abs(value) < 0.0001)
                    value = 0;
                next[i] = value;
                remaining = remaining || value !== 0;
            }
            root.dents = next;
            if (!remaining)
                stop();
        }
    }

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
        property color paintFill: root.snowColor
        onPaintFillChanged: requestPaint()
        Connections {
            target: root
            function onGrowthChanged() { bank.requestPaint(); }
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
            ctx.save();
            ctx.translate(0, bank.height * (1 - root.growth));
            ctx.scale(1, root.growth);
            const bottom = bank.height;
            const pale = bank.paintFill;
            const cool = Qt.rgba(pale.r * 0.71, pale.g * 0.8, Math.min(1, pale.b * 0.965), 1);
            const shade = Qt.rgba(pale.r * 0.84, pale.g * 0.91, pale.b, 1);
            const light = Qt.rgba(Math.min(1, pale.r + 0.018), Math.min(1, pale.g + 0.018), pale.b * 0.985, 1);
            const warm = Qt.rgba(Math.min(1, pale.r + 0.033), Math.min(1, pale.g + 0.018), Math.max(0, pale.b - 0.035), 1);
            const surface = [];
            for (let x = -6; x <= bank.width + 6; x += 5)
                surface.push({ x: x, y: bottom * root.ridgeAt(x) });
            const paintBody = (fill, offset) => {
                ctx.beginPath();
                ctx.moveTo(-8, bottom + 8);
                for (const sample of surface)
                    ctx.lineTo(sample.x, sample.y + offset);
                ctx.lineTo(bank.width + 8, bottom + 8);
                ctx.closePath();
                ctx.fillStyle = fill;
                ctx.fill();
            };
            paintBody(cool, 7);
            paintBody(shade, 0);
            const shelf = [];
            let broad = -1000;
            for (const sample of surface) {
                if (sample.x < bank.width * 0.76)
                    broad = Math.max(broad, root.ridgeAt(sample.x));
                shelf.push(Math.min(sample.x * 0.05, Math.max(0, broad - 0.16) * bottom, Math.max(0, bottom - sample.y - 8)));
            }
            for (let i = 2; i < surface.length - 1; ++i) {
                const here = surface[i];
                const last = surface[i - 1];
                const around = Math.max(0, -(surface[i + 1].y - surface[i - 1].y) / (surface[i + 1].x - surface[i - 1].x));
                const slope = (here.y - last.y) / (here.x - last.x) + around * 0.36;
                const lift = Math.max(0, -slope);
                const drop = bottom - here.y;
                const intensity = Math.min(1, lift * 0.98);
                const run = Math.min(drop, 12 + 21 * intensity);
                const face = ctx.createLinearGradient(0, here.y, 7 + 19 * intensity, here.y + run);
                face.addColorStop(0, Qt.rgba(shade.r, shade.g, shade.b, 0.18 * intensity));
                face.addColorStop(0.18, Qt.rgba(shade.r, shade.g, shade.b, 0.08 * intensity));
                face.addColorStop(1, Qt.rgba(shade.r, shade.g, shade.b, 0));
                ctx.fillStyle = face;
                ctx.beginPath();
                ctx.moveTo(last.x, Math.max(last.y, here.y - 3));
                ctx.lineTo(here.x, here.y);
                ctx.lineTo(here.x + 5, here.y + run);
                ctx.lineTo(last.x + 2, last.y + run);
                ctx.closePath();
                ctx.fill();
                const sun = ctx.createLinearGradient(0, here.y, 7 + 16 * intensity, here.y + 12);
                sun.addColorStop(0, Qt.rgba(warm.r, warm.g, warm.b, 0.29 * intensity));
                sun.addColorStop(0.5, Qt.rgba(warm.r, warm.g, warm.b, 0.085));
                sun.addColorStop(1, Qt.rgba(warm.r, warm.g, warm.b, 0));
                ctx.fillStyle = sun;
                ctx.beginPath();
                ctx.moveTo(last.x, Math.max(last.y, here.y - 3));
                ctx.lineTo(here.x, here.y);
                ctx.lineTo(here.x + 4, here.y + 12);
                ctx.lineTo(last.x + 2, last.y + 12);
                ctx.closePath();
                ctx.fill();
            }
            ctx.lineCap = "round";
            for (let i = 2; i < surface.length - 1; ++i) {
                const here = surface[i];
                const previous = surface[i - 1];
                const y = here.y;
                const depth = bottom - y;
                const next = surface[i + 1];
                const lift = Math.max(0, -(next.y - previous.y) / (next.x - previous.x));
                const fold = Math.min(1, lift * 1.13);
                if (fold < 0.02 || bottom - y < 12)
                    continue;
                const length = 15 + 18 * Math.abs(Math.cos(i * 0.72));
                const hollow = ctx.createRadialGradient(here.x + length * 0.28, y + 4.5, 0.6, here.x + length * 0.28, y + 5.3, length * 0.88);
                hollow.addColorStop(0, Qt.rgba(cool.r, cool.g, cool.b, 0.09 + 0.11 * fold));
                hollow.addColorStop(0.58, Qt.rgba(cool.r, cool.g, cool.b, 0.042 + 0.044 * fold));
                hollow.addColorStop(1, Qt.rgba(cool.r, cool.g, cool.b, 0));
                ctx.save();
                ctx.translate(here.x + length * 0.33, y + 5.4 + 1.6 * fold);
                ctx.rotate(-0.24);
                ctx.scale(1, 0.34 + 0.1 * Math.abs(Math.cos(i * 0.4)));
                ctx.translate(-length * 0.33, -5.4);
                ctx.fillStyle = hollow;
                ctx.fillRect(-length * 0.22, -length * 0.26, length * 1.15, length);
                ctx.restore();
            }
            for (let n = 0; n < 142; ++n) {
                const x = ((n * 149 + 67) % 2413) / 2413 * (bank.width + 28) - 14;
                const depth = 8 + ((n * 67 + 2) % 286) / 286 * (bottom - 14);
                const reach = (n % 5 === 1 || n % 11 === 4) ? 14 + n % 27 : 6 + n % 15;
                const slope = 0.083 + (n % 7) * 0.019;
                const rise = Math.min(6.5, reach * slope);
                const span = ctx.createLinearGradient(x, depth, x + reach, depth - rise);
                span.addColorStop(0, Qt.rgba(warm.r, warm.g, warm.b, 0));
                span.addColorStop(0.52, Qt.rgba(warm.r, warm.g, warm.b, 0.089));
                span.addColorStop(1, Qt.rgba(warm.r, warm.g, warm.b, 0));
                ctx.strokeStyle = span;
                ctx.lineWidth = 0.43 + (n % 5) * 0.1;
                ctx.beginPath();
                ctx.moveTo(x, depth);
                ctx.quadraticCurveTo(x + reach * 0.41, depth + 0.5, x + reach, depth - rise);
                ctx.stroke();
                const run = ctx.createLinearGradient(x + 0.9, depth + 1.8, x + reach * 0.59, depth - 1.3);
                run.addColorStop(0, Qt.rgba(cool.r, cool.g, cool.b, 0));
                run.addColorStop(0.51, Qt.rgba(cool.r, cool.g, cool.b, 0.083));
                run.addColorStop(1, Qt.rgba(cool.r, cool.g, cool.b, 0));
                ctx.strokeStyle = run;
                ctx.lineWidth = 0.7;
                ctx.beginPath();
                ctx.moveTo(x + 0.1, depth + 2.2);
                ctx.quadraticCurveTo(x + reach * 0.23, depth + 2.1, x + reach * 0.56, depth - 0.99);
                ctx.stroke();
            }
            for (let n = 0; n < 16; ++n) {
                const x = ((n * 241 + 74) % 997) / 997 * bank.width;
                const depth = 8 + ((n * 53 + 22) % 79) / 79 * (bottom * 0.72);
                const y = bottom * root.ridgeAt(x) + Math.min(depth, bottom - 2);
                const sweep = 1.15 + (n % 7) * 0.14;
                const glint = ctx.createLinearGradient(x - sweep, y, x + sweep, y);
                glint.addColorStop(0, Qt.rgba(warm.r, warm.g, warm.b, 0));
                glint.addColorStop(0.45, Qt.rgba(warm.r, warm.g, warm.b, 0.48));
                glint.addColorStop(1, Qt.rgba(warm.r, warm.g, warm.b, 0));
                ctx.strokeStyle = glint;
                ctx.lineWidth = 0.9;
                ctx.beginPath();
                ctx.moveTo(x - sweep, y + 0.15);
                ctx.quadraticCurveTo(x, y - 0.35, x + sweep, y - 0.22);
                ctx.stroke();
            }
            ctx.restore();
        }
}
}
