#!/bin/bash
set -euo pipefail

# No minimize/maximize/close buttons in GTK client-side header bars;
# niri manages windows from the keyboard.
gsettings set org.gnome.desktop.wm.preferences button-layout ':'

# Same monospace face as Ghostty and the bar.
gsettings set org.gnome.desktop.interface monospace-font-name 'Monaspace Neon 11'
