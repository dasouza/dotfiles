import QtQuick
import qs

// Small monospaced caption in capitals, used above values and sections in the panels.
Text {
    color: Theme.textDim
    textFormat: Text.PlainText
    elide: Text.ElideRight
    font.family: Theme.font
    font.pixelSize: 11
    font.capitalization: Font.AllUppercase
    font.letterSpacing: 0.5
}
