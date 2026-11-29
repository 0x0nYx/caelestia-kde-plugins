pragma Singleton

import QtQuick
import qs.services

// The one place that knows whether game mode is on, so the bar icon and the
// toast cannot disagree. Caelestia's own switch is read straight from the
// shell; a Feral GameMode session is polled in main.qml and written here.
QtObject {
    id: root

    readonly property bool caelestia: GameMode.enabled
    readonly property bool active: root.caelestia || root.feral

    // Written by the poller in main.qml. No timer lives here: a singleton
    // survives the plugin being disabled, and polling must stop with it.
    property bool feral: false
}
