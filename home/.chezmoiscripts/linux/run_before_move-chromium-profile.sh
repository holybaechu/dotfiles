#!/bin/bash
set -euo pipefail

# ~/.config/chromium becomes a link to Helium's profile, so a profile left
# by the old Chromium is moved out of the way first.
dir="$HOME/.config/chromium"
[[ -d $dir && ! -L $dir ]] || exit 0
if pgrep -x chromium >/dev/null; then
  echo "Quit Chromium and apply again; its profile has to move to $dir.old." >&2
  exit 1
fi
mv "$dir" "$dir.old"
