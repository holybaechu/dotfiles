#!/bin/bash
set -euo pipefail

spotify=$HOME/.local/share/spotify-launcher/install/usr/share/spotify
prefs=$HOME/.config/spotify/prefs

# Install Spotify without starting it, so Spicetify has files to patch.
spotify-launcher --no-exec
# Spotify writes prefs on its first start, but Spicetify won't run without it.
mkdir -p "$(dirname "$prefs")"
touch "$prefs"

# Removing the extension first keeps it listed once when this reruns.
spicetify -q -n config \
  spotify_path "$spotify" \
  prefs_path "$prefs" \
  extensions spicy-lyrics.mjs- \
  extensions spicy-lyrics.mjs

# Spicetify unpacks xpui.spa when it applies, so a stock Spotify still has it.
if [[ -e $spotify/Apps/xpui.spa ]]; then
  spicetify -q -n backup apply
else
  spicetify -q -n apply
fi
