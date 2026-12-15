#!/usr/bin/env bash
# Clipboard history for the quickshell Clipboard service.
#   clipboard.sh store        save the current clipboard (run by `wl-paste --watch`)
#   clipboard.sh delete <id>  forget one entry
#   clipboard.sh clear        forget everything
# Entries live in ~/.cache/qs-clipboard/<id>, newest first in index.json:
#   [{"id", "type": "text"|"image", "mime", "preview", "size", "time"}, ...]
# Copying the same thing again moves it to the top. Content that password
# managers mark as sensitive is never stored.
set -euo pipefail

dir="${XDG_CACHE_HOME:-$HOME/.cache}/qs-clipboard"
index="$dir/index.json"
max_entries=100
max_bytes=$((4 * 1024 * 1024))

umask 077
mkdir -p "$dir"
[ -s "$index" ] || echo '[]' >"$index"
exec 9>"$dir/.lock"
flock 9

# Written in place (not renamed) so quickshell's file watch keeps the same inode.
write_index() { local json; json=$(cat); printf '%s\n' "$json" >"$index"; }

store() {
  # The watcher hands us the clipboard on stdin; drain it so it never blocks,
  # then fetch the type we want explicitly.
  cat >/dev/null
  case "${CLIPBOARD_STATE:-data}" in sensitive | clear | nil) return ;; esac

  local types mime type tmp id size preview
  types=$(wl-paste --list-types 2>/dev/null) || return 0
  if grep -qxE 'text/plain(;charset=utf-8)?|UTF8_STRING|STRING|TEXT' <<<"$types"; then
    type=text mime="text/plain;charset=utf-8"
  elif mime=$(grep -m1 -E '^image/(png|jpeg|webp|gif|bmp)$' <<<"$types"); then
    type=image
  else
    return 0
  fi

  tmp=$(mktemp "$dir/.new.XXXXXX")
  trap 'rm -f "$tmp"' RETURN
  if [ "$type" = text ]; then
    wl-paste --no-newline --type text >"$tmp" 2>/dev/null || return 0
  else
    wl-paste --type "$mime" >"$tmp" 2>/dev/null || return 0
  fi
  size=$(stat -c %s "$tmp")
  [ "$size" -gt 0 ] && [ "$size" -le "$max_bytes" ] || return 0
  if [ "$type" = text ] && ! grep -q '[^[:space:]]' "$tmp"; then return 0; fi

  id=$(sha1sum "$tmp" | cut -c1-16)
  mv -f "$tmp" "$dir/$id"
  if [ "$type" = text ]; then
    preview=$(head -c 4096 "$dir/$id" | jq -Rrs 'gsub("\\s+"; " ") | ltrimstr(" ") | .[0:200]')
  else
    preview="${mime#image/}"
  fi

  jq --arg id "$id" --arg type "$type" --arg mime "$mime" --arg preview "$preview" \
    --argjson size "$size" --argjson time "$(date +%s)" --argjson max "$max_entries" '
    [{id: $id, type: $type, mime: $mime, preview: $preview, size: $size, time: $time}]
      + map(select(.id != $id)) | .[0:$max]
  ' "$index" | write_index
  prune
}

# Remove stored files that the index no longer lists.
prune() {
  local keep file
  keep=$(jq -r '.[].id' "$index")
  for file in "$dir"/*; do
    [ -f "$file" ] && [ "$file" != "$index" ] || continue
    grep -qxF "${file##*/}" <<<"$keep" || rm -f "$file"
  done
}

case "${1:-}" in
  store) store ;;
  delete)
    jq --arg id "${2:?usage: clipboard.sh delete <id>}" 'map(select(.id != $id))' "$index" | write_index
    prune
    ;;
  clear) echo '[]' | write_index; prune ;;
  *) echo "usage: ${0##*/} store | delete <id> | clear" >&2; exit 1 ;;
esac
