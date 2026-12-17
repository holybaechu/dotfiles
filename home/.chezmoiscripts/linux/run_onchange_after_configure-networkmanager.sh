#!/bin/bash
set -euo pipefail

# NetworkManager starts iwd over D-Bus, so iwd.service
# stays disabled. Restart only when the backend changes: a restart drops
# the current connection.
conf=/etc/NetworkManager/conf.d/wifi_backend.conf
want=$'[device]\nwifi.backend=iwd'
if [[ "$(cat "$conf" 2>/dev/null)" != "$want" ]]; then
  printf '%s\n' "$want" | sudo tee "$conf" >/dev/null
  sudo systemctl restart NetworkManager
fi

# iwd turns on Wi-Fi power save, which iwlwifi pays for with latency
# spikes, lower throughput and beacon-loss disconnects.
conf=/etc/iwd/main.conf
want=$'[DriverQuirks]\nPowerSaveDisable=iwlwifi'
if [[ "$(cat "$conf" 2>/dev/null)" != "$want" ]]; then
  sudo mkdir -p /etc/iwd
  printf '%s\n' "$want" | sudo tee "$conf" >/dev/null
  sudo systemctl try-restart iwd
fi

sudo systemctl enable --now NetworkManager
