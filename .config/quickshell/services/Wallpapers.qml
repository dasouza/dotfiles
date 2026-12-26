// The current wallpaper and the ones to choose from. ~/.config/hypr/wallpaper is a symlink to the
// current one, which hyprlock and hyprpaper read too.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string folder: `${Quickshell.env("HOME")}/Pictures/Wallpapers`
    readonly property string link: `${Quickshell.env("HOME")}/.config/hypr/wallpaper`

    property string current: "" // path
    property var images: []     // paths, sorted; read again each time the picker opens
    property bool pickerOpen: false
    onPickerOpenChanged: if (pickerOpen) list.running = true

    function url(path) {
        return path ? "file://" + path.split("/").map(encodeURIComponent).join("/") : "";
    }

    function set(path) {
        current = path;
        // A real image in the link's place is kept as wallpaper.bak.
        Quickshell.execDetached(["sh", "-c",
            '[ -L "$2" ] || [ ! -e "$2" ] || mv "$2" "$2.bak"; ln -sfn "$1" "$2"; hyprctl hyprpaper wallpaper ",$1,cover"',
            "sh", path, link]);
    }

    function random() {
        const others = images.filter(p => p !== current);
        if (others.length > 0)
            set(others[Math.floor(Math.random() * others.length)]);
    }

    Process {
        running: true
        command: ["readlink", "-f", root.link]
        stdout: StdioCollector {
            onStreamFinished: root.current = text.trim()
        }
    }
    Process {
        id: list
        running: true
        command: ["find", "-L", root.folder, "-type", "f", "-regextype", "posix-extended",
                  "-iregex", ".*\\.(jpe?g|png|webp)"]
        stdout: StdioCollector {
            onStreamFinished: {
                const found = text.trim().split("\n").filter(p => p).sort();
                if (found.join("\n") !== root.images.join("\n"))
                    root.images = found;
            }
        }
    }
}
