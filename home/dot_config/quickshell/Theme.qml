pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property bool dark: Qt.styleHints.colorScheme === Qt.ColorScheme.Dark

    readonly property var operandi: ({
            bg: "#ffffff",
            bgDim: "#f2f2f2",
            bgActive: "#c4c4c4",
            fg: "#000000",
            fgDim: "#595959",
            border: "#9f9f9f",
            accent: "#0031a9",
            red: "#a60000",
            yellow: "#6f5500",
            green: "#006800"
        })
    readonly property var vivendi: ({
            bg: "#000000",
            bgDim: "#1e1e1e",
            bgActive: "#535353",
            fg: "#ffffff",
            fgDim: "#989898",
            border: "#646464",
            accent: "#2fafff",
            red: "#ff5f59",
            yellow: "#d0bc00",
            green: "#44bc44"
        })
    readonly property var color: dark ? vivendi : operandi

    readonly property string font: "Monaspace Neon"
    readonly property int fontSize: 13
    // Nerd Font Material Design glyphs (ttf-nerd-fonts-symbols-mono).
    readonly property string iconFont: "Symbols Nerd Font Mono"
    readonly property int iconSize: 15
    readonly property int barHeight: 26
    readonly property int gap: 12
}
