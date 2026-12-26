import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.modules

// One bar per screen.
Variants {
    model: Quickshell.screens

    PanelWindow {
        required property var modelData
        screen: modelData

        anchors {
            top: true
            left: true
            right: true
        }
        implicitHeight: Theme.barHeight
        color: Theme.background

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 16
            spacing: Theme.barSpacing

            Workspaces {}
            Performance {}
            Submap {}
            Item { Layout.fillWidth: true }
            Tray {}
            Volume {}
            NetStatus {}
            Warp {}
            Battery {}
            PowerMode {}
            Caffeine {}
            Bell {}
            Clock {}
        }

        // Centred independently of the side sections' widths.
        Rectangle {
            visible: media.visible
            anchors.centerIn: media
            width: media.width + 20
            height: 28
            radius: 14
            color: media.active ? Theme.surface : "transparent"
            Behavior on color { ColorAnimation { duration: 150 } }

            // Dimmer than the title, which sits on top of it.
            SpectrumBars {
                anchors.fill: parent
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                color: Theme.containerHigh
                opacity: 0.8
            }
        }
        Media {
            id: media
            anchors.centerIn: parent
        }
    }
}
