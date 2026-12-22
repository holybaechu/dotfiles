#!/bin/bash
set -euo pipefail

# Lets the logged-in user open SayoDevice keyboards directly, so that their
# web configurator works through WebHID. The number has to be below 73, where
# systemd acts on the uaccess tag.
sudo tee /etc/udev/rules.d/70-sayodevice.rules >/dev/null <<'RULES'
KERNEL=="hidraw*", ATTRS{idVendor}=="8089", TAG+="uaccess"
RULES
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=hidraw --action=change
