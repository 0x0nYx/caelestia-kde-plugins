pragma ComponentBehavior: Bound

import QtQuick
import QtCore
import Quickshell
import Caelestia.Config
import qs.services
import "SnowWeather.js" as SnowWeather

Item {
    id: root

    property var screen: null
    property var background: null

    anchors.fill: parent

    Settings {
        id: cfg

        category: "Plugin_snowfall"

        property bool enabled: true
        property int intensity: 120
        property int speed: 4
        property int wind: 3
        property string tint: "White"
        property bool drifts: true
        property bool frost: true
        property bool lights: true
        property bool twinkleLights: true
        property bool weatherOnly: false
        property bool playMode: false
    }

    BankProgress {
        id: bankProgress
        screenName: root.screen && root.screen.name ? root.screen.name : ""
    }

    readonly property bool painting: root.visible && cfg.enabled && root.width > 0 && root.height > 0
    readonly property bool showSnow: !cfg.weatherOnly || SnowWeather.showSnow(true, Weather.hasWeather, Weather.cc ? Weather.cc.weatherCode : -1)
    readonly property var inputRegions: cfg.playMode && root.painting ? [playRegion] : []

    Region {
        id: playRegion
        item: playArea
    }

    visible: cfg.enabled


    readonly property string flakeHex: cfg.tint === "Icy blue" ? "#cde9ff" : cfg.tint === "Pale gold" ? "#ffe8b5" : root.lightTheme ? "#e9f2fc" : "#ffffff"
    readonly property string bankColour: root.lightTheme ? "#f7fbff" : root.flakeHex
    readonly property color frostColour: root.lightTheme ? Qt.rgba(0.78, 0.88, 1, 0.55) : Qt.rgba(0.86, 0.94, 1, 0.2)
    readonly property string cordColour: root.lightTheme ? "#5b6472" : "#dfe6f2"
    readonly property bool lightTheme: {
        const surface = Colours.palette.m3surfaceContainer;
        return 0.2126 * surface.r + 0.7152 * surface.g + 0.0722 * surface.b > 0.5;
    }


    readonly property real fallSpeed: 20 + cfg.speed * 26
    readonly property real windSpeed: Math.max(0, cfg.wind) * 9
    readonly property int flakeCount: Math.max(10, Math.min(400, Math.round(cfg.intensity)))


    readonly property var barWrapper: root.screen ? Visibilities.bars.get(root.screen.name) : null
    readonly property var barWindow: root.barWrapper ? root.barWrapper.Window.window : null
    readonly property real barSpace: {
        if (!root.barWrapper)
            return 0;
        const thickness = Number(root.barWrapper.visualThickness ?? 0);
        return isFinite(thickness) && thickness > 0 ? Math.round(thickness) : 0;
    }
    readonly property real topInset: Config.bar.position === "top" ? root.barSpace : 0
    readonly property real bottomInset: Config.bar.position === "bottom" ? root.barSpace : 0


    readonly property real edgeDepth: Math.max(24, Math.round(Math.min(root.width, root.height) * 0.075))
    readonly property real bankDepth: Math.max(18, Math.round(root.height * 0.07))

    Frost {
        id: frostLayer
        anchors.fill: parent
        visible: cfg.frost
        edgeDepth: root.edgeDepth
        tint: root.frostColour
    }

    Drifts {
        id: snowDrifts
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            bottom: parent.bottom
            bottomMargin: root.bottomInset
        }
        visible: cfg.drifts && root.showSnow
        active: cfg.drifts && root.showSnow && root.painting
        bottomDepth: root.bankDepth
        snowColour: root.bankColour
        onProgressChanged: if (bankProgress.screenName !== "" && bankProgress.progress !== progress) bankProgress.progress = progress
        Connections {
            target: bankProgress
            function onProgressChanged() {
                if (snowDrifts.progress !== bankProgress.progress)
                    snowDrifts.progress = bankProgress.progress;
            }
        }
    }

    Garland {
        id: garlandLights

        anchors {
            top: parent.top
            topMargin: root.topInset
            left: parent.left
            right: parent.right
        }
        height: garlandLights.implicitHeight
        visible: cfg.lights
        active: cfg.lights && root.painting
        animated: cfg.twinkleLights
        cordColour: root.cordColour
    }

    SnowParticles {
        id: snowParticles
        anchors.fill: parent
        count: root.flakeCount
        speed: root.fallSpeed
        wind: root.windSpeed
        tint: root.flakeHex
        visible: root.showSnow
        active: root.painting && root.showSnow
    }

    MouseArea {
        parent: root.barWrapper && root.barWrapper.parent ? root.barWrapper.parent : root
        x: 0
        y: snowDrifts.bankTop
        width: root.width
        height: snowDrifts.height - snowDrifts.bankTop
        z: 1
        enabled: !!root.barWindow && !!root.barWrapper.parent && !root.barWrapper.parent.capturesDismissClick
            && cfg.playMode && root.painting && snowDrifts.visible

        onPressed: mouse => snowDrifts.digAt(mouse.x)
        onPositionChanged: mouse => {
            if (pressed)
                snowDrifts.digAt(mouse.x);
        }
    }

    PlaySurface {
        id: playArea

        parent: root.background ? root.background.contentItem : root
        anchors.fill: parent
        z: 4095
        enabled: cfg.playMode && root.painting
        snow: snowParticles
        frost: frostLayer
        drifts: snowDrifts
        garland: garlandLights
        bankDepth: root.bankDepth
        desktop: root.screen && typeof DesktopLayout !== "undefined" ? DesktopLayout.controllerFor(root.screen.name) : null
    }
}
