// Weather on the wallpaper, right-aligned: big icon and temperature over the details.
// `unit` is the screen height.
import QtQuick
import QtQuick.Effects
import qs
import qs.services

Column {
    id: root

    required property real unit

    spacing: Math.round(unit * 0.008)

    layer.enabled: true
    layer.effect: MultiEffect {
        autoPaddingEnabled: true
        shadowEnabled: true
        shadowColor: "#000000"
        shadowOpacity: 0.85
        shadowBlur: 1
    }

    Row {
        height: Math.round(root.unit * 0.165) // the icon itself; its line is much taller
        anchors.right: parent.right
        spacing: Math.round(root.unit * 0.025)

        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.icon
            color: Theme.accent
            font.family: Theme.font
            font.pixelSize: Math.round(root.unit * 0.2)
        }
        Text {
            anchors.verticalCenter: parent.verticalCenter
            text: `${Weather.temperature}°`
            color: Theme.heroText
            font.family: Theme.sans
            font.pixelSize: Math.round(root.unit * 0.12)
            font.weight: Font.Black
            font.features: { "tnum": 1 }
        }
    }
    Text {
        anchors.right: parent.right
        text: Weather.description
        color: Theme.text
        font.family: Theme.sans
        font.pixelSize: Math.round(root.unit * 0.032)
        font.weight: Font.DemiBold
    }
    Text {
        anchors.right: parent.right
        text: [Weather.place, `${Weather.low}° / ${Weather.high}°`, `Lluvia ${Weather.rain} %`]
            .filter(t => t).join("  ·  ")
        color: Theme.textDim
        font.family: Theme.sans
        font.pixelSize: Math.round(root.unit * 0.022)
        font.weight: Font.DemiBold
    }
}
