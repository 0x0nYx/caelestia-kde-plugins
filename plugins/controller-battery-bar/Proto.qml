pragma Singleton

import QtQuick

// Two layouts to pick from, so the same widget can be compared side by side:
// 1 = one icon for the device with the least battery, popout lists every device.
// 2 = one icon per device, each with its own popout.
// 3 = one icon for all devices, tooltip lists the levels.
QtObject {
    id: root

    property int mode: 2
    // Device picked with a click, by nativePath, so the popout knows which one to show.
    property string selected: ""
    // Bumped whenever `selected` changes: a plain string is not enough for the popout
    // to notice, and rewriting an object every click keeps the binding live.
    property int revision: 0

    function select(path: string): void {
        root.selected = path;
        root.revision++;
    }
}
