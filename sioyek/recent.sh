#!/usr/bin/env bash
# Pick a recently opened document with walker (dmenu mode) and open it in the
# running sioyek. Detached so sioyek isn't blocked while the picker is open.

db="${XDG_DATA_HOME:-$HOME/.local/share}/Sioyek"

(
  file=$(sqlite3 -readonly "$db/shared.db" \
           "ATTACH '$db/local.db' AS l;
            SELECT h.path FROM opened_books b
            JOIN l.document_hash h ON h.hash = b.path
            ORDER BY b.last_access_time DESC;" \
         | awk '!seen[$0]++' \
         | while IFS= read -r p; do [ -f "$p" ] && printf '%s\n' "${p/#$HOME/\~}"; done \
         | walker --dmenu --placeholder "Recent documents")
  [ -n "$file" ] && sioyek "${file/#\~/$HOME}"
) >/dev/null 2>&1 &
disown
