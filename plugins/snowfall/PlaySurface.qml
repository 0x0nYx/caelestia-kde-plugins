pragma ComponentBehavior: Bound

import QtQuick

MouseArea {
    id: root

    required property SnowParticles snow
    required property Frost frost
    required property Drifts drifts
    required property Garland garland
    required property real bankDepth
    property var desktop: null
    property Item fox: null
    property bool bankInteraction: false
    property bool sceneInteraction: false

    hoverEnabled: sceneInteraction
    acceptedButtons: Qt.LeftButton
    property real previousX: 0
    property real previousY: 0
    property real keyboardX: width / 2
    property bool showHint: false
    activeFocusOnTab: enabled && sceneInteraction && drifts.visible

    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("Snowbank. Use left and right arrows to move, space to dig.")

    Component.onCompleted: {
        if (root.enabled && root.sceneInteraction) {
            root.showHint = true;
            hintTimer.restart();
        }
    }

    onEnabledChanged: {
        if (!enabled) {
            root.snow.pointerActive = false;
            root.showHint = false;
            hintTimer.stop();
        } else if (root.sceneInteraction) {
            root.showHint = true;
            hintTimer.restart();
        }
    }

    Keys.onPressed: event => {
        if (!root.sceneInteraction || !root.drifts.visible)
            return;
        if (event.key === Qt.Key_Left || event.key === Qt.Key_Right) {
            root.keyboardX = Math.max(0, Math.min(root.width, root.keyboardX + (event.key === Qt.Key_Left ? -24 : 24)));
            event.accepted = true;
        } else if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
            root.drifts.digAt(root.keyboardX);
            event.accepted = true;
        } else if (event.key === Qt.Key_Escape && root.showHint) {
            root.showHint = false;
            hintTimer.stop();
            event.accepted = true;
        }
    }

    Timer {
        id: hintTimer
        interval: 9000
        onTriggered: root.showHint = false
    }

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(0, root.drifts.height - root.bankDepth * root.drifts.growth - height - 12)
        width: Math.min(root.width - 16, hintText.implicitWidth + 24)
        height: hintText.implicitHeight + 16
        visible: root.showHint && root.drifts.visible && width > 0
        radius: 8
        color: "#e8202735"
        z: 1

        Text {
            id: hintText
            anchors.centerIn: parent
            width: parent.width - 24
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: "white"
            text: qsTr("Drag to dig. Tab to focus, arrows to move, Space to dig.")
        }
    }

    Rectangle {
        x: root.keyboardX - width / 2
        y: Math.max(0, root.drifts.height - root.bankDepth * root.drifts.growth - height)
        width: 3
        height: 12
        radius: 1.5
        color: "white"
        border.color: "#566879"
        border.width: 1
        visible: root.activeFocus && root.drifts.visible
    }

    onEntered: {
        if (!root.sceneInteraction)
            return;
        root.snow.pointerX = mouseX;
        root.snow.pointerY = mouseY;
        root.snow.pointerActive = true;
    }
    onExited: root.snow.pointerActive = false
    onPressed: mouse => {
        if (root.fox && root.fox.visible) {
            const foxPoint = root.fox.mapFromItem(root, mouse.x, mouse.y);
            if (root.fox.contains(foxPoint)) {
                mouse.accepted = false;
                return;
            }
        }
        if (root.desktop) {
            const point = root.desktop.mapFromItem(root, mouse.x, mouse.y);
            if (root.desktop.iconAt(point.x, point.y)) {
                mouse.accepted = false;
                return;
            }
        }
        root.previousX = mouse.x;
        root.previousY = mouse.y;
        if (root.sceneInteraction && root.garland.visible && mouse.y >= root.garland.y && mouse.y <= root.garland.y + root.garland.height
                && root.garland.clickAt(mouse.x, mouse.y - root.garland.y))
            return;
        if (root.bankInteraction && root.drifts.visible && mouse.y >= root.drifts.bankTop && mouse.y <= root.drifts.height) {
            root.drifts.digAt(mouse.x);
            return;
        }
        if (root.sceneInteraction && root.frost.visible)
            root.frost.clearBetween(mouse.x, mouse.y, mouse.x, mouse.y);
        else if (!root.sceneInteraction)
            mouse.accepted = false;
    }
    onPositionChanged: mouse => {
        if (root.sceneInteraction) {
            root.snow.pointerX = mouse.x;
            root.snow.pointerY = mouse.y;
        }
        if (pressed) {
            if (root.bankInteraction && root.drifts.visible && mouse.y >= root.drifts.bankTop && mouse.y <= root.drifts.height)
                root.drifts.digBetween(root.previousX, mouse.x);
            else if (root.sceneInteraction && root.frost.visible)
                root.frost.clearBetween(root.previousX, root.previousY, mouse.x, mouse.y);
            root.previousX = mouse.x;
            root.previousY = mouse.y;
        }
    }
}
