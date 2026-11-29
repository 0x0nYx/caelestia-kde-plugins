pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import "."

// One device's icon: the glyph says what the device is and the colour says how much
// battery is left, but only the part that is left is painted. A half-full ring of colour
// reads as "half a battery" at a glance, which a solid icon (green/amber/red) does not:
// with a solid icon an almost empty device and a full one look the same size.
Item {
    id: root

    required property var device
    property int size: Tokens.font.icon.medium.pointSize
    property bool interactive: true

    signal clicked

    readonly property Devices devices: Devices {}

    readonly property real level: Math.max(0, Math.min(1, root.device ? (root.device.percentage ?? 0) : 0))
    // A charging device is not "partly charged": it is on the cable, so the whole
    // glyph is drawn in the charging colour.
    readonly property bool plugged: root.device ? devices.pluggedInFor(root.device) : false
    // The glyph does not fill its box: the ink starts above the bottom and ends below the
    // top, so a literal percentage leaves the lowest levels invisible. Mapping the level
    // into the part of the box the ink can reach keeps "a bit left" readable.
    readonly property real fill: root.plugged ? 1 : Math.min(1, 0.18 + 0.82 * root.level)
    readonly property color levelColour: root.plugged ? "#4ade80" : root.level > 0.3 ? "#4ade80" : root.level > 0.1 ? "#fbbf24" : "#ef4444"
    readonly property color emptyColour: Qt.alpha(Colours.palette.m3onSurface, 0.25)
    readonly property string glyph: devices.iconFor(root.device)
    readonly property string description: root.device ? (devices.labelFor(root.device) + " · " + devices.percentFor(root.device) + "%") : ""

    implicitWidth: root.size
    implicitHeight: root.size
    // Explicit size, not only implicit: the glyph overflows a zero-sized item, and then
    // hover and clicks only land on the small area the item really occupies.
    width: root.size
    height: root.size

    // Hover is drawn here, not by the bar's StateLayer: the hover handler below takes the
    // pointer, so a layer behind the icon would lose the highlight exactly where the
    // pointer sits.
    Rectangle {
        anchors.centerIn: parent
        width: Math.round(root.size * 1.4)
        height: width
        radius: width / 2
        color: Qt.alpha(Colours.palette.m3onSurface, hover.hovered ? 0.12 : 0)

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }
    }

    // The whole glyph in the empty colour, then the same glyph clipped to the bottom
    // part: the fill rises from the bottom like a battery gauge.
    MaterialIcon {
        anchors.fill: parent
        text: root.glyph
        color: root.emptyColour
        fontStyle: Tokens.font.icon.builders.medium.size(root.size).build()
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        id: fillWindow

        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        width: parent.width
        height: parent.height * root.fill
        clip: true

        // Full size, pinned to the bottom: the window only cuts it, it never shrinks it,
        // so the visible part lines up with the unfilled glyph behind it.
        MaterialIcon {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: root.size
            height: root.size
            text: root.glyph
            color: root.levelColour
            fontStyle: Tokens.font.icon.builders.medium.size(root.size).build()
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    TapHandler {
        enabled: root.interactive
        onTapped: root.clicked()
    }

    // The Tooltip watches `hovered` on its target and starts its own delay from there, so
    // the property has to exist and notify: without it the tooltip never gets a signal.
    readonly property bool hovered: hover.hovered

    HoverHandler {
        id: hover
    }

    Loader {
        asynchronous: true
        // Kept alive while it has something to say: the tooltip itself waits for the
        // pointer over its target, and living only while hovered restarts that wait on
        // every move, so it never shows.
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
