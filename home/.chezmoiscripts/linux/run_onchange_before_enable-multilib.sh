#!/bin/bash
set -euo pipefail

# Steam and its 32-bit libraries are in multilib, which Arch ships
# commented out. The name sorts before install-packages, which needs it.
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
  sudo sed -i '/^#\[multilib\]$/,/^#Include/s/^#//' /etc/pacman.conf
  grep -q '^\[multilib\]' /etc/pacman.conf || {
    echo "enable-multilib: no commented-out [multilib] section in /etc/pacman.conf" >&2
    exit 1
  }
fi

# 32-bit libraries must match the installed 64-bit ones, so upgrade
# everything along with the new repo. No --noconfirm: replacements and
# conflicts need a human.
sudo pacman -Syu
