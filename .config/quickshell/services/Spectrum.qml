// Sound spectrum for the bar's visualizer, from cava. Only runs while Spotify plays (Media sets
// `playing`) and no fullscreen window covers the bar. Without cava installed nothing is drawn.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Singleton {
    id: root

    property bool playing: false
    readonly property bool running: cava.running
    property bool available: false // set once cava has sent something

    readonly property int count: 32 // same as `bars` in scripts/cava.conf
    readonly property var silence: Array(count).fill(0)
    property var levels: silence    // 0 to 1, bass in the middle

    Process {
        id: cava
        running: root.playing && !(ToplevelManager.activeToplevel?.fullscreen ?? false)
        command: ["cava", "-p", Quickshell.shellPath("scripts/cava.conf")]
        stdout: SplitParser {
            onRead: line => {
                const values = line.split(";", root.count).map(v => Number(v) / 100);
                if (values.length < root.count || values.some(isNaN))
                    return;
                root.available = true;
                root.levels = values;
            }
        }
        onRunningChanged: if (!running) root.levels = root.silence
    }
}
