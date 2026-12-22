#!/bin/bash
set -euo pipefail

# Not in the AUR list in packages.toml: the package pins the checksum of a
# Sunbird loader whose URL always serves the latest build, so it fails to
# build whenever Sunbird is ahead of it. Skip it then; the next apply retries.
if ! pacman -Q discord-phoenix-sunbird &>/dev/null &&
  ! yay -S --needed --noconfirm discord-phoenix-sunbird; then
  echo "Skipping Discord Phoenix: the AUR package failed to install." >&2
  exit 0
fi

# Sunbird updates its plugins itself, so only fetch the missing ones.
plugins="$HOME/.local/share/discord-phoenix/sunbird/plugins"
mkdir -p "$plugins"
tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
fetch() {
  [[ ! -e "$plugins/$1.wasm" ]] || return 0
  if curl -fsSL -o "$tmp" "$2"; then
    install -m 600 "$tmp" "$plugins/$1.wasm"
  else
    echo "Skipping the Sunbird plugin $1: the download failed." >&2
  fi
}
fetch read-all https://assets.sunbird.tools/plugins/read-all.wasm
fetch game-activity-toggle https://assets.sunbird.tools/plugins/game-activity-toggle.wasm
fetch fakenitro https://plugins.sunbird.tools/fakenitro/0.7.9/plugin.wasm
