import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.UPower
import qs

// power-profiles-daemon profile. Hovering opens a panel to choose between the modes.
Text {
    id: root

    readonly property var modes: [
        { profile: PowerProfile.PowerSaver, name: "Power saver", note: "Less heat and noise, lower speed", glyph: 0xf06c, color: Theme.sage },
        { profile: PowerProfile.Balanced, name: "Balanced", note: "Speeds up when needed", glyph: 0xf0d98, color: Theme.accent },
        { profile: PowerProfile.Performance, name: "Performance", note: "Full speed, more heat and power", glyph: 0xf427, color: Theme.peach }
    ].filter(m => m.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)
    readonly property var current: modes.find(m => m.profile === PowerProfiles.profile) ?? modes[1]

    text: String.fromCodePoint(current.glyph)
    color: PowerProfiles.profile === PowerProfile.PowerSaver ? Theme.good
         : PowerProfiles.profile === PowerProfile.Performance ? Theme.urgent
         : popup.open ? Theme.accent : Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.barIconSize

    BarPill {
        active: popup.open
    }
    HoverHandler {
        id: hover
    }

    HoverPopup {
        id: popup
        owner: root
        ownerHovered: hover.hovered
        edge: Edges.Right

        Item {
            implicitWidth: 380
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                PanelHeader {
                    glyph: root.current.glyph
                    badgeColor: root.current.color
                    caption: "Energy"
                    title: "Power mode"
                }
                Headline {
                    lead: root.current.name
                    note: root.current.note
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: root.modes

                        ModeRow {
                            required property var modelData
                            glyph: modelData.glyph
                            name: modelData.name
                            badgeColor: modelData.color
                            selected: modelData.profile === PowerProfiles.profile
                            onClicked: PowerProfiles.profile = modelData.profile
                        }
                    }
                }
            }
        }
    }
}
