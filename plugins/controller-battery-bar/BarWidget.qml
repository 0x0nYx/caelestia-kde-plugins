pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services
import "."

// Bar widget: the batteries of the connected peripherals at a glance. The glyph
// is the device and only the charged part of it is painted, so a half-drawn
// controller reads as half a battery where a solid icon does not. Hovering says
// which device it is and how much is left; clicking opens its details.
//
// One icon (the device closest to running out) or one per device, chosen with
// the "One icon per device" setting.
StyledRect {
    id: root

    property var bar: null
    property var popouts: null

    readonly property string widgetId: "controllerBatteryBar"
    readonly property bool horizontal: root.bar ? root.bar.isHorizontal !== false : true
    readonly property int thickness: root.bar ? root.bar.thickness : Tokens.sizes.bar.innerWidth
    // The bar draws its icons at 1.2x the resting icon size, scaled with the bar,
    // so the device glyphs line up with the status icons beside them.
    readonly property font glyphFont: Tokens.font.icon.builders.small.size(Math.round(Tokens.font.icon.small.pointSize * 1.2 * root.thickness / Tokens.sizes.bar.innerWidth)).build()

    Settings {
        id: cfg

        category: "Plugin_controller-battery-bar"

        // The shell rebuilds the widget when a setting changes, so declaring the
        // values here reads them fresh. The singleton hands the result back.
        property bool showAllPeripherals: false
        property bool iconPerDevice: false
    }

    readonly property bool perDevice: cfg.iconPerDevice
    readonly property var listed: Devices.listed(cfg.showAllPeripherals)
    readonly property var worst: Devices.weakest(root.listed)
    readonly property bool popoutOpen: root.popouts ? (root.popouts.currentName === root.widgetId && root.popouts.hasCurrent === true) : false

    // Peripherals are off most of the time, so the widget asks for no slot while
    // none is connected, on either bar orientation.
    visible: root.listed.length > 0
    implicitWidth: root.visible ? (root.horizontal ? icons.implicitWidth : root.thickness) : 0
    implicitHeight: root.visible ? (root.horizontal ? root.thickness : icons.implicitHeight) : 0
    radius: Tokens.rounding.full

    function centerAlongBar(): real {
        const p = root.mapToItem(null, root.width / 2, root.height / 2);
        const vertical = Config.bar.position === "left" || Config.bar.position === "right";
        return vertical ? p.y : p.x;
    }

    function setPopout(open: bool): void {
        if (!root.popouts)
            return;
        if (open)
            root.popouts.currentCenter = root.centerAlongBar();
        root.popouts.currentName = open ? root.widgetId : "";
        root.popouts.hasCurrent = open;
        // A panel the user opened is theirs to dismiss, so hovering the bar must
        // not close it.
        root.popouts.staysOpen = open;
    }

    // Without this the bar's hover routing closes the popout on the next pointer
    // move, because the panel has no owner it recognises.
    function handleHover(_pos, _isHorizontal, shellPopouts): void {
        const target = shellPopouts ?? root.popouts;
        if (!target || target.currentName !== root.widgetId || target.hasCurrent !== true)
            return;
        target.currentCenter = root.centerAlongBar();
    }

    function openFor(device: var): void {
        if (!root.popouts || !device)
            return;
        // Clicking the open icon closes the panel; the single-icon layout always
        // opens the list of every device.
        const path = device.nativePath ?? "";
        if (root.popoutOpen && (!root.perDevice || Selection.selectedPath === path)) {
            root.setPopout(false);
            return;
        }
        Selection.selectedPath = root.perDevice ? path : "";
        root.setPopout(true);
    }

    GridLayout {
        id: icons

        anchors.centerIn: parent
        columns: root.horizontal ? -1 : 1
        columnSpacing: Tokens.spacing.medium
        rowSpacing: Tokens.spacing.medium

        Repeater {
            model: root.perDevice ? root.listed : (root.worst ? [root.worst] : [])

            DeviceIcon {
                required property var modelData

                device: modelData
                glyphFont: root.glyphFont
                onClicked: root.openFor(modelData)
            }
        }
    }
}
