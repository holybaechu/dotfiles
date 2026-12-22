#!/bin/bash
set -euo pipefail

# An ASIO driver for Wine that talks to PipeWire directly. DJMAX uses it to
# avoid the 10 ms period Wine gives ordinary WASAPI streams. It has to be in
# the home directory: Proton's container can't see /usr/lib/wine, where the
# AUR package puts it.
#
# Each game's prefix also needs it registered once, through that game's
# Proton, with ~/.local/bin/pipeasio-register.
version=1.10.1
sha256=ccf91a8f6fc84e0974d5c5e05dcaf8d1674596ee4f29b07468b44bd5ee725696

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL -o "$tmp/pipeasio.tar.gz" \
  "https://github.com/M0n7y5/pipeasio/releases/download/v$version/pipeasio-v$version-archlinux-x86_64.tar.gz"
echo "$sha256  $tmp/pipeasio.tar.gz" | sha256sum --check --quiet
mkdir -p "$HOME/.local"
tar -xzf "$tmp/pipeasio.tar.gz" -C "$HOME/.local" \
  ./bin/pipeasio-register \
  ./lib/wine/x86_64-unix/pipeasio64.so \
  ./lib/wine/x86_64-windows/pipeasio64.dll \
  ./share/pipeasio/manager/pipeasio-check.exe
