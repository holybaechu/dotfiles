#!/bin/bash
set -euo pipefail

# No minimize/maximize/close buttons in GTK client-side header bars;
# niri manages windows from the keyboard.
gsettings set org.gnome.desktop.wm.preferences button-layout ':'

# Same face as Ghostty and the bar, for UI text and monospace alike.
gsettings set org.gnome.desktop.interface font-name 'Monaspace Neon 11'
gsettings set org.gnome.desktop.interface monospace-font-name 'Monaspace Neon 11'

# libadwaita has no exact Modus colors; blue is its nearest accent to
# the Modus blue the bar, swaync and the niri focus ring use.
gsettings set org.gnome.desktop.interface accent-color 'blue'
