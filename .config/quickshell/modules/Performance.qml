import QtQuick
import QtQuick.Layouts
import Quickshell
import qs
import qs.services

// CPU, CPU temperature and RAM as small ring gauges (no numbers). Hovering opens the system panel:
// CPU load with its history, memory and GPU, disk, and the programs using the most memory.
Item {
    id: root

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    function levelColor(value, warning, critical, normal) {
        return value >= critical ? Theme.urgent : value >= warning ? Theme.warning : normal ?? Theme.accent;
    }
    function duration(seconds) {
        const d = Math.floor(seconds / 86400), h = Math.floor(seconds / 3600) % 24, m = Math.floor(seconds / 60) % 60;
        return d > 0 ? `${d} d ${h} h` : h > 0 ? `${h} h ${m} min` : `${m} min`;
    }
    function size(bytes) {
        return bytes >= 1073741824 ? `${Resources.gib(bytes)} GiB` : `${Math.round(bytes / 1048576)} MiB`;
    }
    readonly property real memPct: Resources.memTotal > 0 ? 100 * Resources.memUsed / Resources.memTotal : 0
    readonly property real diskPct: Resources.diskTotal > 0 ? 100 * Resources.diskUsed / Resources.diskTotal : 0

    HoverHandler {
        id: hover
    }
    BarPill {
        active: popup.open
    }

    RowLayout {
        id: row
        anchors.fill: parent
        spacing: 12

        MiniGauge {
            glyph: 0xf0ee0
            value: Resources.cpu / 100
            color: root.levelColor(Resources.cpu, 75, 90)
        }
        MiniGauge {
            glyph: 0xf2c9
            value: Resources.cpuTemp / 100
            color: root.levelColor(Resources.cpuTemp, 70, 80)
        }
        MiniGauge {
            glyph: 0xf035b
            value: root.memPct / 100
            color: root.levelColor(root.memPct, 75, 85)
        }
    }

    HoverPopup {
        id: popup
        owner: root
        ownerHovered: hover.hovered
        edge: Edges.Left
        onOpenChanged: Resources.detailed = open

        Item {
            implicitWidth: 440
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                PanelHeader {
                    glyph: 0xf0379
                    caption: "System"
                    title: `Up ${root.duration(Resources.uptime)}`
                }

                HeroCard {
                    waveStart: 0.74

                    RowLayout {
                        Layout.fillWidth: true

                        CapsLabel {
                            Layout.fillWidth: true
                            text: "CPU load"
                            color: Theme.heroTextDim
                        }
                        Chip {
                            label: `${Resources.cpuTemp}°C`
                            size: 13
                            fill: root.levelColor(Resources.cpuTemp, 70, 80, Theme.heroText)
                            ink: Theme.badgeInk
                        }
                    }
                    BigText {
                        text: `${Resources.cpu}%`
                        color: root.levelColor(Resources.cpu, 75, 90, Theme.heroText)
                        font.pixelSize: 52
                    }
                    SansText {
                        Layout.fillWidth: true
                        text: Resources.cpuName
                        color: Theme.heroText
                    }
                    CapsLabel {
                        text: `Load ${Resources.load}`
                        color: Theme.heroTextDim
                    }
                    Sparkline {
                        Layout.fillWidth: true
                        values: Resources.cpuHistory
                        color: Theme.heroText
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 12

                    LoadCard {
                        glyph: 0xf035b
                        badgeColor: Theme.sky
                        title: "Memory"
                        percent: root.memPct
                        percentColor: root.levelColor(root.memPct, 75, 85, Theme.text)
                        detail: `${Resources.gib(Resources.memUsed)} of ${Resources.gib(Resources.memTotal)} GiB`
                        history: Resources.memHistory
                        lineColor: Theme.sky
                    }
                    LoadCard {
                        visible: Resources.hasGpu
                        glyph: 0xf08ae
                        badgeColor: Theme.peach
                        title: Resources.gpuAsleep ? "GPU" : `GPU  ·  ${Resources.gpuTemp}°C`
                        percent: Resources.gpu
                        percentColor: root.levelColor(Math.max(Resources.gpu - 10, Resources.gpuTemp), 80, 90, Theme.text)
                        detail: Resources.gpuAsleep ? "Asleep to save power"
                              : Resources.vramTotal > 0 ? `VRAM ${Resources.gib(Resources.vramUsed)} of ${Resources.gib(Resources.vramTotal)} GiB`
                              : Resources.gpuName
                        history: Resources.gpuHistory
                        lineColor: Theme.peach
                    }
                }

                PanelCard {
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        SansText {
                            Layout.fillWidth: true
                            text: "Disk  /"
                        }
                        SansText {
                            text: `${Resources.gib(Resources.diskUsed)} of ${Resources.gib(Resources.diskTotal)} GiB`
                            color: Theme.textDim
                            font.weight: Font.Normal
                        }
                        SansText {
                            text: `${Math.round(root.diskPct)}%`
                            color: root.levelColor(root.diskPct, 80, 90, Theme.text)
                        }
                    }
                    WavyBar {
                        Layout.fillWidth: true
                        value: root.diskPct / 100
                        color: root.levelColor(root.diskPct, 80, 90)
                    }
                }

                CapsLabel {
                    text: "Most memory"
                }
                PanelCard {
                    Repeater {
                        model: Resources.topMemory

                        RowLayout {
                            id: app
                            required property var modelData
                            required property int index

                            Layout.fillWidth: true
                            spacing: 10

                            IconBadge {
                                size: 28
                                color: [Theme.accent, Theme.sage, Theme.sky, Theme.peach, Theme.rose][app.index % 5]

                                SansText {
                                    anchors.centerIn: parent
                                    text: app.modelData.name.charAt(0).toUpperCase()
                                    color: Theme.badgeInk
                                    font.weight: Font.Bold
                                }
                            }
                            SansText {
                                Layout.maximumWidth: 160
                                text: app.modelData.name
                            }
                            Chip {
                                visible: app.modelData.count > 1
                                label: `×${app.modelData.count}`
                                fill: Theme.surfaceHigh
                            }
                            Item {
                                Layout.fillWidth: true
                            }
                            WavyBar {
                                Layout.preferredWidth: 90
                                value: app.modelData.bytes / (Resources.topMemory[0]?.bytes || 1)
                            }
                            SansText {
                                Layout.preferredWidth: 72
                                horizontalAlignment: Text.AlignRight
                                text: root.size(app.modelData.bytes)
                            }
                        }
                    }
                }
            }
        }
    }

    // Bar item: ring with the icon inside; the numbers are in the panel.
    component MiniGauge: Gauge {
        id: mini
        property int glyph
        implicitWidth: 28
        implicitHeight: 28

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(mini.glyph)
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 14
        }
    }
}
