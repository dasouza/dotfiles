import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Mpris
import qs
import qs.services

// Now playing. Spotify only (browser tabs also register as players).
// Bar: cover + artist — title, click to play/pause. Hovering opens a panel with a bigger cover,
// the sound spectrum, a clickable seek bar and shuffle / previous / play / next / repeat.
RowLayout {
    id: root

    readonly property var player: Mpris.players.values.find(p => p.dbusName.includes("spotify")) ?? null

    // For the highlight Bar.qml draws behind it.
    readonly property bool active: hover.hovered || popup.open

    visible: player !== null
    spacing: 8

    Binding {
        target: Spectrum
        property: "playing"
        value: root.player?.isPlaying ?? false
    }

    HoverHandler {
        id: hover
    }
    TapHandler {
        onTapped: if (root.player?.canTogglePlaying) root.player.togglePlaying()
    }

    Cover {
        size: 22
        radius: 5
        url: root.player?.trackArtUrl ?? ""
    }

    Text {
        Layout.maximumWidth: 500
        text: root.player ? `${root.player.trackArtist} — ${root.player.trackTitle}` : ""
        elide: Text.ElideRight
        color: root.player?.isPlaying ? Theme.accent : Theme.textDim
        font.family: Theme.font
        font.pixelSize: Theme.barFontSize
    }

    function time(seconds) {
        const s = Math.max(0, Math.floor(seconds));
        return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, "0")}`;
    }

    HoverPopup {
        id: popup
        owner: root
        ownerHovered: hover.hovered

        // MPRIS doesn't push position updates; poll it while the card is showing.
        Timer {
            running: popup.open && (root.player?.isPlaying ?? false)
            interval: 1000
            repeat: true
            onTriggered: root.player.positionChanged()
        }

        Item {
            implicitWidth: 420
            implicitHeight: body.implicitHeight

            ColumnLayout {
                id: body
                width: parent.width
                spacing: 14

                PanelHeader {
                    glyph: 0xf04c7
                    badgeColor: Theme.sage
                    caption: "Spotify"
                    title: root.player?.isPlaying ? "Now playing" : "Paused"
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 16

                    // Click the cover to bring Spotify's window up.
                    Cover {
                        size: 132
                        radius: 18
                        url: root.player?.trackArtUrl ?? ""
                        TapHandler {
                            onTapped: if (root.player?.canRaise) root.player.raise()
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        SansText {
                            Layout.fillWidth: true
                            text: root.player?.trackTitle ?? ""
                            font.pixelSize: 20
                            font.weight: Font.Bold
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                        }
                        SansText {
                            Layout.fillWidth: true
                            text: root.player?.trackArtist ?? ""
                            color: Theme.accent
                        }
                        SansText {
                            Layout.fillWidth: true
                            visible: text !== ""
                            text: root.player?.trackAlbum ?? ""
                            color: Theme.textDim
                            font.pixelSize: 13
                            font.weight: Font.Normal
                        }
                    }
                }

                SpectrumBars {
                    Layout.fillWidth: true
                    implicitHeight: 56
                    minimum: 4
                    gap: 5
                }

                // Seek bar; click anywhere on it to jump there.
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: (root.player?.lengthSupported ?? false) && root.player.length > 0
                    spacing: 4

                    WavyBar {
                        id: seek
                        Layout.fillWidth: true
                        value: (root.player?.position ?? 0) / (root.player?.length || 1)

                        MouseArea {
                            anchors.fill: parent
                            anchors.topMargin: -6
                            anchors.bottomMargin: -6
                            enabled: root.player?.canSeek ?? false
                            cursorShape: Qt.PointingHandCursor
                            onClicked: mouse => root.player.position = Math.max(0, Math.min(1, mouse.x / seek.width)) * root.player.length
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true

                        CapsLabel {
                            Layout.fillWidth: true
                            text: root.time(root.player?.position ?? 0)
                        }
                        CapsLabel {
                            text: root.time(root.player?.length ?? 0)
                        }
                    }
                }

                RowLayout {
                    Layout.alignment: Qt.AlignHCenter
                    spacing: 12

                    RoundButton {
                        visible: root.player?.shuffleSupported ?? false
                        glyph: root.player?.shuffle ? 0xf049d : 0xf049e
                        ink: root.player?.shuffle ? Theme.accent : Theme.textDim
                        onClicked: root.player.shuffle = !root.player.shuffle
                    }
                    RoundButton {
                        enabled: root.player?.canGoPrevious ?? false
                        glyph: 0xf04ae
                        size: 48
                        onClicked: root.player.previous()
                    }
                    RoundButton {
                        enabled: root.player?.canTogglePlaying ?? false
                        glyph: root.player?.isPlaying ? 0xf03e4 : 0xf040a
                        size: 60
                        radius: 20
                        fill: Theme.accent
                        ink: Theme.accentText
                        onClicked: root.player.togglePlaying()
                    }
                    RoundButton {
                        enabled: root.player?.canGoNext ?? false
                        glyph: 0xf04ad
                        size: 48
                        onClicked: root.player.next()
                    }
                    // Repeat cycles off → playlist → track.
                    RoundButton {
                        visible: root.player?.loopSupported ?? false
                        glyph: root.player?.loopState === MprisLoopState.Track ? 0xf0458
                             : root.player?.loopState === MprisLoopState.Playlist ? 0xf0456 : 0xf0457
                        ink: root.player?.loopState === MprisLoopState.None ? Theme.textDim : Theme.accent
                        onClicked: root.player.loopState = root.player.loopState === MprisLoopState.None ? MprisLoopState.Playlist
                                                         : root.player.loopState === MprisLoopState.Playlist ? MprisLoopState.Track
                                                         : MprisLoopState.None
                    }
                }
            }
        }
    }

    // Album art, or a music note while there's none (or it's still loading).
    // (Inline components can't see `root`, so the URL is passed in.)
    component Cover: ClippingRectangle {
        id: cover
        property int size
        property string url
        implicitWidth: size
        implicitHeight: size
        color: Theme.surface

        Text {
            anchors.centerIn: parent
            visible: art.status !== Image.Ready
            text: String.fromCodePoint(0xf075a)
            color: Theme.textDim
            font.family: Theme.font
            font.pixelSize: cover.size / 2
        }
        Image {
            id: art
            anchors.fill: parent
            source: cover.url
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: cover.size * 2
            sourceSize.height: cover.size * 2
        }
    }
}
