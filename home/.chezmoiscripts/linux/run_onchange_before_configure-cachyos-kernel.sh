#!/bin/bash
set -euo pipefail

# Boot linux-cachyos by default and keep Arch's linux as the fallback
# entry. The name sorts before install-packages: mkinitcpio only writes
# its own preset (an initramfs, not a UKI) when none exists yet.
sudo tee /etc/mkinitcpio.d/linux-cachyos.preset >/dev/null <<'PRESET'
ALL_kver="/boot/vmlinuz-linux-cachyos"
PRESETS=('default')
default_uki="/boot/EFI/Linux/cachyos.efi"
PRESET

# Limine's cmdline overrides the one built into the UKI, so take it from
# /etc/kernel/cmdline to keep one source for both entries.
cmdline=$(</etc/kernel/cmdline)
sudo tee /boot/EFI/BOOT/limine.conf >/dev/null <<CONF
timeout: 5

/CachyOS (linux-cachyos)
    protocol: efi
    path: boot():/EFI/Linux/cachyos.efi
    cmdline: $cmdline

/Arch Linux (linux)
    protocol: efi
    path: boot():/EFI/Linux/arch-linux.efi
    cmdline: $cmdline
CONF
