pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import "."

// One device's icon: the glyph says what the device is and the painted part says
// how much battery is left. A half-drawn controller reads as half a battery at a
// glance, which a solid green/amber/red icon does not.
Item {
    id: root

    required property var device
    required property font glyphFont

    signal clicked

    readonly property real level: root.device ? Math.max(0, Math.min(1, root.device.percentage ?? 0)) : 0
    // A device on a cable is not "partly charged": the whole glyph is drawn.
    readonly property bool plugged: root.device ? Devices.pluggedInFor(root.device) : false
    // The glyph's ink does not reach the top and bottom of its box, so a literal
    // percentage would leave the lowest levels invisible. Mapping the level into
    // the part of the box the ink reaches keeps "a bit left" readable.
    readonly property real fill: root.plugged ? 1 : Math.min(1, 0.18 + 0.82 * root.level)
    readonly property color levelColour: Devices.levelColour(root.level, root.plugged)
    readonly property color emptyColour: Qt.alpha(Colours.palette.m3onSurface, 0.25)
    readonly property string glyph: Devices.iconFor(root.device)
    readonly property string description: root.device ? qsTr("%1 · %2%").arg(Devices.labelFor(root.device)).arg(Devices.percentFor(root.device)) : ""
    // The tooltip watches `hovered` on its target, so it has to exist and notify.
    readonly property bool hovered: layer.containsMouse

    implicitWidth: ink.implicitWidth
    implicitHeight: ink.implicitHeight
    // Explicit, not only implicit: the fill window clips against the item, and an
    // unsized item would leave the hover and the click almost nothing to land on.
    width: root.implicitWidth
    height: root.implicitHeight

    StateLayer {
        id: layer

        radius: Tokens.rounding.full
        color: Colours.palette.m3onSurface
        Accessible.role: Accessible.Button
        Accessible.name: root.description

        onClicked: root.clicked()
    }

    // The whole glyph in the empty colour, then the same glyph clipped to the
    // bottom part: the fill rises from the bottom like a battery gauge.
    MaterialIcon {
        id: ink

        anchors.centerIn: parent

        text: root.glyph
        color: root.emptyColour
        fontStyle: root.glyphFont
    }

    Item {
        id: fillWindow

        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height: parent.height * root.fill
        clip: true

        // Full size, pinned to the bottom: the window only cuts it, it never
        // shrinks it, so the visible part lines up with the glyph behind it.
        MaterialIcon {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter

            text: root.glyph
            color: root.levelColour
            fontStyle: root.glyphFont
        }
    }

    Loader {
        asynchronous: true
        // Kept alive for as long as it has something to say: the tooltip waits
        // for the pointer over its target, and one created on hover would restart
        // that wait on every move.
        active: root.description.length > 0
        z: 10000
        width: 0
        height: 0

        sourceComponent: Component {
            Tooltip {
                parent: root.Window.contentItem
                target: root
                text: root.description
            }
        }
    }
}
