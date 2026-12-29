// This machine's own settings, from desktop.local.json (git-ignored, see the README). All optional.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var values: ({})

    FileView {
        path: Quickshell.shellPath("desktop.local.json")
        printErrors: false // fine if it doesn't exist
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.values = JSON.parse(text());
            } catch (e) {
                console.warn("desktop.local.json:", e);
            }
        }
    }
}
