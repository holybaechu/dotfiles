{{- /* Body of a modify_ script for a JSON file that other tools write to as
well. Takes "launcher" (Impeccable's path) and "filter" (jq). Prints the file
byte for byte when the filter changes nothing, so chezmoi sees no difference
and does not ask. */ -}}
#!/bin/bash
set -euo pipefail

launcher={{ .launcher | quote }}

current=$(mktemp)
trap 'rm -f "$current"' EXIT
cat >"$current"
[[ -s $current ]] || echo '{}' >"$current"

# put replaces Impeccable's hook where it stands, or appends it if missing.
merged=$(jq --arg command "[ ! -f '$launcher' ] || '$launcher' hook" '
  def put($event; $entry; $timeout; $status):
    ($entry + {hooks: [{type: "command", command: $command, timeout: $timeout, statusMessage: $status}]}) as $new
    | (.hooks[$event] // []) as $old
    | ([$old[] | any(.hooks[]?; .command // "" | contains("skills/impeccable/scripts/impeccable"))]) as $ours
    | .hooks[$event] = if any($ours[]; .) then
        [range($old | length) as $i
         | if $ours[$i] | not then $old[$i] elif $i == ($ours | index(true)) then $new else empty end]
      else $old + [$new] end;
{{ .filter | trim | indent 2 }}
' "$current")

if jq -e --argjson merged "$merged" '. == $merged' "$current" >/dev/null; then
  cat "$current"
else
  printf '%s\n' "$merged"
fi
