#!/bin/bash
set -euo pipefail

# NetworkManager handles connections and uses iwd for Wi-Fi instead of
# wpa_supplicant. NetworkManager starts iwd over D-Bus, so iwd.service
# stays disabled. Restart only when the backend changes: a restart drops
# the current connection. Re-runs whenever this file changes.
conf=/etc/NetworkManager/conf.d/wifi_backend.conf
want=$'[device]\nwifi.backend=iwd'
if [[ "$(cat "$conf" 2>/dev/null)" != "$want" ]]; then
  printf '%s\n' "$want" | sudo tee "$conf" >/dev/null
  sudo systemctl restart NetworkManager
fi
sudo systemctl enable --now NetworkManager
