#!/bin/bash
set -euo pipefail

xdg-settings set default-web-browser firefox.desktop

# Editor: most text/* types (code, config, markdown) are subtypes of
# text/plain and fall back to its default.
xdg-mime default org.neovim.nvim.desktop text/plain

# Folders ("Show in folder", xdg-open <dir>). yazi.desktop is a terminal
# app; xdg-terminal-exec picks Ghostty.
xdg-mime default yazi.desktop inode/directory
