import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs

// Clock; hovering it opens a panel with the time and a month calendar. Scroll or the arrows change
// month, clicking a day shows how far away it is, and clicking the month name jumps back to today.
// Week starts and names follow the system locale.
Text {
    id: root

    SystemClock {
        id: clock
        precision: popup.visible ? SystemClock.Seconds : SystemClock.Minutes
    }

    // Qt.formatDateTime always uses English names; the locale gives the system language's.
    text: Qt.locale().toString(clock.date, "ddd dd MMM  HH:mm")
    color: popup.open ? Theme.accent : Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.barFontSize

    HoverHandler {
        id: hover
    }
    BarPill {
        active: popup.open
    }

    property int month: 0
    property int year: 0
    property date selected: new Date()
    function showToday() {
        selected = clock.date;
        month = clock.date.getMonth();
        year = clock.date.getFullYear();
    }
    function shiftMonth(n) {
        const m = month + n;
        year += Math.floor(m / 12);
        month = ((m % 12) + 12) % 12;
    }

    function capitalized(s) {
        return s.charAt(0).toUpperCase() + s.slice(1);
    }
    // Days since 1970, ignoring the time and daylight saving changes.
    function dayNumber(date) {
        return Date.UTC(date.getFullYear(), date.getMonth(), date.getDate()) / 86400000;
    }
    function dayOfYear(date) {
        return dayNumber(date) - Date.UTC(date.getFullYear(), 0, 1) / 86400000 + 1;
    }
    // ISO 8601: a week belongs to the year its Thursday is in.
    function isoWeek(date) {
        const thursday = new Date(date.getFullYear(), date.getMonth(), date.getDate() + 4 - (date.getDay() || 7));
        return Math.ceil(dayOfYear(thursday) / 7);
    }
    function utcOffset(date) {
        const minutes = -date.getTimezoneOffset();
        const h = Math.floor(Math.abs(minutes) / 60), m = Math.abs(minutes) % 60;
        return `UTC${minutes < 0 ? "−" : "+"}${h}${m ? ":" + String(m).padStart(2, "0") : ""}`;
    }
    readonly property int daysAway: dayNumber(selected) - dayNumber(clock.date)

    HoverPopup {
        id: popup
        owner: root
        ownerHovered: hover.hovered
        edge: Edges.Right
        onOpening: root.showToday()

        Item {
            implicitWidth: 420
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 12

                PanelHeader {
                    glyph: 0xf0954
                    caption: "Date & time"
                    title: root.utcOffset(clock.date)

                    CapsLabel {
                        Layout.alignment: Qt.AlignTop
                        text: `Day ${root.dayOfYear(root.selected)}`
                    }
                }

                // Selected day.
                Headline {
                    lead: root.capitalized(Qt.locale().toString(root.selected, "dddd"))
                    value: String(root.selected.getDate())
                    note: root.daysAway === 0 ? "Today"
                        : root.daysAway === 1 ? "Tomorrow"
                        : root.daysAway === -1 ? "Yesterday"
                        : root.daysAway > 0 ? `In ${root.daysAway} days` : `${-root.daysAway} days ago`
                }

                HeroCard {
                    RowLayout {
                        Layout.fillWidth: true

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 0

                            CapsLabel {
                                text: "Local time"
                                color: Theme.heroTextDim
                            }
                            RowLayout {
                                spacing: 6

                                BigText {
                                    text: Qt.formatTime(clock.date, "HH:mm")
                                    color: Theme.heroText
                                    font.pixelSize: 52
                                    font.features: { "tnum": 1 }
                                }
                                BigText {
                                    Layout.alignment: Qt.AlignBottom
                                    Layout.bottomMargin: 9
                                    text: Qt.formatTime(clock.date, "ss")
                                    color: Theme.heroTextDim
                                    font.pixelSize: 20
                                    font.features: { "tnum": 1 }
                                }
                            }
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                        ColumnLayout {
                            spacing: 0

                            CapsLabel {
                                Layout.alignment: Qt.AlignRight
                                text: "Week"
                                color: Theme.heroTextDim
                            }
                            BigText {
                                Layout.alignment: Qt.AlignRight
                                text: root.isoWeek(root.selected)
                                color: Theme.heroText
                                font.pixelSize: 38
                            }
                        }
                    }
                }

                PanelCard {
                    WheelHandler {
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: event => root.shiftMonth(event.angleDelta.y > 0 ? -1 : 1)
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        SansText {
                            Layout.fillWidth: true
                            text: `${root.capitalized(grid.locale.standaloneMonthName(root.month, Locale.LongFormat))} ${root.year}`
                            font.pixelSize: 17
                            font.weight: Font.Bold
                            TapHandler { onTapped: root.showToday() }
                            HoverHandler { cursorShape: Qt.PointingHandCursor }
                        }
                        PillButton {
                            glyph: 0xf0141
                            fill: Theme.surfaceHigh
                            onClicked: root.shiftMonth(-1)
                        }
                        PillButton {
                            glyph: 0xf0142
                            fill: Theme.surfaceHigh
                            onClicked: root.shiftMonth(1)
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 6
                        rowSpacing: 4

                        Item { implicitWidth: 1 }

                        DayOfWeekRow {
                            locale: grid.locale
                            Layout.fillWidth: true
                            spacing: grid.spacing
                            delegate: CapsLabel {
                                required property string shortName
                                text: shortName.slice(0, 2)
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }

                        WeekNumberColumn {
                            month: root.month
                            year: root.year
                            locale: grid.locale
                            Layout.fillHeight: true
                            spacing: grid.spacing
                            delegate: CapsLabel {
                                required property int weekNumber
                                text: weekNumber
                                elide: Text.ElideNone
                                opacity: 0.6
                                horizontalAlignment: Text.AlignRight
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        MonthGrid {
                            id: grid
                            Layout.fillWidth: true
                            month: root.month
                            year: root.year
                            locale: Qt.locale()
                            spacing: 2

                            // The grid sizes the cells; the pill is centred in each.
                            delegate: Item {
                                id: cell
                                required property int day
                                required property int month
                                required property int year
                                required property bool today
                                readonly property bool selected: day === root.selected.getDate()
                                    && month === root.selected.getMonth() && year === root.selected.getFullYear()

                                implicitWidth: 46
                                implicitHeight: 36

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: Math.min(parent.width, 46)
                                    height: 32
                                    radius: 16
                                    color: cell.selected ? Theme.accent
                                         : cellHover.hovered ? Theme.surfaceHigh : "transparent"
                                }
                                SansText {
                                    anchors.centerIn: parent
                                    text: cell.day
                                    color: cell.selected ? Theme.accentText
                                         : cell.today ? Theme.accent : Theme.text
                                    opacity: cell.month === grid.month || cell.selected ? 1 : 0.35
                                    font.weight: cell.selected || cell.today ? Font.Bold : Font.Medium
                                }
                                HoverHandler {
                                    id: cellHover
                                    cursorShape: Qt.PointingHandCursor
                                }
                                TapHandler {
                                    onTapped: root.selected = new Date(cell.year, cell.month, cell.day)
                                }
                            }
                        }
                    }
                }

                CapsLabel {
                    Layout.fillWidth: true
                    text: "Scroll changes month · Click its name for today"
                    font.capitalization: Font.MixedCase
                }
            }
        }
    }
}
