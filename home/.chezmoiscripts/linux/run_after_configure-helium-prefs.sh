#!/bin/bash
set -euo pipefail

# Helium owns these files and rewrites them on exit, so they are merged
# rather than managed, and only while it's closed. Runs on every apply:
# the profile only exists after Helium's first launch.
root="$HOME/.config/net.imput.helium"
if pgrep -x helium >/dev/null; then
  echo "Helium is running; quit it and apply again to set its preferences." >&2
  exit 0
fi

merge() {
  local file=$1 filter=$2 tmp
  [[ -f $file ]] || return 0
  tmp=$(mktemp)
  jq "$filter" "$file" >"$tmp" && mv "$tmp" "$file"
}

# Allows browser-use to attach, with an Allow prompt per connection.
merge "$root/Local State" '.devtools.remote_debugging["user-enabled"] = true'

# Zen mode hides the tab strip and toolbar until the pointer nears them.
merge "$root/Default/Preferences" '.helium.browser.zen_mode = true'
