#!/usr/bin/env bash
# Pick a document with walker (dmenu mode) and open it in the running sioyek.
# Detached so sioyek isn't blocked while the picker is open.

(
  file=$(fd --type f --base-directory "$HOME" \
            -e pdf -e epub -e djvu -e xps -e cbz -e mobi -e fb2 . \
         | walker --dmenu --placeholder "Open document")
  [ -n "$file" ] && sioyek "$HOME/$file"
) >/dev/null 2>&1 &
disown
