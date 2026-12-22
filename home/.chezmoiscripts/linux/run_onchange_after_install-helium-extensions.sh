#!/bin/bash
set -euo pipefail

# Helium installs extensions listed here on its next start. On Linux it only
# reads this system folder, not one in the profile. Helium's policies can't
# install them instead: its forced installs are broken (imputnet/helium#1737).
extensions=(
  gfbliohnnapiefjpjlpjnehglfpaknnc # Surfingkeys
  aeblfdkhhhdcdjpifhhbdiojplfjncoa # 1Password
  mnjggcdmjocbbbhaepdhchncahnbgone # SponsorBlock
)
# Helium leaves out the browser version when it asks the Web Store for them,
# and the store then answers that there's nothing to install, so the URL
# carries one. Any version newer than the extensions' minimum works.
sudo install -d /usr/share/chromium/extensions
for id in "${extensions[@]}"; do
  sudo tee "/usr/share/chromium/extensions/$id.json" >/dev/null <<'JSON'
{
  "external_update_url": "https://clients2.google.com/service/update2/crx?prodversion=999.0"
}
JSON
done
