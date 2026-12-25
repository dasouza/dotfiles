import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs

// Laptop battery: icon + percentage, hidden on machines without one. Hovering opens a panel:
// charge percentage and bar (with the charge limit marked), time left,
// power draw, health, and, where the firmware supports it, 80% / 100% buttons for the charge limit.
// (UPower's displayDevice combines all laptop batteries; mice and headsets are separate devices.)
BarItem {
    id: root

    readonly property var dev: UPower.displayDevice
    readonly property real pct: Math.round((dev?.percentage ?? 0) * 100)
    readonly property bool charging: dev?.state === UPowerDeviceState.Charging
                                     || dev?.state === UPowerDeviceState.PendingCharge
    readonly property bool full: dev?.state === UPowerDeviceState.FullyCharged
    // Plugged in but not charging because the charge limit was reached.
    readonly property bool held: !UPower.onBattery && !full && dev?.state !== UPowerDeviceState.Charging
                                 && limit > 0 && pct >= limit - 1
    readonly property color levelColor: charging && !held || full ? Theme.good
                                      : pct <= 15 ? Theme.urgent : pct <= 30 ? Theme.warning : Theme.accent

    // Charge limit (stop threshold) of BAT0; 0 when the battery has no threshold control.
    // 80% matches /etc/udev/rules.d/90-battery-charge-threshold.rules, which sets it again at boot.
    readonly property string sysfs: "/sys/class/power_supply/BAT0"
    property int limit: 0
    property bool limitFailed: false
    property real health: 0
    property int cycles: 0

    // sysfs sends no change events, so these are re-read each time the card opens.
    FileView {
        id: limitFile
        path: `${root.sysfs}/charge_control_end_threshold`
        onLoaded: root.limit = Number(text().trim()) || 0
        onLoadFailed: root.limit = 0
    }
    FileView {
        id: fullFile
        path: `${root.sysfs}/energy_full`
        onLoaded: root.updateHealth()
    }
    FileView {
        id: designFile
        path: `${root.sysfs}/energy_full_design`
        onLoaded: root.updateHealth()
    }
    FileView {
        id: cyclesFile
        path: `${root.sysfs}/cycle_count`
        onLoaded: root.cycles = Number(text().trim()) || 0
    }
    function updateHealth() {
        const design = Number(designFile.text().trim());
        health = design > 0 ? 100 * Number(fullFile.text().trim()) / design : 0;
    }
    function refresh() {
        for (const f of [limitFile, fullFile, designFile, cyclesFile])
            f.reload();
    }

    // The start threshold must stay below the stop one, so the order of the writes depends on
    // the direction. For 100% it goes to 99 so charging resumes at once instead of waiting
    // for the battery to drop below 75%.
    Process {
        id: setLimit
        property int target: 0
        command: ["sh", "-c", `b=${root.sysfs}
            if [ "$1" = 100 ]; then
                echo 100 | sudo -n tee $b/charge_control_end_threshold &&
                echo 99 | sudo -n tee $b/charge_control_start_threshold
            else
                echo 75 | sudo -n tee $b/charge_control_start_threshold &&
                echo 80 | sudo -n tee $b/charge_control_end_threshold
            fi >/dev/null`, "sh", String(target)]
        onExited: code => {
            root.limitFailed = code !== 0;
            limitFile.reload();
        }
    }

    function chargeTo(pct) {
        if (setLimit.running || pct === limit)
            return;
        setLimit.target = pct;
        setLimit.running = true;
    }

    function duration(seconds) {
        const h = Math.floor(seconds / 3600), m = Math.round(seconds % 3600 / 60);
        return h > 0 ? `${h} h ${m} min` : `${m} min`;
    }

    readonly property string statusText: full ? "Fully charged"
        : held ? `Held at ${limit}% by the charge limit`
        : charging ? "Charging"
        : UPower.onBattery ? "On battery" : "Plugged in"
    readonly property string timeText: charging && !held && dev?.timeToFull > 0 ? root.duration(dev.timeToFull)
        : UPower.onBattery && dev?.timeToEmpty > 0 ? root.duration(dev.timeToEmpty) : "—"
    readonly property string timeLabel: charging && !held ? "Until full" : "Time left"

    visible: dev?.isLaptopBattery ?? false
    // battery-10 … battery-90 are consecutive code points; battery (full) and battery-charging aren't
    glyph: charging ? 0xf0084 : pct >= 95 ? 0xf0079 : 0xf007a + Math.max(0, Math.floor(pct / 10) - 1)
    label: `${pct}%`
    color: charging || full ? Theme.good : pct <= 15 ? Theme.urgent : pct <= 30 ? Theme.warning : Theme.text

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
        onOpening: {
            root.limitFailed = false;
            root.refresh();
        }

        Item {
            implicitWidth: 400
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                PanelHeader {
                    glyph: root.charging && !root.held ? 0xf0084 : 0xf0079
                    badgeColor: Theme.sage
                    caption: "Battery"
                    title: root.statusText
                }

                HeroCard {
                    id: hero
                    // Amber is the card's own color here, so a normal level uses its text color.
                    readonly property color level: root.levelColor === Theme.accent ? Theme.heroText : root.levelColor

                    RowLayout {
                        Layout.fillWidth: true

                        CapsLabel {
                            Layout.fillWidth: true
                            text: "Charge"
                            color: Theme.heroTextDim
                        }
                        CapsLabel {
                            visible: root.limit > 0 && root.limit < 100
                            text: `Limit ${root.limit}%`
                            color: Theme.heroTextDim
                        }
                    }
                    BigText {
                        text: `${root.pct}%`
                        color: hero.level
                        font.pixelSize: 52
                    }

                    // The tick marks where charging stops when the limit is below 100%.
                    ThickSlider {
                        id: charge
                        Layout.fillWidth: true
                        enabled: false
                        value: root.pct / 100
                        fill: hero.level
                        trackColor: Qt.alpha(Theme.badgeInk, 0.45)

                        Rectangle {
                            visible: root.limit > 0 && root.limit < 100
                            x: charge.width * root.limit / 100 - width / 2
                            anchors.verticalCenter: parent.verticalCenter
                            width: 3
                            height: parent.height - 16
                            radius: 1.5
                            color: root.pct >= root.limit ? Theme.container : Theme.heroText
                        }

                        // Slow pulse while charging.
                        SequentialAnimation on opacity {
                            running: popup.open && root.charging && !root.held
                            loops: Animation.Infinite
                            onStopped: charge.opacity = 1
                            NumberAnimation { to: 0.6; duration: 900; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
                        }
                    }
                    CapsLabel {
                        visible: root.dev?.energyCapacity > 0
                        text: visible ? `${root.dev.energy.toFixed(1)} of ${root.dev.energyCapacity.toFixed(1)} Wh` : ""
                        color: Theme.heroTextDim
                        font.capitalization: Font.MixedCase
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    StatTile {
                        label: root.timeLabel
                        value: root.timeText
                    }
                    StatTile {
                        label: root.charging && !root.held ? "Charging" : "Draw"
                        value: Math.abs(root.dev?.changeRate ?? 0) > 0.05 ? `${Math.abs(root.dev.changeRate).toFixed(1)} W` : "—"
                    }
                    StatTile {
                        label: root.cycles > 0 ? `Health · ${root.cycles} cyc` : "Health"
                        value: root.health > 0 ? `${Math.min(100, root.health).toFixed(0)}%` : "—"
                    }
                }

                PanelCard {
                    visible: root.limit > 0

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            SansText {
                                Layout.fillWidth: true
                                text: "Charge limit"
                            }
                            SansText {
                                Layout.fillWidth: true
                                text: root.limitFailed ? "Couldn't change it (needs passwordless sudo)"
                                    : root.limit >= 100 ? "Back to 80% at reboot" : "Slows battery wear"
                                color: root.limitFailed ? Theme.urgent : Theme.textDim
                                font.pixelSize: 12
                                font.weight: Font.Normal
                            }
                        }
                        PillButton {
                            label: "80%"
                            active: root.limit === 80
                            fill: Theme.surfaceHigh
                            onClicked: root.chargeTo(80)
                        }
                        PillButton {
                            label: "100%"
                            active: root.limit === 100
                            fill: Theme.surfaceHigh
                            onClicked: root.chargeTo(100)
                        }
                    }
                }
            }
        }
    }
}
