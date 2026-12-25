import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs
import qs.services

// Panel for the volume and mic icons: output level with a live meter, the devices to choose from,
// the mic and who is using it, and a slider per app that is playing.
HoverPopup {
    id: popup

    edge: Edges.Right
    onOpenChanged: Audio.cardOpen = open

    readonly property var players: [...new Set(Audio.playing.map(n => Audio.appName(n)))]
    readonly property string recorders: [...new Set(Audio.recording.map(n => Audio.appName(n)))].join(", ")
    readonly property bool sinkMuted: Audio.sink?.audio?.muted ?? false
    readonly property bool sourceMuted: Audio.source?.audio?.muted ?? false

    // Recent output peaks for the meter, newest last.
    readonly property int meterBars: 36
    property var levels: Array(meterBars).fill(0)

    PwNodePeakMonitor {
        id: sinkPeak
        node: Audio.sink
        enabled: popup.open && Audio.sink !== null
    }
    Timer {
        interval: 80
        repeat: true
        running: sinkPeak.enabled
        onTriggered: popup.levels = [...popup.levels.slice(1), popup.sinkMuted ? 0 : Math.min(1, sinkPeak.peak)]
        onRunningChanged: if (!running) popup.levels = Array(popup.meterBars).fill(0)
    }

    // Reading a Bluetooth mic can drop the headset into its low quality call mode, so those get no meter.
    PwNodePeakMonitor {
        id: micPeak
        node: Audio.source
        enabled: popup.open && Audio.source !== null && !Audio.source.name.startsWith("bluez")
                 && !popup.sourceMuted
    }

    Item {
        implicitWidth: 420
        implicitHeight: body.implicitHeight

        ColumnLayout {
            id: body
            width: parent.width
            spacing: 12

            PanelHeader {
                glyph: 0xf057e
                caption: "Sound"
                title: popup.players.length === 0 ? "Nothing is playing"
                     : popup.players.length === 1 ? `${popup.players[0]} is playing`
                     : `${popup.players.length} apps are playing`

                PillButton {
                    glyph: 0xf0493
                    label: "Mixer"
                    onClicked: Quickshell.execDetached(["pavucontrol"])
                }
            }

            HeroCard {
                RowLayout {
                    Layout.fillWidth: true

                    CapsLabel {
                        Layout.fillWidth: true
                        text: "Output"
                        color: Theme.heroTextDim
                    }
                    PillButton {
                        glyph: popup.sinkMuted ? 0xf075f : 0xf057e
                        label: popup.sinkMuted ? "Unmute" : "Mute"
                        active: popup.sinkMuted
                        fill: Theme.container
                        ink: Theme.heroText
                        onClicked: Audio.toggleMute(Audio.sink)
                    }
                }
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    SansText {
                        Layout.fillWidth: true
                        text: Audio.deviceName(Audio.sink)
                        color: Theme.heroText
                        font.pixelSize: 17
                        font.weight: Font.Bold
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                    }
                    BigText {
                        text: popup.sinkMuted ? "Muted" : `${Math.round((Audio.sink?.audio?.volume ?? 0) * 100)}%`
                        color: Theme.heroText
                        font.pixelSize: 46
                    }
                }

                // Live meter.
                Row {
                    id: meter
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    spacing: 4

                    Repeater {
                        model: popup.meterBars

                        Rectangle {
                            required property int index
                            width: (meter.width - (popup.meterBars - 1) * meter.spacing) / popup.meterBars
                            height: Math.max(width, meter.height * (popup.levels[index] ?? 0))
                            y: meter.height - height
                            radius: width / 2
                            color: Theme.heroText
                            opacity: 0.45 + 0.55 * index / popup.meterBars
                        }
                    }
                }

                VolumeSlider {
                    Layout.fillWidth: true
                    node: Audio.sink
                    fill: Theme.heroText
                    ink: Theme.container
                    trackColor: Qt.alpha(Theme.badgeInk, 0.45)
                }
            }

            PanelCard {
                visible: Audio.sinks.length > 1
                spacing: 6

                CapsLabel {
                    text: "Play through"
                }
                AudioDeviceList {
                    Layout.fillWidth: true
                    devices: Audio.sinks
                    current: Audio.sink
                }
            }

            PanelCard {
                visible: Audio.source !== null

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    IconBadge {
                        glyph: popup.sourceMuted ? 0xf036d : 0xf036c
                        color: Theme.sky
                        lobes: 8
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 1

                        SansText {
                            Layout.fillWidth: true
                            text: Audio.deviceName(Audio.source)
                        }
                        CapsLabel {
                            Layout.fillWidth: true
                            text: popup.recorders ? `In use by ${popup.recorders}` : "Not in use"
                            color: popup.recorders ? Theme.warning : Theme.textDim
                        }
                    }
                    PillButton {
                        label: popup.sourceMuted ? "Unmute" : "Mute"
                        active: popup.sourceMuted
                        fill: Theme.surfaceHigh
                        onClicked: Audio.toggleMute(Audio.source)
                    }
                }
                VolumeSlider {
                    Layout.fillWidth: true
                    node: Audio.source
                    peak: micPeak.enabled ? micPeak.peak : -1
                }
                AudioDeviceList {
                    visible: Audio.sources.length > 1
                    Layout.fillWidth: true
                    devices: Audio.sources
                    current: Audio.source
                }
            }

            CapsLabel {
                visible: Audio.playing.length > 0
                text: "Apps"
            }
            Repeater {
                model: ScriptModel {
                    values: Audio.playing
                }

                PanelCard {
                    id: app
                    required property var modelData
                    readonly property string media: modelData.properties["media.name"] ?? ""
                    readonly property bool muted: modelData.audio?.muted ?? false

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        IconBadge {
                            glyph: 0xf075a
                            color: Theme.sage
                            size: 36
                        }
                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            SansText {
                                Layout.fillWidth: true
                                text: Audio.appName(app.modelData)
                            }
                            SansText {
                                visible: text !== ""
                                Layout.fillWidth: true
                                text: app.media
                                color: Theme.textDim
                                font.pixelSize: 12
                                font.weight: Font.Normal
                            }
                        }
                        SansText {
                            text: `${Math.round((app.modelData.audio?.volume ?? 0) * 100)}%`
                        }
                        PillButton {
                            label: app.muted ? "Unmute" : "Mute"
                            active: app.muted
                            fill: Theme.surfaceHigh
                            onClicked: Audio.toggleMute(app.modelData)
                        }
                    }
                    VolumeSlider {
                        Layout.fillWidth: true
                        node: app.modelData
                    }
                }
            }

            CapsLabel {
                Layout.fillWidth: true
                text: "Scroll the bar icon for volume · Click mutes"
                font.capitalization: Font.MixedCase
            }
        }
    }
}
