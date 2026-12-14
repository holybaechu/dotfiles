import QtQuick
import Quickshell
import Quickshell.Io

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {}
    }

    Variants {
        model: Quickshell.screens

        Background {}
    }

    Polkit {}

    IpcHandler {
        target: "bar"

        function state(): string {
            return JSON.stringify({
                dark: Theme.dark,
                workspaces: Niri.workspaces,
                windows: Niri.windows,
                focusedWindow: Niri.focusedWindow
            });
        }
    }
}
