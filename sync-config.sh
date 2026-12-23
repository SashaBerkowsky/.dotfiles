#!/usr/bin/env bash

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONFIG_PROGRAMS=('nvim' 'kitty' 'hypr' 'swaync' 'waybar' 'quickshell' 'sioyek' 'walker' 'elephant' 'yazi')
HOME_PROGRAMS=('tmux' 'zsh')

CLEAN_MODE=false

while getopts "C" opt; do
  case "$opt" in
    C) CLEAN_MODE=true ;;
    *) echo "Usage: $0 [-C]"; exit 1 ;;
  esac
done

if [ "$CLEAN_MODE" = true ]; then
  echo "==> Cleaning dotfile symlinks..."

  for program in "${CONFIG_PROGRAMS[@]}"; do
    if [ -L "$HOME/.config/$program" ]; then
      echo "Removing symlink ~/.config/$program"
      rm "$HOME/.config/$program"
    fi
  done

  for program in "${HOME_PROGRAMS[@]}"; do
    echo "Unstowing $program from ~/"
    stow --dir="$DOTFILES_DIR" --target="$HOME" -D "$program"
  done

  echo "Clean complete!"
  exit 0
fi

echo "==> Syncing dotfile symlinks..."
mkdir -p "$HOME/.config"

for program in "${CONFIG_PROGRAMS[@]}"; do
  # If a real directory from an older stow run exists, unstow and remove it first
  if [ -d "$HOME/.config/$program" ] && [ ! -L "$HOME/.config/$program" ]; then
    stow --dir="$DOTFILES_DIR" --target="$HOME/.config/$program" -D "$program" 2>/dev/null || true
    rmdir "$HOME/.config/$program"
  fi

  echo "Linking $program -> ~/.config/$program"
  ln -sfn "$DOTFILES_DIR/$program" "$HOME/.config/$program"
done

for program in "${HOME_PROGRAMS[@]}"; do
  echo "Restowing $program -> ~/"
  stow --dir="$DOTFILES_DIR" --target="$HOME" -R "$program"
done

echo "Sync complete!"
