#!/bin/sh
# Preserve existing lazygit state when switching from a directory link to
# a link for config.yml only. Dotbot runs this before creating the link.
set -eu

config_dir="$HOME/.config/lazygit"
config_file="$config_dir/config.yml"
managed_config="$(pwd -P)/lazygit/config.yml"

mkdir -p "$HOME/.config"
if [ -L "$config_dir" ]; then
  tmp=$(mktemp -d "$HOME/.config/.lazygit.XXXXXX")
  old_link="$tmp.link"
  if ! cp -R "$config_dir/." "$tmp/"; then
    rm -rf "$tmp"
    exit 1
  fi
  if ! mv "$config_dir" "$old_link"; then
    rm -rf "$tmp"
    exit 1
  fi
  if ! mv "$tmp" "$config_dir"; then
    mv "$old_link" "$config_dir" || echo "Restore the lazygit link from $old_link" >&2
    rm -rf "$tmp"
    exit 1
  fi
  rm "$old_link"
fi

mkdir -p "$config_dir"
if [ -L "$config_file" ] && [ "$(readlink "$config_file")" = "$managed_config" ]; then
  exit 0
fi
if [ -e "$config_file" ] || [ -L "$config_file" ]; then
  backup="$config_file.before-dotfiles"
  suffix=1
  while [ -e "$backup" ] || [ -L "$backup" ]; do
    backup="$config_file.before-dotfiles.$suffix"
    suffix=$((suffix + 1))
  done
  mv "$config_file" "$backup"
  printf 'Preserved previous lazygit config at %s\n' "$backup"
fi
