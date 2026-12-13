{{ if eq .chezmoi.os "linux" -}}
#!/bin/bash
set -euo pipefail

# swayosd writes /sys/class/backlight/*/brightness directly. Its udev rule
# makes that file writable by the video group, so join that group and
# re-run the rule for backlights that were added before swayosd was
# installed. The group takes effect at the next login.
sudo usermod -aG video "$USER"
sudo udevadm trigger --action=add --subsystem-match=backlight
{{ end -}}
