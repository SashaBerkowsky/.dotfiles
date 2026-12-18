#!/usr/bin/env bash
# Print the Hyprland address of the window belonging to a process.
#   find-window.sh <pid> [name...]
# The pid is often a helper process (a browser's GPU or audio process), so walk
# up its parents until one owns a window. Sandboxed apps (flatpak) don't share a
# pid tree with their window: fall back to matching the names against classes.
set -euo pipefail

pid=${1:-}
shift || true
clients=$(hyprctl clients -j)

while [ -n "$pid" ] && [ "$pid" -gt 1 ]; do
  address=$(jq -r --argjson pid "$pid" 'map(select(.pid == $pid)) | .[0].address // empty' <<<"$clients")
  [ -n "$address" ] && { echo "$address"; exit 0; }
  pid=$(awk '/^PPid:/ { print $2 }' "/proc/$pid/status" 2>/dev/null || true)
done

for key in "$@"; do
  [ -n "$key" ] || continue
  address=$(jq -r --arg key "${key,,}" '
    map(select((.class | ascii_downcase) as $c | $c != "" and ($c | contains($key) or ($key | contains($c)))))
    | .[0].address // empty' <<<"$clients")
  [ -n "$address" ] && { echo "$address"; exit 0; }
done
