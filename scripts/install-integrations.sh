#!/usr/bin/env bash
# Install and verify the applications referenced by the dotfiles.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
bash "$repo_root/scripts/apply-antigravity-theme.sh"

if ! command -v omp >/dev/null 2>&1; then
  curl -fsSL https://omp.sh/install | sh -s -- --binary
fi
if ! command -v opencode >/dev/null 2>&1; then
  npm install -g opencode-ai
fi
(cd "$HOME/.omp/plugins" && bun install --production)

# Homebrew installs Compose outside Docker's default plugin search paths.
mkdir -p "$HOME/.docker/cli-plugins"
compose_plugin="$HOME/.docker/cli-plugins/docker-compose"
if [ ! -e "$compose_plugin" ] && [ ! -L "$compose_plugin" ]; then
  ln -s "$(brew --prefix)/bin/docker-compose" "$compose_plugin"
fi
docker compose version

if [ "$(uname -s)" = Darwin ]; then
  /Applications/Ghostty.app/Contents/MacOS/ghostty +validate-config --config-file="$HOME/.config/ghostty/config"
  # Hammerspoon's F6 binding launches this local app. Do not replace an
  # existing user-created app.
  app="$HOME/Applications/ToggleLightDarkTheme.app"
  if [ ! -e "$app" ]; then
    mkdir -p "$HOME/Applications"
    osacompile -o "$app" -e 'on run' \
      -e 'do shell script "/bin/sh " & quoted form of (POSIX path of (path to home folder) & ".dotfiles/automator/toggle-light-dark-theme.sh")' \
      -e 'end run'
  fi
else
  ghostty +validate-config --config-file="$HOME/.config/ghostty/config"
fi

omp --version
opencode --version
