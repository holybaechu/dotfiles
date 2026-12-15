#!/bin/bash
set -euo pipefail

# Make the laptop's Right Alt (scancode b8) send KEY_HANGEUL in the
# kernel, so every keymap sees a real Hangul key: niri, the TTY, and
# Xwayland, which ignores niri's xkb options and would otherwise give
# Wine apps a plain Alt_R that fcitx5 never sees.
sudo tee /etc/udev/hwdb.d/90-ralt-hangul.hwdb >/dev/null <<'HWDB'
evdev:atkbd:*
 KEYBOARD_KEY_b8=hangeul
HWDB
sudo systemd-hwdb update
sudo udevadm trigger --subsystem-match=input --action=change
