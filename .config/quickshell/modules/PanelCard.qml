import QtQuick
import QtQuick.Layouts
import qs

// Rounded section of a panel; children are stacked in a column.
Rectangle {
    default property alias content: column.data
    property alias spacing: column.spacing

    Layout.fillWidth: true
    implicitHeight: column.implicitHeight + 28
    radius: 18
    color: Theme.surface

    ColumnLayout {
        id: column
        anchors.fill: parent
        anchors.margins: 14
        spacing: 10
    }
}
