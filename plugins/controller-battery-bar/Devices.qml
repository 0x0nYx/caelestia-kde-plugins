pragma Singleton

import QtQuick
import Quickshell.Services.UPower
import qs.services

// Peripheral detection and battery state shared by the bar widget, its icons and
// its popout, so all three agree on which devices exist and what a level looks
// like.
//
// This is a singleton, and QML singletons outlive the widget the shell rebuilds
// when a setting changes, so it holds no settings: the components read them and
// hand the value in.
//
// UPower only exposes a device while the kernel has a battery for it: a wireless
// Steam controller disappears from the list while the Steam client is running,
// because Steam takes the device over.
QtObject {
    id: root

    // Level thresholds, used by the icon and by the popout cards.
    readonly property real warnLevel: 0.3
    readonly property real lowLevel: 0.1

    // Battery levels read as a traffic light rather than as theme accents; the
    // critical band follows the theme so it stays legible on light and dark
    // surfaces alike.
    readonly property color okColour: "#22c55e"
    readonly property color warnColour: "#f59e0b"
    readonly property color lowColour: Colours.palette.m3error

    readonly property var all: UPower.devices.values.filter(d => root.isPeripheral(d))

    // The devices to draw. Controllers are what the plugin is for; the rest are
    // opt-in through the "Also list mice, keyboards and headsets" setting.
    function listed(showAllPeripherals: bool): var {
        return root.all.filter(d => showAllPeripherals || root.kindFor(d) === "controller");
    }

    // The device closest to running out, with the devices on a cable considered
    // last: one resting on its dock must not mask one that is about to die.
    function weakest(list: var): var {
        const sorted = list.slice().sort((a, b) => (a.percentage ?? 1) - (b.percentage ?? 1));
        const unplugged = sorted.filter(d => !root.pluggedInFor(d));
        if (unplugged.length > 0)
            return unplugged[0];
        return sorted.length > 0 ? sorted[0] : null;
    }

    function levelColour(level: real, pluggedIn: bool): color {
        if (pluggedIn)
            return root.okColour;
        return level > root.warnLevel ? root.okColour : level > root.lowLevel ? root.warnColour : root.lowColour;
    }

    function byPath(list: var, path: string): var {
        if (!path)
            return null;
        for (let i = 0; i < list.length; i++) {
            if ((list[i].nativePath ?? "") === path)
                return list[i];
        }
        return null;
    }

    // A laptop battery is the machine, not a peripheral, and line power has no
    // level to show.
    function isPeripheral(d: var): bool {
        if (!d || d.isLaptopBattery || !d.isPresent)
            return false;
        if (d.type === UPowerDeviceType.LinePower)
            return false;
        return typeof d.percentage === "number" && isFinite(d.percentage) && d.percentage >= 0;
    }

    // Name-only classification; also used to correct UPower's input-device guess.
    function kindByName(id: string): string {
        if (/controller|gamepad|joystick|dualsense|dualshock|xbox|steam/.test(id))
            return "controller";
        if (/headset|headphone|earbud|airpod|buds\b|arctis|hyperx|wh-1000|wh1000/.test(id))
            return "headset";
        if (/keyboard|keychron|nuphy|mx keys|\bk\d{3}\b/.test(id))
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

    function kindFor(d: var): string {
        if (!d)
            return "other";
        const byName = root.kindByName(((d.nativePath ?? "") + " " + (d.model ?? "")).toLowerCase());

        switch (d.type) {
        case UPowerDeviceType.GamingInput: return "controller";
        case UPowerDeviceType.Headset:     return "headset";
        case UPowerDeviceType.Phone:       return "phone";
        case UPowerDeviceType.Wearable:    return "watch";
        // UPower guesses these three from the sibling input nodes, and a device
        // with keys and a pointer has both flags. The model name wins if it says
        // which of the three it is.
        case UPowerDeviceType.Mouse:
        case UPowerDeviceType.Keyboard:
        case UPowerDeviceType.Touchpad:
            if (byName === "keyboard" || byName === "mouse" || byName === "touchpad")
                return byName;
            return d.type === UPowerDeviceType.Mouse ? "mouse"
                : d.type === UPowerDeviceType.Keyboard ? "keyboard" : "touchpad";
        }
        return byName;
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
        return Math.round((d?.percentage ?? 0) * 100);
    }

    function chargingFor(d: var): bool {
        return d.state === UPowerDeviceState.Charging || d.state === UPowerDeviceState.PendingCharge;
    }

    // "fully-charged" means "on its dock" only for devices that charge there. A
    // keyboard or mouse on disposable cells reports it while running on fresh
    // batteries.
    readonly property var dockingKinds: ["controller", "headset", "phone", "watch"]

    function pluggedInFor(d: var): bool {
        if (root.chargingFor(d))
            return true;
        return d.state === UPowerDeviceState.FullyCharged && root.dockingKinds.includes(root.kindFor(d));
    }
}
