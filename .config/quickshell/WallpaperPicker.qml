import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Hyprland
import Quickshell.Wayland
import Quickshell.Widgets
import qs.modules
import qs.services

// Wallpaper picker (Super+W): a strip of pictures that slides up from the bottom, the selected one
// opened wide. Left/Right, Tab or the wheel move, Enter or a click sets it, Escape closes.
PanelWindow {
    id: picker

    readonly property bool open: Wallpapers.pickerOpen
    readonly property int narrow: 110
    readonly property int wide: 440

    function close() {
        Wallpapers.pickerOpen = false;
    }
    function choose(index) {
        const path = Wallpapers.images[index];
        if (!path)
            return;
        list.currentIndex = index;
        Wallpapers.set(path);
        close();
    }
    function move(step) {
        list.currentIndex = Math.max(0, Math.min(list.count - 1, list.currentIndex + step));
    }
    function selectCurrent() {
        list.currentIndex = Math.max(0, Wallpapers.images.indexOf(Wallpapers.current));
    }
    onOpenChanged: {
        if (open) {
            selectCurrent();
            Qt.callLater(() => card.forceActiveFocus()); // once the window is mapped
        }
    }

    IpcHandler {
        target: "wallpaper"
        function toggle(): void {
            Wallpapers.pickerOpen = !Wallpapers.pickerOpen;
        }
        function random(): void {
            Wallpapers.random();
        }
    }

    // Kept mapped while the card slides out.
    visible: open || slide.running
    anchors.bottom: true
    margins.bottom: 12
    exclusiveZone: 0
    implicitWidth: Math.min(1700, (screen?.width ?? 1700) - 40)
    implicitHeight: card.implicitHeight
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-wallpapers"
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    HyprlandFocusGrab {
        active: picker.open
        windows: [picker]
        onCleared: picker.close()
    }

    Rectangle {
        id: card
        width: parent.width
        implicitHeight: content.implicitHeight + 32
        radius: 24
        color: Theme.background
        border.color: Theme.accent
        border.width: 2

        y: picker.open ? 0 : height
        opacity: picker.open ? 1 : 0
        Behavior on y {
            NumberAnimation { id: slide; duration: 250; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Keys.onPressed: event => {
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
                picker.move(-1);
            else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                picker.move(1);
            else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter)
                picker.choose(list.currentIndex);
            else if (event.key === Qt.Key_Escape)
                picker.close();
            else
                return;
            event.accepted = true;
        }

        // One picture per wheel notch (touchpad deltas add up to a notch first).
        property real scrolled: 0
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: event => {
                card.scrolled += event.angleDelta.y;
                if (Math.abs(card.scrolled) < 120)
                    return;
                picker.move(card.scrolled > 0 ? -1 : 1);
                card.scrolled = 0;
            }
        }

        ColumnLayout {
            id: content
            anchors.fill: parent
            anchors.margins: 16
            spacing: 12

            ListView {
                id: list
                Layout.fillWidth: true
                implicitHeight: 250
                orientation: ListView.Horizontal
                spacing: 10
                clip: true
                interactive: false // the wheel and keys move it
                cacheBuffer: 600
                model: Wallpapers.images
                onCountChanged: if (picker.open) picker.selectCurrent()

                // Keeps the selected picture in the middle.
                highlightRangeMode: ListView.StrictlyEnforceRange
                preferredHighlightBegin: (width - picker.wide) / 2
                preferredHighlightEnd: (width + picker.wide) / 2
                highlightMoveDuration: 280

                delegate: ClippingRectangle {
                    id: thumb
                    required property string modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem

                    width: selected ? picker.wide : picker.narrow
                    height: list.height
                    radius: 18
                    color: Theme.surface
                    border.color: selected ? Theme.accent : "transparent"
                    border.width: 3
                    opacity: selected || hover.hovered ? 1 : 0.6
                    Behavior on width { NumberAnimation { duration: 280; easing.type: Easing.OutCubic } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }

                    // Always as wide as the open card, so it doesn't rescale while the card opens.
                    Image {
                        anchors.centerIn: parent
                        width: picker.wide
                        height: list.height
                        source: Wallpapers.url(thumb.modelData)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: picker.wide
                        sourceSize.height: 250
                        opacity: status === Image.Ready ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }
                    HoverHandler {
                        id: hover
                        cursorShape: Qt.PointingHandCursor
                    }
                    TapHandler {
                        onTapped: picker.choose(thumb.index)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 4
                Layout.rightMargin: 4

                SansText {
                    Layout.fillWidth: true
                    text: list.count === 0 ? `No pictures in ${Wallpapers.folder}`
                        : (Wallpapers.images[list.currentIndex] ?? "").slice(Wallpapers.folder.length + 1)
                }
                CapsLabel {
                    visible: list.count > 0
                    text: `${list.currentIndex + 1} / ${list.count}  ·  Enter sets it`
                }
            }
        }
    }
}
