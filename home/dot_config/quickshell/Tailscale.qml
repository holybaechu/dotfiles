pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// tailscale has no event stream readable without operator rights, so poll `status`.
Singleton {
    id: root

    property var status: null

    readonly property bool connected: status?.BackendState === "Running"
    readonly property var exitNode: {
        const id = status?.ExitNodeStatus?.ID;
        return id ? Object.values(status.Peer ?? {}).find(p => p.ID === id) ?? null : null;
    }

    Process {
        id: poll

        command: ["tailscale", "status", "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.status = JSON.parse(text);
                } catch (e) {
                    root.status = null;
                }
            }
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: poll.running = true
    }
}
