#!/bin/bash
set -euo pipefail

# ~/.config/locale.conf sets LANG=ko_KR.UTF-8, which only works once
# glibc has that locale generated.
if ! grep -qx 'ko_KR.utf8' <<<"$(locale -a)"; then
  sudo sed -i 's/^#\s*\(ko_KR.UTF-8 UTF-8\)/\1/' /etc/locale.gen
  sudo locale-gen
fi
