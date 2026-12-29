// Dune amber palette, shared with the hypr borders (conf/looks.lua), hyprlock, hyprtoolkit.conf and ghostty.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    // See-through: Hyprland blurs what is behind it (frosted-shell in conf/rules.lua, keep above its ignore_alpha).
    readonly property color background: "#cc231f18"
    readonly property color surface: "#352f27"
    readonly property color surfaceHigh: "#483f33"
    // Empty part of gauges/bars and card borders: visible on both background and surface,
    // and the accent fill on it is 3.9:1.
    readonly property color track: "#5c5142"
    readonly property color text: "#ebe1d4"
    readonly property color textDim: "#d1c5b4"
    readonly property color accent: "#e0b070"
    readonly property color accentText: "#422c05"
    // Main card of a panel: deep amber, its lighter wave, and the text on both.
    readonly property color container: "#5b4218"
    readonly property color containerHigh: "#71552a"
    readonly property color heroText: "#ffdfae"
    readonly property color heroTextDim: "#ebcf9f"
    readonly property color urgent: "#ff6b5e"
    readonly property color good: "#a6e3a1"
    readonly property color warning: "#f9e2af"
    // Pastels behind the panel icons, and the icon color on them.
    readonly property color peach: "#f2b8a0"
    readonly property color sage: "#b9cf9a"
    readonly property color sky: "#a9cbd6"
    readonly property color rose: "#e6b0b8"
    readonly property color badgeInk: "#2b2115"

    readonly property string font: "JetBrainsMono Nerd Font"
    readonly property string sans: "Adwaita Sans" // panel text and headlines
    readonly property int fontSize: 13      // popups, OSD
    readonly property int barFontSize: 15   // bar text
    readonly property int barIconSize: 18   // bar icons
    readonly property int barSpacing: 26    // between bar items; their highlights reach 8px past each side
    readonly property int barHeight: 36
    readonly property real desktopOpacity: 0.4 // clock, weather and alerts on the wallpaper
    readonly property int radius: 10
    readonly property int spacing: 8
}
