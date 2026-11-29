pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services
import "."

Item {
    id: root

    property var bar: null
    property var screen
    property var popouts

    readonly property string widgetId: "wallpaperDepth"
    readonly property bool active: root.popouts ? (root.popouts.currentName === root.widgetId && root.popouts.hasCurrent === true) : false
    readonly property var kind: {
        if (DepthStore.setupState === "error")
            return {
                glyph: "error",
                color: Colours.palette.m3error
            };
        if (!DepthStore.ready)
            return {
                glyph: "layers_clear",
                color: Colours.palette.m3onSurfaceVariant
            };
        if (DepthStore.busy)
            return {
                glyph: "hourglass_top",
                color: Colours.palette.m3primary
            };
        return {
            glyph: "layers",
            color: DepthStore.maskPath !== "" ? Colours.palette.m3primary : Colours.palette.m3onSurface
        };
    }

    // The bar sizes its icons from its thickness and draws them at 1.2x the
    // resting icon size, so take the same slot and the same ratio instead of
    // guessing a pixel size. Thickness already carries the bar's scale.
    readonly property int thickness: root.bar ? root.bar.thickness : Tokens.sizes.bar.innerWidth
    readonly property real iconScale: 1.2 * root.thickness / Tokens.sizes.bar.innerWidth

    implicitWidth: root.thickness
    implicitHeight: root.thickness

    function centerAlongBar(): real {
        const p = root.mapToItem(null, root.width / 2, root.height / 2);
        return (Config.bar.position === "left" || Config.bar.position === "right") ? p.y : p.x;
    }

    function setOpen(open: bool): void {
        if (!root.popouts)
            return;
        if (open)
            root.popouts.currentCenter = root.centerAlongBar();
        root.popouts.currentName = open ? root.widgetId : "";
        root.popouts.hasCurrent = open;
    }

    function handleHover(_pos, _isHorizontal, shellPopouts): void {
        const target = shellPopouts ?? root.popouts;
        if (!target || target.currentName !== root.widgetId || target.hasCurrent !== true)
            return;
        target.currentCenter = root.centerAlongBar();
    }

    function isCursorScreen(): bool {
        const current = root.screen ?? (root.popouts ? root.popouts.screen : null);
        if (!current)
            return true;
        const name = Kwin.cursorOutputName();
        return !name || name === current.name;
    }

    Connections {
        function onPanelRequested(): void {
            if (root.isCursorScreen())
                root.setOpen(!root.active);
        }

        target: DepthStore
    }

    StateLayer {
        radius: Tokens.rounding.full
        color: Colours.palette.m3onSurface
        Accessible.role: Accessible.Button
        Accessible.name: qsTr("Wallpaper depth")

        onClicked: root.setOpen(!root.active)
    }

    MaterialIcon {
        anchors.centerIn: parent
        color: root.kind.color
        fontScale: root.iconScale
        text: root.kind.glyph
    }
}
