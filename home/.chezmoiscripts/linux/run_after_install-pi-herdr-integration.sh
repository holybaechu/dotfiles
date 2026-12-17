#!/bin/bash
set -euo pipefail

# Herdr's Pi extension reports agent state to Herdr, which pi-subagents'
# Herdr metadata relies on. Runs on every apply because herdr is pinned to
# latest in mise, so the installed extension follows the current release.
# The name sorts after install-mise-tools so herdr is installed first.
mise exec -- herdr integration install pi

# Herdr hides its own popups for the focused tab, so this local plugin
# notifies for every agent finish and input request instead.
mise exec -- herdr plugin link "$HOME/.config/herdr/local-plugins/always-notify" >/dev/null
