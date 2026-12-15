#!/bin/bash
set -euo pipefail

# The Samsung OLED panel (ATNA60HR05) on the Panther Lake laptop freezes
# on the last console frame under Panel Replay: niri's first frame
# flashes, then the panel goes back to its stored copy of the boot
# text, so greetd and niri run but stay invisible. xe.enable_psr=0 does
# not cover Panel Replay; it has its own switch. The modconf hook copies
# modprobe.d into the initramfs, where xe loads, so rebuild the UKIs.
sudo tee /etc/modprobe.d/xe-panel-replay.conf >/dev/null <<'CONF'
options xe enable_panel_replay=0
CONF
sudo mkinitcpio -P
