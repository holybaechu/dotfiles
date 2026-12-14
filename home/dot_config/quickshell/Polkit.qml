import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Polkit
import Quickshell.Wayland

Scope {
    PolkitAgent {
        id: agent
    }

    PanelWindow {
        id: prompt

        readonly property AuthFlow flow: agent.flow
        readonly property string focusedOutput: Niri.workspaces.find(w => w.isFocused)?.output ?? ""

        visible: agent.isActive
        screen: Quickshell.screens.find(s => s.name === focusedOutput) ?? Quickshell.screens[0]
        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "quickshell-polkit"
        color: Qt.rgba(0, 0, 0, 0.5)

        Rectangle {
            anchors.centerIn: parent
            width: 420
            height: content.implicitHeight + 2 * Theme.gap
            radius: 6
            color: Theme.color.bgDim
            border.color: Theme.color.border

            ColumnLayout {
                id: content

                anchors.fill: parent
                anchors.margins: Theme.gap
                spacing: 8

                Label {
                    Layout.fillWidth: true
                    text: "Authentication required"
                    font.bold: true
                }
                Label {
                    Layout.fillWidth: true
                    text: prompt.flow?.message ?? ""
                    color: Theme.color.fgDim
                    wrapMode: Text.Wrap
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: Theme.barHeight + 4
                    radius: 3
                    color: Theme.color.bg
                    border.color: input.activeFocus ? Theme.color.accent : Theme.color.border

                    TextInput {
                        id: input

                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        color: Theme.color.fg
                        font.family: Theme.font
                        font.pixelSize: Theme.fontSize
                        echoMode: prompt.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                        enabled: prompt.flow?.isResponseRequired ?? false
                        focus: true

                        Keys.onReturnPressed: prompt.flow.submit(text)
                        Keys.onEnterPressed: prompt.flow.submit(text)
                        Keys.onEscapePressed: prompt.flow.cancelAuthenticationRequest()

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: !input.text
                            text: prompt.flow?.inputPrompt.replace(/:\s*$/, "") ?? ""
                            color: Theme.color.fgDim
                        }
                    }
                }

                Label {
                    Layout.fillWidth: true
                    visible: text !== ""
                    text: prompt.flow?.failed ? "Wrong password, try again" : prompt.flow?.supplementaryMessage ?? ""
                    color: prompt.flow?.failed || prompt.flow?.supplementaryIsError ? Theme.color.red : Theme.color.fgDim
                    wrapMode: Text.Wrap
                }
            }
        }

        Connections {
            target: prompt.flow

            // Polkit asks again after a wrong password; start each attempt empty.
            function onIsResponseRequiredChanged() {
                input.clear();
                input.forceActiveFocus();
            }
        }

        onVisibleChanged: if (visible) {
            input.clear();
            input.forceActiveFocus();
        }
    }
}
