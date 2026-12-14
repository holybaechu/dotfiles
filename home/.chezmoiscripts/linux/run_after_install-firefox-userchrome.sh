#!/bin/bash
set -euo pipefail

# The profile folder name is random, so read it from installs.ini. Runs on
# every apply: the profile only exists after Firefox's first launch.
for root in "$HOME/.config/mozilla/firefox" "$HOME/.mozilla/firefox"; do
  [[ -f $root/installs.ini ]] || continue
  sed -n 's/^Default=//p' "$root/installs.ini" | sort -u | while read -r profile; do
    mkdir -p "$root/$profile/chrome"
    cat >"$root/$profile/chrome/userChrome.css" <<'CSS'
/* Toolbar and tabs stay fully hidden until the address bar has focus (Ctrl+L). */
:root:not([customizing]) #navigator-toolbox:not(:focus-within) {
  max-height: 0 !important;
  min-height: 0 !important;
  overflow: hidden !important;
  border: none !important;
}

/* The address bar isn't clipped by the toolbox, so collapse it as well. */
:root:not([customizing]) #navigator-toolbox:not(:focus-within) :is(#nav-bar, #urlbar) {
  max-height: 0 !important;
  min-height: 0 !important;
  opacity: 0 !important;
}

#navigator-toolbox::after {
  display: none !important;
}
CSS
  done
done
