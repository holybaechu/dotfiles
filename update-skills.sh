#!/usr/bin/env bash
# Usage: ./update-skills.sh   (moves the pins in home/.chezmoidata/skills.toml)
set -euo pipefail
cd "$(dirname "$0")"

data=home/.chezmoidata/skills.toml
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

entries=$(chezmoi --source "$PWD" data --format json |
  jq -r '.skillRepos[] | [.repo, .ref, .sha256, .tagPrefix // ""] | @tsv')

fail=0
changed=0
while IFS=$'\t' read -r repo ref sha prefix; do
  url=https://github.com/$repo
  if [[ -n $prefix ]]; then
    new=$(git ls-remote --tags --refs "$url" | sed 's|.*refs/tags/||' |
      grep -E "^${prefix}[0-9.]+$" | sort -V | tail -n 1) || new=
  else
    new=$(git ls-remote "$url" HEAD | cut -f1) || new=
  fi
  [[ -n $new ]] || { echo "FAIL: $repo: no newest ref" >&2; fail=1; continue; }
  [[ $new != "$ref" ]] || continue

  curl -fsSL -o "$tmp/skill.tar.gz" "$url/archive/$new.tar.gz" ||
    { echo "FAIL: $repo: download of $new" >&2; fail=1; continue; }
  new_sha=$(sha256sum "$tmp/skill.tar.gz" | cut -d' ' -f1)
  sed -i -e "s|\"$ref\"|\"$new\"|" -e "s|\"$sha\"|\"$new_sha\"|" "$data"
  echo "$repo: $url/compare/$ref...$new"
  changed=1
done <<<"$entries"

if ((changed)); then
  echo "Review what your agents will read, then run: chezmoi apply"
fi
exit $fail
