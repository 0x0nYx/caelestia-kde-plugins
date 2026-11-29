import QtQuick
import Caelestia
import Caelestia.Config
import "."

// The plugin watches both game mode sources and announces the Feral one, which
// the shell knows nothing about. The visible part is the bar widget.
Item {
    id: root

    visible: false
    implicitWidth: 0
    implicitHeight: 0

    function announce(active: bool): void {
        if (active)
            Toaster.toast(qsTr("Game mode enabled"), qsTr("Started by gamemoded"), "gamepad");
        else
            Toaster.toast(qsTr("Game mode disabled"), qsTr("gamemoded is no longer active"), "gamepad");
    }

    Connections {
        target: detect

        function onFeralActiveChanged(): void {
            GameModeState.feral = detect.feralActive;

            // Caelestia's own toggle already has a toast, and game mode toasts
            // can be turned off in the shell settings: respect both.
            if (GameModeState.caelestia || !GlobalConfig.utilities.toasts.gameModeChanged)
                return;
            root.announce(detect.feralActive);
        }
    }

    GameModeDetect {
        id: detect
    }
}
