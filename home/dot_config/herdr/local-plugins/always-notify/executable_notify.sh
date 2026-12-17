#!/bin/bash
set -euo pipefail

# Herdr suppresses its own popups for the active tab while the terminal has
# focus, so this hook sends them itself. The hook only gets the new status,
# so the previous one is kept per pane to tell a finish from a fresh idle
# pane. A focused finish goes working -> idle; a background one goes
# working -> done.

read -r pane status agent < <(jq -r '.data | [.pane_id, .agent_status, (.display_agent // .agent // "Agent")] | @tsv' <<<"$HERDR_PLUGIN_EVENT_JSON")

state="$HERDR_PLUGIN_STATE_DIR/${pane//[^A-Za-z0-9_-]/_}"
prev=$(cat "$state" 2>/dev/null || true)
echo "$status" >"$state"

case "$status" in
blocked) [[ $prev != blocked ]] || exit 0; message="needs input" urgency=critical ;;
idle | done) [[ $prev == working ]] || exit 0; message="finished" urgency=normal ;;
*) exit 0 ;;
esac

workspace=$(jq -r '.workspace_label // empty' <<<"${HERDR_PLUGIN_CONTEXT_JSON:-null}")
notify-send --app-name=herdr --urgency="$urgency" "$agent $message" "$workspace"
