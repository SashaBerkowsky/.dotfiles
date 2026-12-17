#!/usr/bin/env bash
# Pick a document with the GTK file chooser (themed like nautilus) and open it
# in the running sioyek. Detached so sioyek isn't blocked while the dialog is open.

(
  file=$(zenity --file-selection --title="Open document" --filename="$HOME/" \
           --file-filter="Documents | *.pdf *.epub *.djvu *.xps *.cbz *.mobi *.fb2" \
           --file-filter="All files | *")
  [ -n "$file" ] && sioyek "$file"
) >/dev/null 2>&1 &
disown
