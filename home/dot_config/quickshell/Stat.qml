import QtQuick
import Quickshell

MouseArea {
    id: root

    property string icon
    property string value
    property string detail
    property color valueColor: Theme.color.fg

    hoverEnabled: true
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight
    cursorShape: acceptedButtons === Qt.NoButton ? Qt.ArrowCursor : Qt.PointingHandCursor

    Row {
        id: row

        spacing: 5

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.icon
            color: Qt.colorEqual(root.valueColor, Theme.color.fg) ? Theme.color.fgDim : root.valueColor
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

    PopupWindow {
        anchor.item: root
        anchor.rect.y: root.height + 8
        anchor.rect.x: (root.width - width) / 2
        visible: root.containsMouse && root.detail !== ""
        implicitWidth: tip.implicitWidth + 16
        implicitHeight: tip.implicitHeight + 8
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 3
            color: Theme.color.bg
            border.color: Theme.color.border

            Label {
                id: tip

                anchors.centerIn: parent
                text: root.detail
            }
        }
    }
}
