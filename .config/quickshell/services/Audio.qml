// PipeWire audio state shared by the bar icons, their card and the OSD: default devices, the
// devices to choose from, and the apps playing or recording.
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource

    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
    readonly property var sinks: nodes.filter(n => !n.isStream && n.isSink).sort(byName)
    readonly property var sources: nodes.filter(n => !n.isStream && !n.isSink).sort(byName)
    // For streams, isSink means the app plays sound; otherwise it records.
    readonly property var playing: nodes.filter(n => n.isStream && n.isSink && isApp(n))
    readonly property var recording: nodes.filter(n => n.isStream && !n.isSink && isApp(n)
        && n.properties["stream.capture.sink"] !== "true" && n.properties["stream.monitor"] !== "true")

    // Set by the card. While it's open the OSD stays hidden, since the card shows the same levels.
    property bool cardOpen: false
    // A slider is being dragged: keeps the card open when the pointer leaves it.
    property bool adjusting: false

    // Volume, mute and properties are only populated for tracked nodes.
    PwObjectTracker {
        objects: root.nodes
    }

    function byName(a, b) {
        return root.deviceName(a).localeCompare(root.deviceName(b));
    }

    // Leaves out the internal streams of combined/loopback sinks and our own level meter.
    function isApp(node) {
        const p = node.properties;
        const app = p["application.name"] ?? "";
        return app !== "" && !/quickshell/i.test(app) && !p["node.link-group"] && p["node.virtual"] !== "true";
    }

    function deviceName(node) {
        return node?.description || node?.nickname || node?.name || "No device";
    }
    function appName(node) {
        return node?.properties["application.name"] || node?.description || node?.name || "";
    }

    function deviceKind(node) {
        const name = node?.name ?? "";
        if (name.startsWith("bluez")) {
            const codec = node.properties["api.bluez5.codec"];
            return codec ? `Bluetooth  ·  ${codec.replace(/_/g, " ").toUpperCase()}` : "Bluetooth";
        }
        return name.includes("hdmi") ? "HDMI / DisplayPort"
             : name.includes(".usb-") ? "USB"
             : name.includes("iec958") ? "Digital (S/PDIF)"
             : name.startsWith("alsa_") ? "Built-in" : "Virtual";
    }
    function deviceGlyph(node) {
        const name = node?.name ?? "";
        return !node?.isSink ? 0xf036c
             : name.startsWith("bluez") ? 0xf02cb
             : name.includes("hdmi") ? 0xf0379
             : 0xf04c3;
    }

    function volumeGlyph(node) {
        const audio = node?.audio;
        if (node && !node.isSink)
            return audio?.muted ? 0xf036d : 0xf036c;
        const v = audio?.volume ?? 0;
        return !audio || audio.muted ? 0xf075f : v >= 0.66 ? 0xf057e : v >= 0.33 ? 0xf0580 : 0xf057f;
    }

    // Capped at 100%, like the volume keys.
    function setVolume(node, volume) {
        if (node?.ready && node.audio)
            node.audio.volume = Math.max(0, Math.min(1, volume));
    }
    function scroll(node, angleDelta) {
        setVolume(node, (node?.audio?.volume ?? 0) + angleDelta / 120 * 0.05);
    }
    function toggleMute(node) {
        if (node?.ready && node.audio)
            node.audio.muted = !node.audio.muted;
    }
    function select(node) {
        if (node.isSink)
            Pipewire.preferredDefaultAudioSink = node;
        else
            Pipewire.preferredDefaultAudioSource = node;
    }
}
