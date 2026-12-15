#!/bin/bash
set -euo pipefail

# Put CachyOS's x86-64-v3 repos above Arch's, so pacman takes every
# package CachyOS builds from them. This CPU has no AVX-512, so not v4.
# The name sorts before install-packages, which then installs
# linux-cachyos and yay from these repos.
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

if ! grep -q '^\[cachyos\]' /etc/pacman.conf; then
  key=F3B607488DB35A47
  sudo pacman-key --recv-keys "$key" --keyserver keyserver.ubuntu.com
  sudo pacman-key --lsign-key "$key"

  # The repo sections include mirrorlists that ship in the repo itself,
  # so fetch them through a throwaway config that names one server.
  cat >"$tmp/bootstrap.conf" <<'CONF'
[options]
Architecture = x86_64

[cachyos]
Server = https://mirror.cachyos.org/repo/$arch/$repo
CONF
  sudo pacman --config "$tmp/bootstrap.conf" -Sy --needed --noconfirm \
    cachyos-keyring cachyos-mirrorlist cachyos-v3-mirrorlist

  # Stock pacman's "auto" only accepts x86_64 packages, so name v3 too.
  REPOS='[cachyos-v3]
Include = /etc/pacman.d/cachyos-v3-mirrorlist

[cachyos-core-v3]
Include = /etc/pacman.d/cachyos-v3-mirrorlist

[cachyos-extra-v3]
Include = /etc/pacman.d/cachyos-v3-mirrorlist

[cachyos]
Include = /etc/pacman.d/cachyos-mirrorlist
' awk '
    /^Architecture *=/ { print "Architecture = x86_64 x86_64_v3"; next }
    /^\[core\]$/ && !done { print ENVIRON["REPOS"]; done = 1 }
    { print }
  ' /etc/pacman.conf >"$tmp/pacman.conf"
  sudo cp /etc/pacman.conf /etc/pacman.conf.arch
  sudo install -m 644 "$tmp/pacman.conf" /etc/pacman.conf
fi

# No --noconfirm from here: replacements and conflicts need a human.
sudo pacman -Syu

# -Syu only moves packages CachyOS versions higher. Reinstall the rest
# that a CachyOS repo carries; pacman takes each from the first repo that
# has it. That includes AUR packages CachyOS packages too (yay).
export LC_ALL=C
pacman -Qi | awk -F': ' '/^Name/ { n = $2 } /^Packager/ && $2 !~ /CachyOS/ { print n }' |
  sort >"$tmp/not-cachyos"
for repo in cachyos-v3 cachyos-core-v3 cachyos-extra-v3 cachyos; do
  pacman -Slq "$repo"
done | sort -u | comm -12 "$tmp/not-cachyos" - >"$tmp/switch"
[[ -s $tmp/switch ]] || exit 0
# A CachyOS build with the same name and version as Arch's has the same
# filename, so pacman would check Arch's cached copy against CachyOS's
# signature and abort. Drop those files so it downloads CachyOS's.
mapfile -t switch <"$tmp/switch"
pacman -Sp --print-format '/var/cache/pacman/pkg/%f' "${switch[@]}" |
  xargs -r sudo rm -f
sudo pacman -S "${switch[@]}"
