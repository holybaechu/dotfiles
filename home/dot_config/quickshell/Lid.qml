pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// What closing the lid does. ~/.local/bin/lid-close reads the same file.
Singleton {
    readonly property bool suspends: file.text().trim() === "suspend"

    function toggle() {
        file.setText(suspends ? "screen-off\n" : "suspend\n");
    }

    FileView {
        id: file

        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/lid-close`
        blockLoading: true
        watchChanges: true
        // The file is missing until the first toggle.
        printErrors: false
        onFileChanged: reload()
    }
}
