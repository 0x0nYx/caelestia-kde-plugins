pragma ComponentBehavior: Bound

import QtCore
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services
import "."

// Popout with the details of the device that was clicked, or of every device when
// the bar is showing a single icon.
ColumnLayout {
    id: root

    // Cards need room for their longest detail row; the shell clamps the popout
    // to the screen.
    readonly property int minWidth: 340

    Settings {
        id: cfg

        category: "Plugin_controller-battery-bar"

        // The shell rebuilds the popout when a setting changes, so declaring the
        // value here reads it fresh.
        property bool showAllPeripherals: false
    }

    readonly property var listed: Devices.listed(cfg.showAllPeripherals)

    // A path left over from a device that has since gone away shows the empty
    // state rather than falling back to a different device.
    readonly property var shown: {
        if (Selection.selectedPath === "")
            return root.listed;
        const picked = Devices.byPath(root.listed, Selection.selectedPath);
        return picked ? [picked] : [];
    }

    width: Math.max(root.minWidth, cardLayout.implicitWidth)
    spacing: Tokens.spacing.medium

    // UPower reports 0 for values it cannot provide and a negative rate while
    // discharging, so "different from zero" is what tells a real reading apart.
    function has(d: var, key: string): bool {
        const v = d ? d[key] : undefined;
        return typeof v === "number" && isFinite(v) && v !== 0;
    }

    function watt(v: double): string {
        return qsTr("%1 W").arg(Math.round(v * 10) / 10);
    }

    function wattHour(v: double): string {
        return qsTr("%1 Wh").arg(Math.round(v * 10) / 10);
    }

    function duration(seconds: double): string {
        return Units.formatDurationShort(seconds, qsTr("Calculating..."));
    }

    // The kernel names the sysfs node after the device's MAC
    // (hid-aa:bb:cc:dd:ee:ff-battery), so it is the only place UPower gives it.
    function macFor(d: var): string {
        const m = String(d?.nativePath ?? "").match(/([0-9a-f]{2}:){5}[0-9a-f]{2}/i);
        return m ? m[0].toUpperCase() : "";
    }

    function stateFor(d: var): string {
        if (Devices.chargingFor(d))
            return qsTr("Charging");
        if (d.state === UPowerDeviceState.FullyCharged)
            return qsTr("Fully charged");
        if (d.state === UPowerDeviceState.Discharging)
            return qsTr("Discharging");
        return qsTr("Unknown");
    }

    component DetailRow: RowLayout {
        id: row

        required property string label
        required property string value

        Layout.fillWidth: true
        spacing: Tokens.spacing.small

        StyledText {
            text: row.label
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.small
        }

        StyledText {
            Layout.fillWidth: true
            text: row.value
            font: Tokens.font.body.small
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideMiddle
        }
    }

    StyledText {
        visible: root.shown.length === 0
        text: qsTr("No device with a battery connected")
        color: Colours.palette.m3onSurfaceVariant
        font: Tokens.font.body.medium
    }

    ColumnLayout {
        id: cardLayout

        Layout.fillWidth: true
        spacing: Tokens.spacing.medium

        Repeater {
            model: ScriptModel {
                values: root.shown
            }

            StyledRect {
                id: card

                required property var modelData

                readonly property real level: modelData.percentage ?? 0
                readonly property bool pluggedIn: Devices.pluggedInFor(card.modelData)
                readonly property color levelColour: Devices.levelColour(card.level, card.pluggedIn)
                readonly property string mac: root.macFor(card.modelData)

                Layout.fillWidth: true
                implicitWidth: details.implicitWidth + Tokens.padding.large * 2
                implicitHeight: details.implicitHeight + Tokens.padding.large * 2
                color: Colours.palette.m3surfaceContainerHigh
                radius: Tokens.rounding.large

                ColumnLayout {
                    id: details

                    anchors.fill: parent
                    anchors.margins: Tokens.padding.large
                    spacing: Tokens.spacing.small

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: Tokens.spacing.medium

                        CircularProgress {
                            Layout.preferredWidth: 44
                            Layout.preferredHeight: 44
                            implicitSize: 44
                            strokeWidth: 4
                            padding: 0
                            spacing: 0
                            value: card.level
                            fgColour: card.levelColour
                            bgColour: Colours.palette.m3surfaceContainerHighest

                            StyledText {
                                anchors.centerIn: parent
                                text: Math.round(card.level * 100)
                                color: card.levelColour
                                font: Tokens.font.label.medium
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            StyledText {
                                Layout.fillWidth: true
                                text: Devices.labelFor(card.modelData)
                                font: Tokens.font.title.small
                                elide: Text.ElideRight
                            }

                            StyledText {
                                Layout.fillWidth: true
                                text: Devices.kindLabel(card.modelData) + " · " + root.stateFor(card.modelData)
                                color: card.levelColour
                                font: Tokens.font.body.small
                                elide: Text.ElideRight
                            }
                        }

                        MaterialIcon {
                            text: card.pluggedIn ? "battery_charging_full" : Devices.iconFor(card.modelData)
                            color: card.levelColour
                            fontStyle: Tokens.font.icon.medium
                        }
                    }

                    DetailRow {
                        visible: root.has(card.modelData, "energyCapacity")
                        label: qsTr("Energy")
                        value: root.wattHour(card.modelData.energy ?? 0) + " / " + root.wattHour(card.modelData.energyCapacity ?? 0)
                    }

                    DetailRow {
                        visible: root.has(card.modelData, "changeRate")
                        label: qsTr("Power draw")
                        value: root.watt(Math.abs(card.modelData.changeRate ?? 0))
                    }

                    DetailRow {
                        visible: Devices.chargingFor(card.modelData) && root.has(card.modelData, "timeToFull")
                        label: qsTr("Until full")
                        value: root.duration(card.modelData.timeToFull ?? 0)
                    }

                    DetailRow {
                        visible: !card.pluggedIn && root.has(card.modelData, "timeToEmpty")
                        label: qsTr("Remaining")
                        value: root.duration(card.modelData.timeToEmpty ?? 0)
                    }

                    DetailRow {
                        visible: card.modelData.healthSupported === true && root.has(card.modelData, "healthPercentage")
                        label: qsTr("Health")
                        value: qsTr("%1%").arg(Math.round(card.modelData.healthPercentage ?? 0))
                    }

                    DetailRow {
                        visible: card.mac !== ""
                        label: qsTr("MAC address")
                        value: card.mac
                    }

                    DetailRow {
                        visible: (card.modelData.nativePath ?? "") !== ""
                        label: qsTr("Device")
                        value: String(card.modelData.nativePath ?? "").replace("/sys/class/power_supply/", "")
                    }
                }
            }
        }
    }
}
