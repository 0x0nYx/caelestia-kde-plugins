import QtQuick
import QtCore

Item {
    id: root

    property string screenName: ""
    property real progress: 0
    property url settingsLocation
    property string key: ""
    property bool loading: false

    Settings {
        id: saved
        category: "Plugin_snowfall_buildup"
        location: root.settingsLocation
    }

    onScreenNameChanged: {
        if (root.key !== "")
            saved.setValue(root.key, root.progress);
        root.key = root.screenName !== "" ? encodeURIComponent(root.screenName) : "";
        root.loading = true;
        if (root.key !== "") {
            const stored = Number(saved.value(root.key, 0));
            if (!isFinite(stored) || stored < 0 || stored > 1)
                console.warn("Snowfall: invalid saved buildup for", root.screenName, stored);
            root.progress = isFinite(stored) ? Math.max(0, Math.min(1, stored)) : 0;
        } else {
            root.progress = 0;
        }
        root.loading = false;
    }

    onProgressChanged: {
        if (!root.loading && root.key !== "")
            saved.setValue(root.key, root.progress);
    }

    Component.onDestruction: {
        if (root.key !== "") {
            saved.setValue(root.key, root.progress);
            saved.sync();
        }
    }
}
