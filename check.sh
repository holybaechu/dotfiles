#!/usr/bin/env bash
# Usage: ./check.sh [render-dir]   (render-dir is kept for before/after diffs)
set -euo pipefail
cd "$(dirname "$0")"

out=${1:-$(mktemp -d)}
rm -rf "$out" && mkdir -p "$out"
chezmoi --source "$PWD" archive --format tar 2>/dev/null | tar -x -C "$out"

fail=0
run() { if ! "$@"; then echo "FAIL: $*" >&2; fail=1; fi; }

scripts=$(find "$out/.chezmoiscripts" -type f)
echo "shell scripts: $(wc -w <<<"$scripts")"
for f in $scripts "$out/.local/bin/wine" "$out/.local/bin/spotify" "$out/.local/bin/rhythm" "$out/.local/bin/freefall-toggle" "$out/.local/bin/noctalia" "$out/.local/bin/lid-close"; do
  run bash -n "$f"
  run mise exec aqua:koalaman/shellcheck -- shellcheck -S warning "$f"
done

fish_files=$(find "$out/.config/fish" -name '*.fish')
echo "fish files: $(wc -w <<<"$fish_files")"
for f in $fish_files; do run fish -n "$f"; done

run niri validate -c "$out/.config/niri/config.kdl"
nvim_err=$(XDG_CONFIG_HOME="$out/.config" nvim --headless +qa 2>&1)
[[ -z $nvim_err ]] || { echo "FAIL: nvim startup: $nvim_err" >&2; fail=1; }

# chezmoi runs before-scripts in name order; these must precede the install.
for s in add-cachyos-repos.sh configure-cachyos-kernel.sh enable-multilib.sh; do
  [[ -e "$out/.chezmoiscripts/linux/$s" && "$s" < install-packages.sh ]] ||
    { echo "FAIL: $s must exist and sort before install-packages.sh" >&2; fail=1; }
done

echo "rendered: $out"
exit $fail
