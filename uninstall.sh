#!/usr/bin/env bash
set -Eeuo pipefail
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-v7/backups"
[[ -d "$STATE" ]] || { echo "No dotfiles-v7 backups found at $STATE"; exit 1; }
latest="$(find "$STATE" -mindepth 1 -maxdepth 1 -type d -printf '%T@ %p\n' | sort -nr | head -1 | cut -d' ' -f2-)"
[[ -n "$latest" ]] || { echo "No backup snapshot found."; exit 1; }
echo "This restores the most recent pre-install backup snapshot: $latest"
read -r -p "Continue? [y/N] " answer
[[ "$answer" == [yY] ]] || exit 0
while IFS= read -r -d '' item; do
    rel="${item#"$latest"/}"
    target="/$rel"
    mkdir -p "$(dirname "$target")"
    rm -rf "$target"
    cp -a "$item" "$target"
done < <(find "$latest" -mindepth 1 -print0)
echo "Restored backed-up paths. Files that did not exist before installation are not automatically removed."
