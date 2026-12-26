#!/bin/bash
set -euo pipefail

# Runs on every apply because rea is pinned to latest in mise, so the
# installed skill follows the current release. Orca's dotfiles-mcp
# plugin adds the server, so this only touches the skill.
mise exec -- rea setup --skill-client claude_code --yes >/dev/null
