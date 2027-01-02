#!/bin/bash
set -euo pipefail

# niri decides what closing the lid does (~/.local/bin/lid-close), so logind
# must not suspend on its own. This also covers external power; when docked,
# logind ignores the lid by default.
sudo mkdir -p /etc/systemd/logind.conf.d
sudo tee /etc/systemd/logind.conf.d/lid.conf >/dev/null <<'CONF'
[Login]
HandleLidSwitch=ignore
CONF
sudo systemctl reload systemd-logind
