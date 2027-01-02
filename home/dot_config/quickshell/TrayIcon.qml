import QtQuick
import Quickshell.Services.SystemTray
import Quickshell.Widgets

MouseArea {
    id: root

    required property SystemTrayItem modelData
    // The window the icon sits in; its menu opens as a child of it.
    required property var window

    signal activated

    implicitWidth: 16
    implicitHeight: 16
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: mouse => {
        if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
            modelData.activate();
            activated();
            return;
        }
        if (modelData.hasMenu) {
            const p = mapToItem(null, 0, height);
            modelData.display(window, p.x, p.y);
        }
    }

    IconImage {
        anchors.centerIn: parent
        implicitSize: 16
        source: root.modelData.icon
    }
}
