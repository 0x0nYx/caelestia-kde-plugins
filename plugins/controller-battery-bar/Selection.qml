pragma Singleton

import QtQuick

// Which device the popout is showing. The bar widget sets it on click and the
// popout, which is a separate component tree, reads it; an empty path means the
// popout lists every device.
QtObject {
    property string selectedPath: ""
}
