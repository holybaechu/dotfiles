#!/bin/bash
set -euo pipefail

# ego lite installs extensions listed here on its next start. On Linux it only
# reads this system folder, not one in the profile.
extensions=(
  gfbliohnnapiefjpjlpjnehglfpaknnc # Surfingkeys
  aeblfdkhhhdcdjpifhhbdiojplfjncoa # 1Password
)
# The Web Store answers that there's nothing to install when the request
# leaves out the browser version, so the URL carries one. Any version newer
# than the extensions' minimum works.
sudo install -d /usr/share/chromium/extensions
for id in "${extensions[@]}"; do
  sudo tee "/usr/share/chromium/extensions/$id.json" >/dev/null <<'JSON'
{
  "external_update_url": "https://clients2.google.com/service/update2/crx?prodversion=999.0"
}
JSON
done
