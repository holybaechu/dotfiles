#!/bin/bash
set -euo pipefail

# ufw only loads rules while /etc/ufw/ufw.conf has ENABLED=yes, which
# `ufw enable` sets. The docker group takes effect at the next login.
# The tailscale operator lets tsui drive tailscaled without sudo.
sudo systemctl enable --now \
  bluetooth.service \
  cups.service \
  docker.service \
  power-profiles-daemon.service \
  tailscaled.service \
  ufw.service
sudo ufw --force enable
sudo ufw allow in on tailscale0
sudo tailscale set --operator="$USER"
sudo usermod -aG docker "$USER"
