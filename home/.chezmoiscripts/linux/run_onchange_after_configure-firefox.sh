#!/bin/bash
set -euo pipefail

# System policies, because the profile folder has a random name that
# chezmoi can't target. Firefox installs the extensions from AMO on next start.
# Tridactyl's internal UUID is pinned so the start page URL is the same
# on every machine; Firefox picks it up only before it assigns one itself.
# #start makes the URL differ from the new tab URL; Firefox focuses the
# address bar on startup when the two match exactly.
sudo install -d /etc/firefox/policies
sudo tee /etc/firefox/policies/policies.json >/dev/null <<'JSON'
{
  "policies": {
    "DisableTelemetry": true,
    "DisableFirefoxStudies": true,
    "DontCheckDefaultBrowser": true,
    "UserMessaging": {
      "ExtensionRecommendations": false,
      "FeatureRecommendations": false,
      "MoreFromMozilla": false,
      "SkipOnboarding": true
    },
    "ExtensionSettings": {
      "tridactyl.vim@cmcaine.co.uk": {
        "installation_mode": "normal_installed",
        "install_url": "https://addons.mozilla.org/firefox/downloads/latest/tridactyl-vim/latest.xpi",
        "default_area": "menupanel"
      },
      "uBlock0@raymondhill.net": {
        "installation_mode": "normal_installed",
        "install_url": "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi"
      },
      "{d634138d-c276-4fc8-924b-40a0ea21d284}": {
        "installation_mode": "normal_installed",
        "install_url": "https://addons.mozilla.org/firefox/downloads/latest/1password-x-password-manager/latest.xpi",
        "default_area": "navbar"
      }
    },
    "Preferences": {
      "browser.startup.homepage": { "Value": "moz-extension://5a8c2a8b-03fd-4b74-a2e2-b4f2bd22d223/static/newtab.html#start", "Status": "default" },
      "browser.startup.page": { "Value": 1, "Status": "default" },
      "extensions.webextensions.uuids": { "Value": "{\"tridactyl.vim@cmcaine.co.uk\":\"5a8c2a8b-03fd-4b74-a2e2-b4f2bd22d223\"}", "Status": "default" },
      "browser.newtabpage.activity-stream.showSponsored": { "Value": false, "Status": "default" },
      "browser.newtabpage.activity-stream.showSponsoredTopSites": { "Value": false, "Status": "default" },
      "toolkit.legacyUserProfileCustomizations.stylesheets": { "Value": true, "Status": "default" },
      "ui.key.menuAccessKeyFocuses": { "Value": false, "Status": "default" }
    }
  }
}
JSON
