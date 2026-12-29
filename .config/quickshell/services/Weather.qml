// Today's weather from Open-Meteo (no account needed) for the place in desktop.local.json.
// Without a place, nothing is requested and `ready` stays false.
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string place: LocalSettings.values.place ?? ""
    readonly property var latitude: LocalSettings.values.latitude
    readonly property var longitude: LocalSettings.values.longitude
    readonly property bool configured: typeof latitude === "number" && typeof longitude === "number"
    readonly property string spot: configured ? `latitude=${latitude}&longitude=${longitude}` : ""
    // The old place's forecast must not show under the new name.
    onSpotChanged: {
        ready = false;
        if (configured)
            Qt.callLater(poll.restart);
    }

    property bool ready: false
    property bool failed: false
    property real updated: 0 // ms since the epoch
    property int temperature: 0
    property int high: 0
    property int low: 0
    property int rain: 0 // highest chance today, %
    property int code: 0 // WMO weather code
    property bool day: true

    readonly property var look: describe(code, day)
    readonly property string icon: String.fromCodePoint(look[0])
    readonly property string description: look[1]

    // [Nerd Font code point, text]
    function describe(c, isDay) {
        if (c === 0)
            return [isDay ? 0xf0599 : 0xf0594, "Despejado"];
        if (c <= 2)
            return [isDay ? 0xf0595 : 0xf0f31, "Intervalos nubosos"];
        if (c === 3)
            return [0xf0590, "Cubierto"];
        if (c <= 48)
            return [0xf0591, "Niebla"];
        if (c <= 57)
            return [0xf0597, "Llovizna"];
        if (c <= 67)
            return [0xf0597, "Lluvia"];
        if (c <= 77)
            return [0xf0598, "Nieve"];
        if (c <= 82)
            return [0xf0596, "Chubascos"];
        if (c <= 86)
            return [0xf0598, "Chubascos de nieve"];
        return [0xf0593, "Tormenta"];
    }

    function fail(reason) {
        console.warn("Weather:", reason);
        failed = true;
        // Better nothing than an old forecast.
        if (Date.now() - updated > 3 * 3600000)
            ready = false;
    }

    function refresh() {
        const asked = spot;
        const request = new XMLHttpRequest();
        request.onreadystatechange = () => {
            if (request.readyState !== XMLHttpRequest.DONE || asked !== root.spot)
                return;
            if (request.status !== 200) {
                root.fail(`HTTP ${request.status}`);
                return;
            }
            try {
                const data = JSON.parse(request.responseText);
                root.temperature = Math.round(data.current.temperature_2m);
                root.code = data.current.weather_code;
                root.day = data.current.is_day === 1;
                root.high = Math.round(data.daily.temperature_2m_max[0]);
                root.low = Math.round(data.daily.temperature_2m_min[0]);
                root.rain = data.daily.precipitation_probability_max[0] ?? 0;
                root.updated = Date.now();
                root.failed = false;
                root.ready = true;
            } catch (e) {
                root.fail(e);
            }
        };
        request.open("GET", `https://api.open-meteo.com/v1/forecast?${spot}`
            + "&current=temperature_2m,weather_code,is_day"
            + "&daily=temperature_2m_max,temperature_2m_min,precipitation_probability_max"
            + "&timezone=auto&forecast_days=1");
        request.send();
    }

    Timer {
        id: poll
        interval: root.failed ? 120000 : 1800000
        running: root.configured
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
}
