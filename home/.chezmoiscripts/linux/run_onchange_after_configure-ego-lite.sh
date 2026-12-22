#!/bin/bash
set -euo pipefail

# Extensions for ego lite only. Helium shares the
# /usr/share/chromium/extensions folder, but not this policy folder.
# Chromium 160 has dropped Manifest V2, so uBlock Origin can't run here and
# its MV3 version, uBlock Origin Lite, takes its place.
# Surfingkeys and SponsorBlock come in through the shared folder, and are
# blocked: Surfingkeys would take the agent's keys as commands, and
# SponsorBlock is only wanted in Helium.
sudo install -d /etc/ego-lite/policies/managed
sudo tee /etc/ego-lite/policies/managed/extensions.json >/dev/null <<'JSON'
{
  "ExtensionInstallForcelist": [
    "aeblfdkhhhdcdjpifhhbdiojplfjncoa;https://clients2.google.com/service/update2/crx",
    "ddkjiahejlhfcafbddmgiahcphecmpfh;https://clients2.google.com/service/update2/crx"
  ],
  "ExtensionInstallBlocklist": [
    "gfbliohnnapiefjpjlpjnehglfpaknnc",
    "mnjggcdmjocbbbhaepdhchncahnbgone"
  ]
}
JSON

# 1Password's desktop app only talks to browsers it knows; ego lite isn't one.
# It rereads this file when it restarts.
sudo install -d /etc/1password
if ! sudo grep -qx ego /etc/1password/custom_allowed_browsers 2>/dev/null; then
  echo ego | sudo tee -a /etc/1password/custom_allowed_browsers >/dev/null
fi
