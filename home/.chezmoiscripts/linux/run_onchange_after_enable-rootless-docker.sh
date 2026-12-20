#!/bin/bash
set -euo pipefail

# Containers that come and go (the pi-extensions bench) run on a rootless
# daemon. Its bridge and veth interfaces live inside rootlesskit's network
# namespace, so Chromium never sees them and stops failing requests with
# ERR_NETWORK_CHANGED. The system daemon keeps long-lived containers.
sudo sysctl --system >/dev/null
systemctl --user daemon-reload
systemctl --user enable --now docker.service

if ! docker context inspect rootless >/dev/null 2>&1; then
  docker context create rootless \
    --description "Rootless daemon, for containers that churn networks" \
    --docker "host=unix://$XDG_RUNTIME_DIR/docker.sock" >/dev/null
fi
