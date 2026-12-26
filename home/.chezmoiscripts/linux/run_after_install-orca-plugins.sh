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

# pstack. It runs with full user access, so the fingerprint approves only the
# exact files of this version. To update, bump the tag, run the install without
# --approve, and copy the new fingerprint and contentIdentity here.
pstack_ref=v0.1.7
pstack_approval=ap1-ad4b70854c317b2519cfbfae6ab1a297
pstack_content=9fc42409aab4fb43dbfaedd8e3dcb3da7ef310690945fc6d0ebcf3a9e3cd2041
if ! grep -q "\"$pstack_content\"" <<<"$installed"; then
  orca-ide plugin install "posaune0423/pstack-orca@$pstack_ref" --approve "$pstack_approval"
fi

# The plugin leaves its skills and subagents to a button in its panel. This
# calls the same installer; the plugin updates them itself afterwards. Only
# pstack's own skills, without the other collections it bundles.
pstack_skills=(
  architect arena automate-me benchmark-checklist blast-radius bro correct
  create-formal-verification-skill create-verification-skill figure-it-out how
  in-your-own-words interrogate ketchup ketchup-video
  maintain-formal-verification-skill maintain-verification-skill no-comments
  no-prose poteto-help poteto-mode recall reflect reframe setup-pstack sharpen
  show-me-your-work statechart swarm tdd teach technical-writing
  typescript-best-practices unslop why
)
if [[ ! -e $HOME/.agents/skills/poteto-mode/.pstack-orca.json ]]; then
  root="${ORCA_USER_DATA_PATH:-$HOME/.config/orca}/plugins/posaune0423.pstack-orca/$pstack_content"
  # shellcheck disable=SC2016
  mise exec -- node --input-type=module -e '
    const [root, ...names] = process.argv.slice(1);
    const { install, packagedSkills, summarize } = await import(`${root}/orca/skills.ts`);
    const principles = packagedSkills().filter((name) => name.startsWith("principle-"));
    console.log(summarize(install({ skills: [...principles, ...names] })));
  ' "$root" "${pstack_skills[@]}"
fi
