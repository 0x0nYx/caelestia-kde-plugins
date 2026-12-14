import QtQuick
import Quickshell.Services.UPower

// Peripheral detection for the desktop widget: which UPower devices count, what
// kind each one is, and what to call it. The approach follows the
// controller-battery-bar plugin: UPower's own device type is trusted first, and
// the sysfs path and model name cover the devices the kernel reports as
// "unknown" (most controllers and wireless headsets).
//
// A plain object rather than a singleton: the widget hands its artwork rules to
// this instance, and the shell rebuilds the widget when a setting changes.
//
// The detection here mirrors controller-battery-bar/Devices.qml; when changing
// the classifier or the name patterns, update both plugins.
QtObject {
    id: root

    // Set by the widget: the custom artwork rules for controllers (see
    // DesktopWidget.qml). A rule only gives a controller its artwork and nicer
    // name; it never changes how a device is classified.
    property var iconRules: []

    // Everything a kind needs, in drawing order. Controllers first: they are
    // what the widget is for.
    readonly property var kinds: ({
            controller: { glyph: "sports_esports", label: qsTr("Controller") },
            headset: { glyph: "headset", label: qsTr("Headset") },
            mouse: { glyph: "mouse", label: qsTr("Mouse") },
            keyboard: { glyph: "keyboard", label: qsTr("Keyboard") },
            touchpad: { glyph: "touch_app", label: qsTr("Touchpad") },
            phone: { glyph: "smartphone", label: qsTr("Phone") },
            watch: { glyph: "watch", label: qsTr("Watch") },
            other: { glyph: "devices_other", label: qsTr("Device") }
        })

    readonly property var kindOrder: Object.keys(root.kinds)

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
        const byName = root.kindByName(root.idFor(d).toLowerCase());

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

    function metaFor(d: var): var {
        return root.kinds[root.kindFor(d)] ?? root.kinds.other;
    }

    // Material Symbols glyph for kinds without artwork of their own.
    function glyphFor(d: var): string {
        return root.metaFor(d).glyph;
    }

    function kindLabel(d: var): string {
        return root.metaFor(d).label;
    }

    // A controller's rule name wins (it is the nicer one), then the model the
    // device reports, then the kind.
    function labelFor(d: var): string {
        const rule = root.kindFor(d) === "controller" ? root.ruleFor(d) : null;
        if (rule?.name)
            return rule.name;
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

    // The devices to draw. Controllers are what the widget is for; the rest are
    // opt-in through the "Also list mice, keyboards and headsets" setting.
    function listed(devices: var, showAllPeripherals: bool): var {
        const rank = d => root.kindOrder.indexOf(root.kindFor(d));
        // filter() returns a new array, so sorting does not touch UPower's list.
        // Sort is stable, so devices of one kind keep UPower's order.
        return devices.filter(d => root.isPeripheral(d) && (showAllPeripherals || root.kindFor(d) === "controller"))
            .sort((a, b) => rank(a) - rank(b));
    }
}
