{{ if eq .chezmoi.os "linux" -}}
#!/bin/bash
set -euo pipefail

# No minimize/maximize/close buttons in GTK client-side header bars;
# niri manages windows from the keyboard.
gsettings set org.gnome.desktop.wm.preferences button-layout ':'
{{ end -}}
