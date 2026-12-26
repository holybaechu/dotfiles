#!/bin/bash
set -euo pipefail

# Orca offers a plugin's MCP servers to every agent it launches, and only a
# running Orca can install plugins. So this checks on every apply and skips
# when Orca is closed, instead of running once per change.
plugin="$HOME/.local/share/orca-plugins/dotfiles-mcp"
stamp="${XDG_STATE_HOME:-$HOME/.local/state}/orca-dotfiles-mcp.sha256"
hash=$(sha256sum <"$plugin/orca-plugin.json")

installed=$(orca-ide plugin list --json 2>/dev/null) || {
  echo "Orca is not running, so its MCP servers were not checked. Open it and apply again." >&2
  exit 0
}
if grep -q '"local.dotfiles-mcp"' <<<"$installed" && [[ $hash == "$(cat "$stamp" 2>/dev/null)" ]]; then
  exit 0
fi

# Plugins that add MCP servers need approval, by a fingerprint that Orca only
# prints when it refuses. The plugin comes from this repo, so approve it.
if ! result=$(orca-ide plugin install "$plugin" --json 2>&1); then
  fingerprint=$(grep -om1 'ap1-[A-Za-z0-9_-]*' <<<"$result" | head -n1) || {
    echo "$result" >&2
    exit 1
  }
  orca-ide plugin install "$plugin" --approve "$fingerprint"
fi
mkdir -p "$(dirname "$stamp")"
echo "$hash" >"$stamp"
