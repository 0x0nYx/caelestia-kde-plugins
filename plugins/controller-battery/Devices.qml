import QtQuick
import Quickshell.Services.UPower

// Peripheral detection for the desktop widget: which UPower devices count, what
// kind each one is, and what to call it. The approach follows the
// controller-battery-bar plugin: UPower's own device type is trusted first, and
// the sysfs path and model name cover the devices the kernel reports as
// "unknown" (most controllers and wireless headsets).
//
// A plain object rather than a singleton: the shell rebuilds the widget when a
// setting changes, and a fresh instance keeps nothing from the old one.
QtObject {
    id: root

    // Set by the widget: the custom artwork rules for controllers (see
    // DesktopWidget.qml). A rule match also makes a device a controller.
    property var iconRules: []

    // Order the kinds are drawn in, left to right. Controllers first: they are
    // what the widget is for.
    readonly property var kindOrder: ["controller", "headset", "mouse", "keyboard", "touchpad", "phone", "watch", "other"]

    // A laptop battery is the machine, not a peripheral, line power has no level
    // to show, and a device that reports no usable percentage has nothing to
    // draw.
    function isPeripheral(d: var): bool {
        if (!d || d.isLaptopBattery || !d.isPresent)
            return false;
        if (d.type === UPowerDeviceType.LinePower)
            return false;
        return typeof d.percentage === "number" && isFinite(d.percentage) && d.percentage >= 0;
    }

    function idFor(d: var): string {
        return (d?.nativePath ?? "") + " " + (d?.model ?? "");
    }

    function ruleFor(d: var): var {
        const id = root.idFor(d);
        return root.iconRules.find(r => r.match.test(id)) ?? null;
    }

    function kindFor(d: var): string {
        if (!d)
            return "other";
        if (d.type === UPowerDeviceType.GamingInput)
            return "controller";
        if (d.type === UPowerDeviceType.Mouse)
            return "mouse";
        if (d.type === UPowerDeviceType.Keyboard)
            return "keyboard";
        if (d.type === UPowerDeviceType.Headset)
            return "headset";
        if (d.type === UPowerDeviceType.Touchpad)
            return "touchpad";
        if (d.type === UPowerDeviceType.Phone)
            return "phone";
        if (d.type === UPowerDeviceType.Wearable)
            return "watch";

        if (root.ruleFor(d) !== null)
            return "controller";

        const id = root.idFor(d).toLowerCase();
        if (/controller|gamepad|joystick|dualsense|dualshock|xbox|steam/.test(id))
            return "controller";
        if (/headset|headphone|earbud|airpod|buds\b|arctis|hyperx|wh-1000|wh1000/.test(id))
            return "headset";
        if (/keyboard|keychron|nuphy/.test(id))
            return "keyboard";
        if (/mouse|mx master|mx anywhere|deathadder|basilisk|naga|g pro/.test(id))
            return "mouse";
        if (/touchpad|trackpad/.test(id))
            return "touchpad";
        if (/smartphone|phone|pixel|galaxy s/.test(id))
            return "phone";
        if (/watch|wearable|band/.test(id))
            return "watch";
        return "other";
    }

    // Material Symbols glyph for kinds without artwork of their own.
    function glyphFor(d: var): string {
        switch (root.kindFor(d)) {
        case "controller":
            return "sports_esports";
        case "headset":
            return "headset";
        case "keyboard":
            return "keyboard";
        case "mouse":
            return "mouse";
        case "touchpad":
            return "touch_app";
        case "phone":
            return "smartphone";
        case "watch":
            return "watch";
        default:
            return "devices_other";
        }
    }

    function kindLabel(d: var): string {
        switch (root.kindFor(d)) {
        case "controller":
            return qsTr("Controller");
        case "headset":
            return qsTr("Headset");
        case "keyboard":
            return qsTr("Keyboard");
        case "mouse":
            return qsTr("Mouse");
        case "touchpad":
            return qsTr("Touchpad");
        case "phone":
            return qsTr("Phone");
        case "watch":
            return qsTr("Watch");
        default:
            return qsTr("Device");
        }
    }

    // A rule's name wins (it is the nicer one for controllers), then the model
    // the device reports, then the kind.
    function labelFor(d: var): string {
        const rule = root.ruleFor(d);
        if (rule?.name)
            return rule.name;
        const model = (d?.model ?? "").trim();
        return model !== "" ? model : root.kindLabel(d);
    }

    // The devices to draw. Controllers are what the widget is for; the rest are
    // opt-in through the "Also list mice, keyboards and headsets" setting.
    function listed(devices: var, showAllPeripherals: bool): var {
        const picked = devices.filter(d => root.isPeripheral(d) && (showAllPeripherals || root.kindFor(d) === "controller"));
        // Stable sort by kind, so devices of one kind keep UPower's order.
        return picked.map((d, i) => ({ d, i, k: root.kindOrder.indexOf(root.kindFor(d)) }))
            .sort((a, b) => a.k - b.k || a.i - b.i)
            .map(e => e.d);
    }
}
