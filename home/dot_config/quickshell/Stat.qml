import QtQuick

MouseArea {
    id: root

    property string icon
    property string value
    property color valueColor: Theme.color.fg

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    cursorShape: acceptedButtons === Qt.NoButton ? Qt.ArrowCursor : Qt.PointingHandCursor

    Row {
        id: row

        spacing: 5

        // Dim like the old text label, unless the stat is in a warning color.
        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: root.valueColor === Theme.color.fg ? Theme.color.fgDim : root.valueColor
            font.family: Theme.iconFont
            font.pixelSize: Theme.iconSize
        }
        Label {
            anchors.verticalCenter: parent.verticalCenter
            visible: root.value !== ""
            text: root.value
            color: root.valueColor
        }
    }
}
