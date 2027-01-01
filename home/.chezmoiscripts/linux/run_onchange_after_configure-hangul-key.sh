#!/bin/bash
set -euo pipefail

# Make Right Alt send KEY_HANGEUL on the laptop's keyboard (scancode b8)
# and on every USB keyboard (HID usage 700e6). Doing it in the kernel lets
# every keymap see a real Hangul key: niri, the TTY, and Xwayland, which
# ignores niri's xkb options and would otherwise give Wine apps a plain
# Alt_R that fcitx5 never sees.
sudo tee /etc/udev/hwdb.d/90-ralt-hangul.hwdb >/dev/null <<'HWDB'
evdev:atkbd:*
 KEYBOARD_KEY_b8=hangeul

evdev:input:b0003*
 KEYBOARD_KEY_700e6=hangeul
HWDB
sudo systemd-hwdb update
sudo udevadm trigger --subsystem-match=input --action=change
