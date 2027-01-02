import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Services.UPower
import Quickshell.Widgets

PanelWindow {
    id: bar

    required property ShellScreen modelData

    readonly property var workspaces: Niri.workspaces.filter(w => w.output === modelData.name)
    readonly property var activeWorkspace: workspaces.find(w => w.isActive) ?? null
    readonly property var activeWindow: activeWorkspace ? Niri.windows[activeWorkspace.activeWindowId] ?? null : null

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight
    exclusiveZone: Theme.barHeight
    color: Theme.color.bg

    RowLayout {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 4
        width: Math.min(implicitWidth, clockLabel.x - Theme.gap - anchors.leftMargin)
        spacing: 8

        Row {
            spacing: 2

            Repeater {
                model: bar.workspaces

                MouseArea {
                    id: ws

                    required property var modelData
                    readonly property int windowCount: Niri.windowsOn(modelData.id).length
                    readonly property var style: {
                        const c = Theme.color;
                        if (modelData.isUrgent)
                            return { bg: c.red, fg: c.bg };
                        if (modelData.isFocused)
                            return { bg: c.accent, fg: c.bg };
                        if (modelData.isActive)
                            return { bg: c.bgActive, fg: c.fg };
                        return { bg: "transparent", fg: windowCount > 0 ? c.fg : c.fgDim };
                    }

                    implicitWidth: cell.implicitWidth + 10
                    implicitHeight: Theme.barHeight - 6
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Niri.focusWorkspace(modelData.id)

                    Rectangle {
                        anchors.fill: parent
                        radius: 3
                        color: ws.style.bg
                    }

                    Row {
                        id: cell

                        anchors.centerIn: parent
                        spacing: 4

                        Label {
                            text: ws.modelData.idx
                            color: ws.style.fg
                        }
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            visible: ws.windowCount > 0

                            Repeater {
                                model: Math.min(ws.windowCount, 5)

                                Rectangle {
                                    width: 4
                                    height: 4
                                    radius: 2
                                    color: ws.style.fg
                                }
                            }
                        }
                    }
                }
            }
        }

        Label {
            visible: bar.activeWindow !== null
            text: bar.activeWindow?.appId.split(".").pop() ?? ""
            color: Theme.color.fgDim
        }
        Label {
            visible: bar.activeWindow !== null
            Layout.fillWidth: true
            Layout.maximumWidth: Math.ceil(implicitWidth)
            text: bar.activeWindow?.title ?? ""
            elide: Text.ElideRight
        }
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Label {
        id: clockLabel

        anchors.centerIn: parent
        text: clock.date.toLocaleString(Qt.locale(), Locale.ShortFormat)
    }

    RowLayout {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 8
        spacing: Theme.gap

        Row {
            spacing: 6

            Repeater {
                model: SystemTray.items

                MouseArea {
                    id: trayItem

                    required property SystemTrayItem modelData

                    implicitWidth: 16
                    implicitHeight: 16
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: mouse => {
                        if (mouse.button === Qt.LeftButton && !modelData.onlyMenu) {
                            modelData.activate();
                            return;
                        }
                        if (modelData.hasMenu) {
                            const p = mapToItem(null, 0, height);
                            modelData.display(bar, p.x, p.y);
                        }
                    }

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 16
                        source: trayItem.modelData.icon
                    }
                }
            }
        }

        Stat {
            readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi && d.connected)
            readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected)
            readonly property var network: wifi?.networks.values.find(n => n.connected) ?? null

            // wifi_strength_outline, _1 … _4
            readonly property var wifiIcons: ["\u{f092f}", "\u{f091f}", "\u{f0922}", "\u{f0925}", "\u{f0928}"]

            icon: network ? wifiIcons[Math.round(network.signalStrength * 4)] : wired ? "\u{f0200}" : "\u{f092e}"
            value: network?.name ?? ""
            valueColor: network || wired ? Theme.color.fg : Theme.color.red
            onClicked: Quickshell.execDetached(["ghostty", "-e", "nmtui"])
        }

        Stat {
            // lan_disconnect, lan_connect, vpn
            icon: !Tailscale.connected ? "\u{f0319}" : Tailscale.exitNode ? "\u{f0582}" : "\u{f0318}"
            value: Tailscale.exitNode?.HostName ?? ""
            valueColor: Tailscale.connected ? Theme.color.fg : Theme.color.red
            onClicked: Quickshell.execDetached(["ghostty", "-e", "tsui"])
        }

        Stat {
            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property var device: Bluetooth.devices.values.find(d => d.connected) ?? null

            visible: adapter !== null
            // bluetooth_off, bluetooth_connect, bluetooth
            icon: !adapter?.enabled ? "\u{f00b2}" : device ? "\u{f00b1}" : "\u{f00af}"
            value: device?.name ?? ""
            onClicked: Quickshell.execDetached(["ghostty", "-e", "bluetui"])
        }

        Stat {
            readonly property PwNode sink: Pipewire.defaultAudioSink
            readonly property bool muted: sink?.audio?.muted ?? false

            readonly property real volume: sink?.audio?.volume ?? 0

            // volume_off, _low, _medium, _high
            icon: !sink?.audio || muted ? "\u{f0581}" : volume < 0.34 ? "\u{f057f}" : volume < 0.67 ? "\u{f0580}" : "\u{f057e}"
            value: !sink?.audio || muted ? "" : `${Math.round(volume * 100)}%`
            valueColor: muted ? Theme.color.red : Theme.color.fg
            onClicked: sink.audio.muted = !muted
            onWheel: wheel => {
                const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                sink.audio.volume = Math.max(0, Math.min(1, sink.audio.volume + step));
            }

            PwObjectTracker {
                objects: [Pipewire.defaultAudioSink]
            }
        }

        Stat {
            // weather_night, weather_sunny
            icon: Theme.dark ? "\u{f0594}" : "\u{f0599}"
            onClicked: Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", Theme.dark ? "prefer-light" : "prefer-dark"])
        }

        Stat {
            readonly property var profiles: [PowerProfile.PowerSaver, PowerProfile.Balanced].concat(PowerProfiles.hasPerformanceProfile ? [PowerProfile.Performance] : [])

            // leaf, scale_balance, speedometer
            icon: ({
                    [PowerProfile.PowerSaver]: "\u{f032a}",
                    [PowerProfile.Balanced]: "\u{f05d1}",
                    [PowerProfile.Performance]: "\u{f04c5}"
                })[PowerProfiles.profile]
            onClicked: PowerProfiles.profile = profiles[(profiles.indexOf(PowerProfiles.profile) + 1) % profiles.length]
        }

        Stat {
            readonly property UPowerDevice battery: UPower.displayDevice
            readonly property int percent: Math.round(battery.percentage * 100)
            readonly property bool charging: battery.state === UPowerDeviceState.Charging
            readonly property bool discharging: battery.state === UPowerDeviceState.Discharging

            function duration(seconds) {
                const minutes = Math.round(seconds / 60);
                return `${Math.floor(minutes / 60)}h ${minutes % 60}m`;
            }

            visible: battery.isLaptopBattery
            acceptedButtons: Qt.NoButton
            // Index = percent / 10. battery_outline, _10 … _90, battery;
            // battery_charging_outline, _10 … _100.
            readonly property var levelIcons: ["\u{f008e}", "\u{f007a}", "\u{f007b}", "\u{f007c}", "\u{f007d}", "\u{f007e}", "\u{f007f}", "\u{f0080}", "\u{f0081}", "\u{f0082}", "\u{f0079}"]
            readonly property var chargingIcons: ["\u{f089f}", "\u{f089c}", "\u{f0086}", "\u{f0087}", "\u{f0088}", "\u{f089d}", "\u{f0089}", "\u{f089e}", "\u{f008a}", "\u{f008b}", "\u{f0085}"]

            icon: (charging ? chargingIcons : levelIcons)[Math.round(percent / 10)]
            value: `${percent}%${discharging && battery.timeToEmpty > 0 ? " " + duration(battery.timeToEmpty) : ""}`
            valueColor: discharging && percent < 15 ? Theme.color.red : discharging && percent < 30 ? Theme.color.yellow : Theme.color.fg
        }
    }
}
