#!/bin/bash
set -euo pipefail

# Services for packages in install-packages. ufw only loads rules while
# /etc/ufw/ufw.conf has ENABLED=yes, which `ufw enable` sets; --force
# skips its confirmation prompt. The docker group lets docker run without
# sudo; it takes effect at the next login.
# Re-runs whenever this file changes.
sudo systemctl enable --now \
  bluetooth.service \
  cups.service \
  docker.service \
  power-profiles-daemon.service \
  ufw.service
sudo ufw --force enable
sudo usermod -aG docker "$USER"
