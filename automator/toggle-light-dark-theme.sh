#!/bin/sh
# Toggle the light/dark theme: macOS appearance + tmux, bat, yazi.
# Target state is derived from the current macOS appearance, so re-running is a no-op.

set -u

# Hotkey/Automator invocations get a bare PATH; cover both brew prefixes.
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

# Follow symlinks to the real file, so in-place edits land in the dotfiles repo
# and never replace a dotbot-managed symlink with a plain file.
resolve() {
  p=$1
  while [ -L "$p" ]; do
    t=$(readlink "$p")
    case $t in /*) ;; *) t=$(dirname "$p")/$t ;; esac
    p=$t
  done
  printf '%s' "$p"
}

# In-place sed with no backup file; the empty '' suffix is explicit so the next
# flag (-E) is never mistaken for a backup suffix by BSD or GNU sed.
sedconf() { # sedconf <path> <script>
  f=$(resolve "$1")
  [ -f "$f" ] && sed -i '' -E -e "$2" "$f"
}

DARK=$(osascript -l JavaScript -e "Application('System Events').appearancePreferences.darkMode.get()")

if [ "$DARK" = "true" ]; then
  MODE=LIGHT NEXT_DARK=false
  TMUX_VARIANT="day"
  BAT_LINE='--theme="Catppuccin Latte"'
  YAZI_LINE='use = "catppuccin-latte"'
else
  MODE=DARK NEXT_DARK=true
  TMUX_VARIANT="night"
  BAT_LINE='--theme="Catppuccin Mocha"'
  YAZI_LINE='use = "catppuccin-mocha"'
fi

# tmux: rewrite the variant, reload if a server is running
sedconf "$HOME/.tmux.conf" \
  "s|^set -g @powerkit_theme_variant \"[^\"]*\"$|set -g @powerkit_theme_variant \"$TMUX_VARIANT\"|"
tmux source-file "$HOME/.tmux.conf" 2>/dev/null || true

# Persistent configs, picked up on next start
sedconf "$HOME/.config/bat/config" "s|^--theme=.*$|$BAT_LINE|"
sedconf "$HOME/.config/yazi/theme.toml" "s|^use = \".*\"$|$YAZI_LINE|"

# Flip the system appearance last, so the desktop and terminal themes land together
osascript -l JavaScript -e "Application('System Events').appearancePreferences.darkMode.set($NEXT_DARK)" >/dev/null 2>&1

echo "$MODE"
