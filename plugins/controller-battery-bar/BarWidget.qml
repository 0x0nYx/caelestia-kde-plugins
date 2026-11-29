pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.components.controls
import qs.services
import "."

// Bar widget: a ring that empties as the controller battery drains, with the
// level inside. Clicking opens a popout with the details of every connected
// controller.
StyledRect {
    id: root

    property var bar: null
    property var popouts: null

    readonly property string widgetId: "controllerBatteryBar"

    readonly property bool horizontal: bar ? bar.isHorizontal !== false : true
    readonly property int thickness: bar ? bar.thickness : Tokens.sizes.bar.innerWidth
    // Matches the bar's other icons instead of filling the whole thickness,
    // which made the ring look oversized next to them.
    readonly property real ringSize: Math.max(16, Math.round(root.thickness * 0.55))
    readonly property real ringThickness: Math.max(1.5, root.ringSize / 11)

    readonly property var controllers: Devices.controllers
    readonly property real level: Devices.worstLevel
    readonly property color levelColour: Devices.levelColour(root.level, Devices.allPluggedIn)
    readonly property bool popoutOpen: popouts ? (popouts.currentName === root.widgetId && popouts.hasCurrent === true) : false

    // Eased copy of the level so the ring glides between readings.
    property real shownLevel: level

    function centerAlongBar(): real {
        const p = root.mapToItem(null, root.width / 2, root.height / 2);
        return root.horizontal ? p.x : p.y;
    }

    function setPopout(open: bool): void {
        if (!popouts)
            return;
        if (open)
            popouts.currentCenter = root.centerAlongBar();
        popouts.currentName = open ? root.widgetId : "";
        popouts.hasCurrent = open;
        // A panel the user opened is theirs to dismiss, so hovering the bar
        // must not close it.
        popouts.staysOpen = open;
    }

    // Without this the bar's hover routing closes the popout on the next
    // pointer move, because the panel has no owner it recognises.
    function handleHover(_pos, _isHorizontal, shellPopouts): void {
        const target = shellPopouts ?? root.popouts;
        if (!target || target.currentName !== root.widgetId || target.hasCurrent !== true)
            return;
        target.currentCenter = root.centerAlongBar();
    }

    // Controllers are off most of the time, so the widget only takes a slot
    // while one is actually connected.
    visible: root.controllers.length > 0
    // A hidden widget must ask for no room: the bar takes the loader's implicit
    // size, so keeping the ring size would leave an empty slot in the tray.
    implicitWidth: root.visible ? (root.horizontal ? (root.ringSize + Tokens.padding.small) : root.thickness) : 0
    implicitHeight: root.visible ? (root.horizontal ? root.thickness : (root.ringSize + Tokens.padding.small)) : 0
    radius: Tokens.rounding.full

    // The popout must not outlive the last controller: its widget is the anchor
    // and it has just collapsed to nothing.
    onVisibleChanged: {
        if (!root.visible && root.popoutOpen)
            root.setPopout(false);
    }

    Behavior on shownLevel {
        NumberAnimation {
            duration: 400
            easing.type: Easing.OutCubic
        }
    }

    StateLayer {
        color: root.levelColour

        onClicked: root.setPopout(!root.popoutOpen)
    }

    CircularProgress {
        anchors.centerIn: parent
        implicitSize: root.ringSize
        strokeWidth: Math.max(2, Math.round(root.ringThickness))
        padding: 0
        spacing: 0
        value: root.shownLevel
        fgColour: root.levelColour
        bgColour: Colours.palette.m3surfaceContainerHighest
    }

    StyledText {
        anchors.centerIn: parent
        width: root.ringSize - root.ringThickness - 2
        height: root.ringSize
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: Math.round(root.level * 100)
        color: root.levelColour
        font.pixelSize: Math.round(root.ringSize * 0.45)
        font.weight: Font.DemiBold
        fontSizeMode: Text.Fit
        minimumPixelSize: 6
    }
}
