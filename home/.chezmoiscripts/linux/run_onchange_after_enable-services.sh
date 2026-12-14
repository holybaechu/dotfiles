#!/bin/bash
set -euo pipefail

# ufw only loads rules while /etc/ufw/ufw.conf has ENABLED=yes, which
# `ufw enable` sets. The docker group takes effect at the next login.
sudo systemctl enable --now \
  bluetooth.service \
  cups.service \
  docker.service \
  power-profiles-daemon.service \
  ufw.service
sudo ufw --force enable
sudo usermod -aG docker "$USER"
