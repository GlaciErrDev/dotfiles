#!/bin/sh
# Preserve existing Neovim files before dotbot links the managed configuration.
set -eu

config_dir="$HOME/.config/nvim"
managed_config="$(pwd -P)/nvim"

if [ -L "$config_dir" ] && [ -d "$config_dir" ] && [ "$(cd "$config_dir" && pwd -P)" = "$managed_config" ]; then
  exit 0
fi

backup() {
  path=$1
  if [ ! -e "$path" ] && [ ! -L "$path" ]; then
    return
  fi
  dest="$path.before-dotfiles"
  suffix=1
  while [ -e "$dest" ] || [ -L "$dest" ]; do
    dest="$path.before-dotfiles.$suffix"
    suffix=$((suffix + 1))
  done
  mv "$path" "$dest"
  printf 'Preserved previous Neovim files at %s\n' "$dest"
}

backup "$config_dir"
backup "${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
backup "${XDG_STATE_HOME:-$HOME/.local/state}/nvim"
backup "${XDG_CACHE_HOME:-$HOME/.cache}/nvim"
