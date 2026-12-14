#!/bin/bash
set -euo pipefail

# install-packages installs AUR packages with yay, which isn't in the
# official repos. Build yay-bin from the AUR first. The name sorts before
# install-packages, so chezmoi runs this first.
command -v yay >/dev/null && exit 0
sudo pacman -S --needed --noconfirm git base-devel
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
git clone --depth 1 https://aur.archlinux.org/yay-bin.git "$tmp/yay-bin"
(cd "$tmp/yay-bin" && makepkg -si --noconfirm)
