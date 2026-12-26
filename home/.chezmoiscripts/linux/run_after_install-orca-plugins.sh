#!/bin/bash
set -euo pipefail

# Only a running Orca can install plugins. So this checks on every apply and
# skips when Orca is closed, instead of running once per change.
installed=$(orca-ide plugin list --json 2>/dev/null) || {
  echo "Orca is not running, so its plugins were not checked. Open it and apply again." >&2
  exit 0
}

# Exa and rea. Orca offers a plugin's MCP servers to every agent it launches.
plugin="$HOME/.local/share/orca-plugins/dotfiles-mcp"
stamp="${XDG_STATE_HOME:-$HOME/.local/state}/orca-dotfiles-mcp.sha256"
hash=$(sha256sum <"$plugin/orca-plugin.json")
if ! grep -q '"local.dotfiles-mcp"' <<<"$installed" || [[ $hash != "$(cat "$stamp" 2>/dev/null)" ]]; then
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
fi

# pstack now comes from install-pstack.sh, so remove the Orca plugin it
# replaces. Its own uninstaller goes first, while its code is still there. It
# keeps any skill that was edited.
if grep -q '"posaune0423.pstack-orca"' <<<"$installed"; then
  root="${ORCA_USER_DATA_PATH:-$HOME/.config/orca}/plugins/posaune0423.pstack-orca"
  skills="$root/$(cat "$root/current" 2>/dev/null || true)/orca/skills.ts"
  if [[ -e $skills ]]; then
    # shellcheck disable=SC2016
    mise exec -- node --input-type=module -e '
      const { summarize, uninstall } = await import(process.argv[1]);
      console.log(summarize(uninstall()));
    ' "$skills"
  fi
  # It does not track the links to its skills in ~/.claude/skills, so they are
  # broken now.
  find "$HOME/.claude/skills" -lname "$HOME/.agents/skills/*" -xtype l -delete || true
  orca-ide plugin uninstall posaune0423.pstack-orca
fi
