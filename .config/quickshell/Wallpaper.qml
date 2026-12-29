import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.modules
import qs.services

// Wallpaper with a big clock on it, one per screen. A new wallpaper opens as a growing circle.
// It sits on the bottom layer, just above hyprpaper, which shows through if Quickshell isn't running.
Variants {
    model: Quickshell.screens

    PanelWindow {
        id: window
        required property var modelData
        screen: modelData

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {} // clicks pass through
        WlrLayershell.layer: WlrLayer.Bottom
        WlrLayershell.namespace: "wallpaper"

        readonly property string wanted: Wallpapers.url(Wallpapers.current)
        onWantedChanged: show(wanted)
        Component.onCompleted: show(wanted)

        // `base` is the old wallpaper, `next` the new one inside the circle. Once the circle covers
        // the screen, `base` takes over the new image and the circle goes away.
        property real reveal: 0
        function show(url) {
            if (url === "" || url === String(next.source) || (String(next.source) === "" && url === String(base.source)))
                return;
            if (String(base.source) === "") {
                base.source = url;
                return;
            }
            if (grow.running) {
                grow.stop();
                base.source = next.source;
            }
            reveal = 0;
            next.source = url;
            start();
        }
        function start() {
            if (next.status === Image.Ready && !grow.running && String(next.source) !== String(base.source))
                grow.start();
        }
        function settle() {
            if (base.status === Image.Ready && !grow.running && String(next.source) === String(base.source)) {
                reveal = 0;
                next.source = "";
            }
        }
        NumberAnimation {
            id: grow
            target: window
            property: "reveal"
            from: 0
            to: 1
            duration: 1100
            easing.type: Easing.InOutCubic
            onFinished: {
                base.source = next.source;
                window.settle();
            }
        }

        component Picture: Image {
            width: window.width
            height: window.height
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: window.modelData.width * window.modelData.devicePixelRatio
            sourceSize.height: window.modelData.height * window.modelData.devicePixelRatio
        }

        Picture {
            id: base
            onStatusChanged: window.settle()
        }
        ClippingRectangle {
            id: circle
            readonly property real size: window.reveal * Math.hypot(window.width, window.height)
            visible: window.reveal > 0
            x: (window.width - size) / 2
            y: (window.height - size) / 2
            width: size
            height: size
            radius: size / 2
            color: "transparent"

            Picture {
                id: next
                x: -circle.x
                y: -circle.y
                onStatusChanged: window.start()
            }
        }

        // Clock: hours over minutes, at the left so it stays off a centred subject.
        SystemClock {
            id: clock
            precision: SystemClock.Minutes
        }
        Column {
            anchors.left: parent.left
            anchors.leftMargin: parent.width * 0.05
            anchors.verticalCenter: parent.verticalCenter
            opacity: Theme.desktopOpacity
            visible: base.status === Image.Ready

            layer.enabled: true
            layer.effect: MultiEffect {
                autoPaddingEnabled: true
                shadowEnabled: true
                shadowColor: "#000000"
                shadowOpacity: 0.85
                shadowBlur: 1
            }

            component Digits: Text {
                font.family: Theme.sans
                font.pixelSize: Math.round(window.height * 0.2)
                font.weight: Font.Black
                font.features: { "tnum": 1 }
                lineHeight: 0.8
            }
            Digits {
                text: Qt.formatDateTime(clock.date, "HH")
                color: Theme.heroText
            }
            Digits {
                text: Qt.formatDateTime(clock.date, "mm")
                color: Theme.accent
            }
            Text {
                topPadding: 24
                leftPadding: 10
                text: Qt.locale().toString(clock.date, "dddd d 'de' MMMM")
                color: Theme.text
                font.family: Theme.sans
                font.pixelSize: Math.round(window.height * 0.022)
                font.weight: Font.DemiBold
            }

            // Only there when something needs attention
            Repeater {
                model: Alerts.items
                DesktopLine {
                    unit: window.height
                    required property string modelData
                    icon: String.fromCodePoint(0xf0026)
                    text: modelData
                    color: Theme.urgent
                }
            }
        }

        DesktopWeather {
            unit: window.height
            anchors.right: parent.right
            anchors.rightMargin: parent.width * 0.05
            anchors.verticalCenter: parent.verticalCenter
            opacity: Theme.desktopOpacity
            visible: base.status === Image.Ready && Weather.ready
        }
    }
}
