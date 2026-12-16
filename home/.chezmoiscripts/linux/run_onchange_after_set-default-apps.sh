#!/bin/bash
set -euo pipefail

xdg-settings set default-web-browser firefox.desktop

# Most text/* types (code, config, markdown) are subtypes of
# text/plain and fall back to its default.
xdg-mime default org.neovim.nvim.desktop text/plain

xdg-mime default yazi.desktop inode/directory
