#!/bin/bash
set -euo pipefail

# Runs on every apply because rea is pinned to latest in mise, so the
# installed skill follows the current release. dot_pi/agent/mcp.json
# registers the server, so this only touches the skill.
mise exec -- rea setup --skill-client pi --yes >/dev/null
