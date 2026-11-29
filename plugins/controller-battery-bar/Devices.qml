pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.UPower

// Peripheral detection for the bar widget.
//
// Everything UPower reports with a battery shows up here: controllers, headsets,
// keyboards, mice. The kind only decides the icon and the label, because the
// point of the widget is telling a controller from a headset at a glance instead
// of showing a second generic battery.
//
// UPower only exposes a device while the kernel has a battery for it: a wireless
// Steam controller disappears from the list while the Steam client is running,
// because Steam takes the device over.
QtObject {
    id: root

    // Paints a fixed set of devices instead of the real ones, so every kind,
    // colour and layout can be checked without the hardware at hand.
    property bool demoMode: false

    readonly property var peripherals: root.demoMode ? root.demoDevices : UPower.devices.values.filter(d => root.isPeripheral(d))

    // Lowest first: the bar shows the device that is closest to running out.
    readonly property var sorted: root.peripherals.slice().sort((a, b) => (a.percentage ?? 1) - (b.percentage ?? 1))
    readonly property var worst: root.sorted.length > 0 ? root.sorted[0] : null

    readonly property var demoDevices: [
        {
            "model": "Xbox Wireless Controller",
            "percentage": 0.82,
            "state": UPowerDeviceState.Discharging,
            "nativePath": "/org/freedesktop/UPower/devices/gaming_input_dev_demo_controller",
            "isPresent": true
        },
        {
            "model": "WH-1000XM4",
            "percentage": 0.45,
            "state": UPowerDeviceState.Discharging,
            "nativePath": "/org/freedesktop/UPower/devices/headset_dev_demo_headset",
            "isPresent": true
        },
        {
            "model": "Keychron K3",
            "percentage": 0.12,
            "state": UPowerDeviceState.Discharging,
            "nativePath": "/org/freedesktop/UPower/devices/keyboard_dev_demo_keyboard",
            "isPresent": true
        },
        {
            "model": "MX Master 3S",
            "percentage": 0.66,
            "state": UPowerDeviceState.Discharging,
            "nativePath": "/org/freedesktop/UPower/devices/mouse_dev_demo_mouse",
            "isPresent": true
        }
    ]

    // A laptop battery is the machine, not a peripheral, and line power has no
    // level to show.
    function byPath(path: string): var {
        if (!path)
            return null;
        const list = root.peripherals;
        for (let i = 0; i < list.length; i++) {
            if ((list[i].nativePath ?? "") === path)
                return list[i];
        }
        return null;
    }

    function isPeripheral(d: var): bool {
        if (!d || d.isLaptopBattery || !d.isPresent)
            return false;
        if (d.type === UPowerDeviceType.LinePower)
            return false;
        return typeof d.percentage === "number" && isFinite(d.percentage) && d.percentage >= 0;
    }

    // UPower's own type is the reliable one; the names cover the devices the
    // kernel reports as unknown (wireless headsets and most controllers).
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

        const id = ((d.nativePath ?? "") + " " + (d.model ?? "")).toLowerCase();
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

    function iconFor(d: var): string {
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

    function labelFor(d: var): string {
        const model = (d?.model ?? "").trim();
        return model !== "" ? model : root.kindLabel(d);
    }

    function percentFor(d: var): int {
        return Math.round((d.percentage ?? 0) * 100);
    }

    function chargingFor(d: var): bool {
        return d.state === UPowerDeviceState.Charging || d.state === UPowerDeviceState.PendingCharge;
    }

    // A docked device is not charging but is still plugged in.
    function pluggedInFor(d: var): bool {
        return root.chargingFor(d) || d.state === UPowerDeviceState.FullyCharged;
    }
}
