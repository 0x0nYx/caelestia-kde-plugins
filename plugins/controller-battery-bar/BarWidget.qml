pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import QtCore
import QtQuick.Layouts
import Quickshell.Services.UPower
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import "."

// Bar widget: a device battery that is read at a glance. The glyph is the device
// (controller, headset, keyboard, mouse...) and it is painted only as far as the
// battery is full: a half-painted controller means half a battery, which colour alone
// cannot tell. Hovering shows the exact percentage, clicking opens the details.
//
// Two layouts, chosen in Proto.qml so both can be compared before picking one:
// 1 = one icon, the device closest to empty, with a popout listing all of them.
// 2 = one icon per device, each opening its own details.
StyledRect {
    id: root

    property var bar: null
    property var screen: null
    property var popouts: null

    readonly property Devices devices: Devices {}
    readonly property var peripherals: devices.peripherals
    readonly property var worst: devices.worst

    Settings {
        id: cfg

        category: "Plugin_controller-battery-bar"
    }

    property bool perDevice: String(cfg.value("show_all_devices", false)) === "true"

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            cfg.sync();
            root.perDevice = String(cfg.value("show_all_devices", false)) === "true";
        }
    }
    readonly property bool horizontal: bar ? bar.isHorizontal !== false : true
    readonly property int thickness: bar && (bar.thickness || bar.barThickness) ? Math.round(bar.thickness || bar.barThickness) : Tokens.sizes.bar.innerWidth
    // Same size as the bar's other icons, so the widget reads as part of the tray.
    readonly property int iconSize: Math.round(root.thickness * 0.44)

    readonly property bool popoutOpen: popouts ? (popouts.currentName === "controllerBatteryBar" && popouts.hasCurrent === true) : false

    function centerAlongBar(): real {
        const p = root.mapToItem(null, root.width / 2, root.height / 2);
        const vertical = Config.bar.position === "left" || Config.bar.position === "right";
        return vertical ? p.y : p.x;
    }

    function setPopout(open: bool): void {
        console.log("[pop] setPopout", open, root.popouts ? "ctx" : "noctx");
        if (!popouts)
            return;
        if (open)
            popouts.currentCenter = root.centerAlongBar();
        popouts.currentName = open ? "controllerBatteryBar" : "";
        popouts.hasCurrent = open;
        // Without this the popout closes as soon as it opens: the click's release on the
        // bar counts as clicking away.
        popouts.staysOpen = open;
        console.log("[pop] set", open, popouts.currentName, popouts.hasCurrent, popouts.staysOpen);
    }

    Component.onCompleted: console.log("[reg]", JSON.stringify(BarWidgetRegistry.widgets.map(w => ({ id: w.id, popout: w.popoutUrl || "" }))))

    function openFor(device: var): void {
        console.log("[click] openFor", device ? (device.nativePath ?? "") : "none", root.popouts ? "ctx" : "noctx");
        if (!device)
            return;
        const path = device.nativePath ?? "";
        if (root.popoutOpen && (!root.perDevice || Proto.selected === path)) {
            root.setPopout(false);
            return;
        }
        Proto.select(path);
        root.setPopout(true);
    }

    // Devices are off most of the time, so the widget only takes a slot while one is
    // actually connected. A hidden widget must ask for no room: the bar takes the
    // loader's implicit size, so keeping the icon size would leave an empty slot.
    visible: root.peripherals.length > 0
    implicitWidth: root.visible ? (root.horizontal ? icons.implicitWidth : root.thickness) : 0
    implicitHeight: root.visible ? (root.horizontal ? root.thickness : icons.implicitHeight) : 0
    radius: Tokens.rounding.full
    color: Qt.alpha(Colours.tPalette.m3surfaceContainer, 0)

    GridLayout {
        id: icons

        anchors.centerIn: parent
        columns: root.horizontal ? -1 : 1
        // Enough room to tell two icons apart without them reading as one blob.
        columnSpacing: Tokens.spacing.large
        rowSpacing: Tokens.spacing.large

        Repeater {
            model: root.perDevice ? root.peripherals : (root.worst ? [root.worst] : [])

            DeviceIcon {
                required property var modelData

                device: modelData
                size: root.iconSize
                // The icon is the whole widget in both modes: with one icon it opens the
                // list of devices, with one per device it opens that device. Leaving the
                // click to a layer behind would also swallow the hover highlight, since
                // the hover handler on the icon takes the pointer.
                onClicked: root.openFor(modelData)
            }
        }
    }
}
