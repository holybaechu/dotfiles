#!/bin/bash
set -euo pipefail

# Log in through greetd with ReGreet, a GTK4 greeter. greetd runs it
# inside a minimal niri, so the login screen gets the same output scale
# as the desktop. ReGreet lists niri from /usr/share/wayland-sessions and
# starts niri-session, which loads the login shell environment, so
# ~/.config/locale.conf still applies. Only enabled, not started:
# starting it now would take over tty1 from the running session.
sudo tee /etc/greetd/config.toml >/dev/null <<'TOML'
[terminal]
vt = 1

[default_session]
command = "niri -c /etc/greetd/niri.kdl"
user = "greeter"
TOML

# niri for the greeter only. ReGreet quits after it starts the session,
# then niri quits so greetd can hand over the VT.
sudo tee /etc/greetd/niri.kdl >/dev/null <<'KDL'
output "Samsung Display Corp. ATNA60HR05-0  Unknown" {
    scale 1.75
}

input {
    keyboard {
        xkb {
            layout "us"
        }
        numlock
    }
    touchpad {
        tap
    }
}

layout {
    background-color "#000000"
}

window-rule {
    open-fullscreen true
}

hotkey-overlay {
    skip-at-startup
}

spawn-sh-at-startup "regreet; niri msg action quit --skip-confirmation"
KDL

sudo tee /etc/greetd/regreet.toml >/dev/null <<'TOML'
[GTK]
application_prefer_dark_theme = true

[appearance]
greeting_msg = ""

[widget.clock]
format = "%a %-d %b  %H:%M"
TOML

# Modus Vivendi, to match the niri focus ring and Ghostty.
sudo tee /etc/greetd/regreet.css >/dev/null <<'CSS'
@define-color window_bg_color #000000;
@define-color window_fg_color #ffffff;
@define-color view_bg_color #1e1e1e;
@define-color view_fg_color #ffffff;
@define-color headerbar_bg_color #1e1e1e;
@define-color headerbar_fg_color #ffffff;
@define-color card_bg_color #1e1e1e;
@define-color card_fg_color #ffffff;
@define-color popover_bg_color #1e1e1e;
@define-color popover_fg_color #ffffff;
@define-color dialog_bg_color #1e1e1e;
@define-color dialog_fg_color #ffffff;
@define-color accent_color #2fafff;
@define-color accent_bg_color #2fafff;
@define-color accent_fg_color #000000;
@define-color destructive_color #ff5f59;
@define-color destructive_bg_color #ff5f59;
@define-color destructive_fg_color #000000;
@define-color borders #646464;

window {
    background-color: #000000;
    color: #ffffff;
}

entry,
dropdown > button,
combobox > button {
    background-color: #1e1e1e;
    color: #ffffff;
    border: 1px solid #646464;
}

entry:focus-within {
    outline-color: #2fafff;
    border-color: #2fafff;
}

button.suggested-action {
    background-color: #2fafff;
    color: #000000;
}

button.destructive-action {
    background-color: #ff5f59;
    color: #000000;
}

label.dim-label,
.dim-label {
    color: #989898;
}
CSS

# Arch's stock greetd PAM file plus pam_gnome_keyring, which unlocks the
# login keyring with the password typed into ReGreet.
sudo tee /etc/pam.d/greetd >/dev/null <<'PAM'
#%PAM-1.0

auth       required     pam_securetty.so
auth       requisite    pam_nologin.so
auth       include      system-local-login
auth       optional     pam_gnome_keyring.so
account    include      system-local-login
session    include      system-local-login
session    optional     pam_gnome_keyring.so auto_start
PAM

sudo systemctl enable greetd.service
