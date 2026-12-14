pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property string socketPath: Quickshell.env("NIRI_SOCKET")

    property var workspaces: []
    property var windows: ({})
    readonly property var focusedWindow: Object.values(windows).find(w => w.isFocused) ?? null

    function focusWorkspace(id) {
        request.createObject(root, {
            payload: {
                Action: {
                    FocusWorkspace: {
                        reference: {
                            Id: id
                        }
                    }
                }
            }
        });
    }

    function windowsOn(workspaceId) {
        return Object.values(windows).filter(w => w.workspaceId === workspaceId);
    }

    // xembedsniproxy's container windows are invisible (see the niri
    // window rule), so they shouldn't count as windows in the bar.
    function isHidden(w) {
        return w.app_id === "xembedsniproxy";
    }

    function toWorkspace(w) {
        return {
            id: w.id,
            idx: w.idx,
            name: w.name,
            output: w.output,
            isActive: w.is_active,
            isFocused: w.is_focused,
            isUrgent: w.is_urgent,
            activeWindowId: w.active_window_id
        };
    }

    function toWindow(w) {
        return {
            id: w.id,
            title: w.title ?? "",
            appId: w.app_id ?? "",
            workspaceId: w.workspace_id,
            isFocused: w.is_focused,
            isUrgent: w.is_urgent
        };
    }

    function mapWorkspaces(f) {
        workspaces = workspaces.map(w => Object.assign({}, w, f(w)));
    }

    function mapWindows(f) {
        const next = {};
        for (const w of Object.values(windows))
            next[w.id] = Object.assign({}, w, f(w));
        windows = next;
    }

    readonly property var reducers: ({
            WorkspacesChanged: e => {
                workspaces = e.workspaces.map(toWorkspace).sort((a, b) => a.idx - b.idx);
            },
            WorkspaceActivated: e => {
                const output = workspaces.find(w => w.id === e.id)?.output;
                mapWorkspaces(w => ({
                            isActive: w.output === output ? w.id === e.id : w.isActive,
                            isFocused: e.focused ? w.id === e.id : w.isFocused
                        }));
            },
            WorkspaceUrgencyChanged: e => mapWorkspaces(w => w.id === e.id ? {
                    isUrgent: e.urgent
                } : {}),
            WorkspaceActiveWindowChanged: e => mapWorkspaces(w => w.id === e.workspace_id ? {
                    activeWindowId: e.active_window_id
                } : {}),
            WindowsChanged: e => {
                const next = {};
                for (const w of e.windows.filter(w => !isHidden(w)))
                    next[w.id] = toWindow(w);
                windows = next;
            },
            WindowOpenedOrChanged: e => {
                if (isHidden(e.window))
                    return;
                const win = toWindow(e.window);
                if (win.isFocused)
                    mapWindows(() => ({
                                isFocused: false
                            }));
                windows = Object.assign({}, windows, {
                    [win.id]: win
                });
            },
            WindowClosed: e => {
                const next = Object.assign({}, windows);
                delete next[e.id];
                windows = next;
            },
            WindowFocusChanged: e => mapWindows(w => ({
                        isFocused: w.id === e.id
                    })),
            WindowUrgencyChanged: e => mapWindows(w => w.id === e.id ? {
                    isUrgent: e.urgent
                } : {})
        })

    function apply(line) {
        const event = JSON.parse(line);
        const name = Object.keys(event)[0];
        const reduce = reducers[name];
        if (reduce)
            reduce(event[name]);
    }

    // niri resends the full state on every new event stream, so a reconnect
    // starts from empty state instead of trying to reconcile stale data.
    Socket {
        id: events

        path: root.socketPath
        connected: true
        onConnectedChanged: {
            if (connected) {
                write('"EventStream"\n');
                flush();
            } else {
                root.workspaces = [];
                root.windows = {};
                reconnect.start();
            }
        }
        onError: reconnect.start()
        parser: SplitParser {
            onRead: line => root.apply(line)
        }
    }

    Timer {
        id: reconnect

        interval: 1000
        onTriggered: events.connected = true
    }

    // niri answers one request per connection, so each action gets its own socket.
    Component {
        id: request

        Socket {
            id: req

            property var payload

            path: root.socketPath
            connected: true
            onConnectedChanged: {
                if (connected) {
                    write(JSON.stringify(payload) + "\n");
                    flush();
                } else {
                    destroy();
                }
            }
            parser: SplitParser {
                onRead: reply => {
                    if (!reply.includes('"Ok"'))
                        console.warn("niri request failed:", reply);
                    req.connected = false;
                }
            }
        }
    }
}
