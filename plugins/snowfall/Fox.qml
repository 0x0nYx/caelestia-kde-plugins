pragma ComponentBehavior: Bound

import QtQuick

Item {
    id: root

    required property Drifts drifts
    property var desktop: null
    property real bottomInset: 0
    property bool motionEnabled: true
    property real vx: 0
    property real vy: 0
    property bool dragging: false
    property bool grounded: true
    property bool facingRight: true
    property string action: "idle"
    readonly property real elapsed: clock / clipFps
    readonly property real phase: clock
    property real clock: 0
    property real clipSeconds: 0
    property real clipFps: 14
    property int clipFrame: 0
    property int launchedFrame: 0
    property bool launched: false
    property real dragVx: 0
    property real dragVy: 0
    property double lastDragTime: 0
    property point grabOffset
    readonly property var frameCounts: [5, 14, 8, 11, 5, 6, 7]
    readonly property var rows: ({ idle: 0, walk: 1, run: 2, pounce: 3, leap: 4, sleep: 5, sniff: 6 })
    readonly property var clipSecondsFor: ({ idle: 2.2, walk: 4.0, run: 2.2, pounce: 2.6, leap: 1.15, sleep: 2.8, sniff: 3.6 })
    readonly property var clipFpsFor: ({ idle: 6, walk: 12, run: 13, pounce: 10, leap: 5, sleep: 2.2, sniff: 10 })
    readonly property int row: rows[action] ?? 0
    readonly property int frame: clipFrame
    readonly property real physicsScale: spriteScale / 3
    readonly property real spriteScale: 4.5
    readonly property real contactX: x + width / 2 + (facingRight ? 12 : -12) * physicsScale
    readonly property real floorY: Math.max(0, (drifts.visible ? drifts.surfaceY(contactX) : parent.height - bottomInset) - height)
    readonly property real maxX: Math.max(0, parent.width - width)
    readonly property real maxY: Math.max(0, parent.height - bottomInset - height)
    readonly property bool running: visible && motionEnabled && !dragging
    property real targetX: 0

    width: 32 * spriteScale
    height: 32 * spriteScale
    x: (parent.width - width) / 2
    y: floorY

    Component.onCompleted: {
        targetX = Math.max(0, Math.min(maxX, x));
        clipSeconds = clipSecondsFor[action];
        clipFps = clipFpsFor[action];
    }

    Component.onDestruction: {
        clock = 0;
        action = "idle";
        grounded = true;
        dragging = false;
        launched = false;
    }

    signal disturbed(real x, real strength, real radius)

    function chooseAction(forced): void {
        const options = drifts.visible ? ["idle", "walk", "run", "pounce", "leap", "sleep", "sniff"]
            : ["idle", "walk", "run", "leap", "sleep", "sniff"];
        action = options.includes(forced) ? forced : options[Math.floor(Math.random() * options.length)];
        clock = 0;
        clipSeconds = clipSecondsFor[action];
        clipFps = clipFpsFor[action];
        clipFrame = 0;
        launchedFrame = 0;
        launched = false;
        if (action === "walk" || action === "run") {
            facingRight = root.x >= maxX - 1 ? false : root.x <= 1 ? true : Math.random() < 0.5;
            const travel = (action === "walk" ? 7 / (frameCounts[row] / 12) : 9 / (frameCounts[row] / 13)) * physicsScale;
            targetX = Math.max(0, Math.min(maxX, root.x + (facingRight ? travel : -travel)));
        } else if (action === "pounce") {
            const distance = 240 * 0.40 * physicsScale;
            const aim = root.x + (root.x > maxX / 2 ? -distance : distance);
            targetX = Math.max(0, Math.min(maxX, aim));
            facingRight = targetX >= root.x;
        } else {
            targetX = root.x;
        }
        vx = 0;
    }

    function tick(dt: real): void {
        if (typeof dt !== "number" || !isFinite(dt))
            return;
        dt = Math.min(0.05, Math.max(0, dt));
        if (dragging || !motionEnabled)
            return;
        clock += dt;
        const count = frameCounts[row];
        const frameFloat = clock * clipFps;
        if (!grounded) {
            vy += 650 * dt;
            x += vx * dt;
            y += vy * dt;
            if (vy >= 0 && y >= floorY) {
                const impact = vy;
                y = floorY;
                vy = 0;
                vx = 0;
                grounded = true;
                clipSeconds = (action === "pounce" || action === "leap") && launchedFrame > 0 ? clipSecondsFor[action] : 0.8;
                clipFrame = Math.max(0, count - 1);
                clock = clipFrame / clipFps;
                if (drifts.visible && impact > 45)
                    disturbed(contactX, Math.min(0.22, impact / 2500), 30 * physicsScale);
            }
        } else if (action === "walk" || action === "run") {
            const fromX = root.x;
            const nextX = Math.max(0, Math.min(maxX, targetX));
            root.x = fromX + (nextX - fromX) * Math.min(1, clipFps * dt);
            if (Math.abs(nextX - maxX) < 0.01 || Math.abs(nextX) < 0.01)
                facingRight = Math.abs(nextX) < 0.01;
            y = floorY;
            if (frameFloat >= count && Math.abs(nextX - root.x) < 0.1) {
                action = "idle";
                clipFrame = 0;
                clock = 0;
                clipSeconds = 1.2;
                clipFps = clipFpsFor.idle;
                vx = 0;
            }
        } else {
            y = floorY;
            if (action === "pounce" && !launched && frameFloat >= 7) {
                launched = true;
                grounded = false;
                launchedFrame = 7;
                targetX = Math.max(0, Math.min(maxX, root.x + (facingRight ? 240 * 0.40 : -240 * 0.40) * physicsScale));
                facingRight = targetX >= root.x;
                x = Math.max(0, Math.min(maxX, root.x));
                vx = (facingRight ? 1 : -1) * 240 * physicsScale;
                vy = -300;
                if (drifts.visible)
                    disturbed(contactX, 0.09, 26 * physicsScale);
            } else if (action === "leap" && !launched && frameFloat >= 2.72) {
                launched = true;
                grounded = false;
                launchedFrame = 2;
                x = Math.max(0, Math.min(maxX, root.x));
                vx = (facingRight ? 1 : -1) * 65 * physicsScale;
                vy = -190;
            }
        }
        clipFrame = Math.max(0, Math.min(count - 1, Math.floor(Math.min(clock, clipSeconds) * clipFps)));
        if (clock >= clipSeconds && (action === "walk" || action === "run")) {
            action = "idle";
            clipFrame = 0;
            clock = 0;
            clipSeconds = 1.2;
            clipFps = clipFpsFor.idle;
            vx = 0;
        } else if (clock >= clipSeconds + (action === "idle" || action === "sleep" ? 3 : 0.8)) {
            chooseAction();
        }
        if (y < 0) {
            y = 0;
            vy = Math.abs(vy) * 0.5;
        }
        if (clock >= clipSeconds && grounded && (action === "pounce" || action === "leap")) {
            action = "idle";
            clock = 0;
            clipFrame = 0;
            clipSeconds = 0.8;
            clipFps = clipFpsFor.idle;
        }
    }

    onMaxXChanged: x = Math.max(0, Math.min(maxX, x))
    onMaxYChanged: y = Math.max(0, Math.min(maxY, y))

    Image {
        anchors.fill: parent
        source: "fox.png"
        sourceClipRect: Qt.rect(root.frame * 32, root.row * 32, 32, 32)
        fillMode: Image.Stretch
        smooth: false
        mirror: !root.facingRight
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton
        preventStealing: true
        cursorShape: root.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor

        onPressed: mouse => {
            if (root.desktop) {
                const point = root.desktop.mapFromItem(root, mouse.x, mouse.y);
                if (root.desktop.iconAt(point.x, point.y)) {
                    mouse.accepted = false;
                    return;
                }
            }
            root.dragging = true;
            root.grabOffset = Qt.point(mouse.x, mouse.y);
            root.vx = 0;
            root.vy = 0;
            root.dragVx = 0;
            root.dragVy = 0;
            root.lastDragTime = Date.now();
            root.action = "leap";
            root.clock = 62;
            root.clipFps = 14;
            root.clipSeconds = 3.6;
            root.clipFrame = 2;
            root.launched = true;
            root.launchedFrame = 2;
        }
        onPositionChanged: mouse => {
            if (!root.dragging)
                return;
            const now = Date.now();
            const dt = Math.max(1, now - root.lastDragTime) / 1000;
            const nx = Math.max(0, Math.min(root.maxX, root.x + mouse.x - root.grabOffset.x));
            const ny = Math.max(0, Math.min(root.maxY, root.y + mouse.y - root.grabOffset.y));
            root.dragVx = Math.max(-900, Math.min(900, (nx - root.x) / dt));
            root.dragVy = Math.max(-900, Math.min(900, (ny - root.y) / dt));
            root.x = nx;
            root.y = ny;
            root.lastDragTime = now;
        }
        onReleased: {
            root.dragging = false;
            if (root.motionEnabled) {
                const fresh = Date.now() - root.lastDragTime < 120;
                root.vx = fresh ? root.dragVx : 0;
                root.vy = fresh ? root.dragVy : 0;
                root.grounded = false;
            } else {
                root.y = root.floorY;
                root.grounded = true;
            }
        }
        onCanceled: {
            root.dragging = false;
            root.vx = 0;
            root.vy = 0;
            root.grounded = false;
        }
    }

    FrameAnimation {
        running: root.running
        onTriggered: root.tick(frameTime)
    }
}
