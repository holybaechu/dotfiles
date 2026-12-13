{{ if eq .chezmoi.os "linux" -}}
#!/bin/bash
set -euo pipefail

# Cider Primer is a manual download, so the AppImage isn't in this repo.
# Drop it at ~/Applications/Cider.AppImage; this pulls its icon out for
# the launcher entry once it is there.
appimage="$HOME/Applications/Cider.AppImage"
icon="$HOME/.local/share/icons/cider.png"
[[ -f "$appimage" && ! -f "$icon" ]] || exit 0

chmod +x "$appimage"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
(cd "$tmp" && "$appimage" --appimage-extract usr/share/icons/hicolor/1024x1024/apps/Cider.png >/dev/null)
mkdir -p "$(dirname "$icon")"
cp "$tmp/squashfs-root/usr/share/icons/hicolor/1024x1024/apps/Cider.png" "$icon"
{{ end -}}
