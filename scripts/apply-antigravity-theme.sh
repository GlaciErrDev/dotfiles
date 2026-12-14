#!/usr/bin/env bash
# Apply managed theme preferences without replacing machine-specific settings.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
theme_file="$repo_root/antigravity-cli/theme.json"
settings_dir="$HOME/.gemini/antigravity-cli"
settings_file="$settings_dir/settings.json"

mkdir -p "$settings_dir"
tmp_file="$(mktemp "$settings_dir/.settings.json.XXXXXX")"
trap 'rm -f "$tmp_file"' EXIT

if [ -f "$settings_file" ]; then
  jq -s '.[0] * .[1]' "$settings_file" "$theme_file" > "$tmp_file"
else
  jq '.' "$theme_file" > "$tmp_file"
fi

mv "$tmp_file" "$settings_file"
trap - EXIT
