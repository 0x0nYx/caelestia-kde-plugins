import QtQuick
import Quickshell.Io

// Feral GameMode (`gamemoded`) only exposes its state over D-Bus, which
// Quickshell cannot read from QML, so poll its CLI instead. `gamemoded -s`
// prints "gamemode is active" or "gamemode is inactive" on stdout.
QtObject {
    id: root

    // Last status gamemoded reported. A query that fails or prints something
    // unexpected leaves it alone, so a daemon hiccup does not read as "game
    // mode stopped".
    property bool feralActive: false

    readonly property int pollInterval: 4000

    property Process status: Process {
        id: status

        command: ["gamemoded", "-s"]

        // Probe once; the timer only starts if the binary exists, so a system
        // without gamemoded does not spawn (and log) a failed process forever.
        running: true

        onStarted: poll.start()

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.includes("is active"))
                    root.feralActive = true;
                else if (text.includes("is inactive"))
                    root.feralActive = false;
            }
        }
    }

    property Timer poll: Timer {
        id: poll

        interval: root.pollInterval
        repeat: true

        onTriggered: if (!status.running)
            status.running = true;
    }
}
