#!/bin/bash
set -euo pipefail

# 1Password's desktop app only talks to browsers it knows; ego lite isn't one.
# It rereads this file when it restarts.
sudo install -d /etc/1password
if ! sudo grep -qx ego /etc/1password/custom_allowed_browsers 2>/dev/null; then
  echo ego | sudo tee -a /etc/1password/custom_allowed_browsers >/dev/null
fi
