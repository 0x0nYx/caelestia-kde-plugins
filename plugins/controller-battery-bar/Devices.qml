pragma Singleton

import QtQuick
import QtCore
import Quickshell.Services.UPower
import qs.services

// Controller detection and battery state shared by the bar widget and its
// popout.
//
// UPower only exposes a controller while the kernel has a battery for it: a
// wireless Steam controller disappears from the list while the Steam client is
// running, because Steam takes the device over.
QtObject {
    id: root

    // Level thresholds, used by the ring and by the popout cards.
    readonly property real warnLevel: 0.3
    readonly property real lowLevel: 0.1

    // Battery levels read as a traffic light rather than as theme accents; the
    // critical band follows the theme so it stays legible on light and dark
    // surfaces alike.
    readonly property color okColour: "#22c55e"
    readonly property color warnColour: "#f59e0b"
    readonly property color lowColour: Colours.palette.m3error

    // Backed by the "Also list mice, keyboards and headsets" toggle in the manifest.
    readonly property bool showAllPeripherals: settings.showAllPeripherals

    // First matching rule wins. "match" is tested against the device's sysfs
    // path and model. These rules also decide what counts as a controller, so a
    // device matching none of them is ignored unless showAllPeripherals is on.
    property var nameRules: [
        { match: /steam/i, name: "Steam Controller" },
        { match: /ps-controller|dualsense|dualshock/i, name: "PlayStation Controller" },
        { match: /controller|gamepad|joystick/i, name: "Controller" }
    ]

    readonly property var controllers: UPower.devices.values.filter(d => root.isController(d))

    // The controller the ring reports on: the weakest one that is not plugged
    // in, so a controller resting on its dock cannot mask one that is about to
    // die. When every controller is plugged in, the weakest of those is shown.
    readonly property var worst: {
        const unplugged = root.controllers.filter(d => !root.pluggedInFor(d));
        const pool = unplugged.length > 0 ? unplugged : root.controllers;
        return pool.length > 0 ? pool.reduce((a, b) => (b.percentage ?? 0) < (a.percentage ?? 0) ? b : a) : null;
    }

    readonly property real worstLevel: root.worst ? (root.worst.percentage ?? 0) : 1
    readonly property bool allPluggedIn: root.controllers.length > 0 && root.controllers.every(d => root.pluggedInFor(d))

    function levelColour(level: real, pluggedIn: bool): color {
        if (pluggedIn)
            return root.okColour;
        return level > root.warnLevel ? root.okColour : level > root.lowLevel ? root.warnColour : root.lowColour;
    }

    function isController(d: var): bool {
        if (d.isLaptopBattery || d.type === UPowerDeviceType.LinePower || !d.isPresent)
            return false;
        return root.showAllPeripherals || d.type === UPowerDeviceType.GamingInput || root.ruleFor(d) !== null;
    }

    function ruleFor(d: var): var {
        const id = (d.nativePath ?? "") + " " + (d.model ?? "");
        return root.nameRules.find(r => r.match.test(id)) ?? null;
    }

    function labelFor(d: var): string {
        return root.ruleFor(d)?.name ?? (d.model || qsTr("Controller"));
    }

    function chargingFor(d: var): bool {
        return d.state === UPowerDeviceState.Charging || d.state === UPowerDeviceState.PendingCharge;
    }

    // A docked controller is not charging but is still plugged in.
    function pluggedInFor(d: var): bool {
        return root.chargingFor(d) || d.state === UPowerDeviceState.FullyCharged;
    }

    Settings {
        id: settings

        category: "Plugin_controller-battery-bar"

        property bool showAllPeripherals: false
    }
}
