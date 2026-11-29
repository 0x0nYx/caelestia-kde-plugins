import QtQuick
import Caelestia.Config
import qs.components
import qs.services
import "."

Item {
    id: root

    property var bar: null

    readonly property int thickness: bar ? bar.thickness : Tokens.sizes.bar.innerWidth
    // Game mode's green, darkened on a light bar so it stays legible.
    readonly property color onColour: Colours.light ? "#16a34a" : "#4ade80"

    // Game mode is off most of the time, so the widget asks for no slot while
    // it has nothing to show, on either bar orientation.
    visible: GameModeState.active
    implicitWidth: root.visible ? root.thickness : 0
    implicitHeight: root.visible ? root.thickness : 0

    MaterialIcon {
        anchors.centerIn: parent

        text: "gamepad"
        color: root.onColour
    }
}
