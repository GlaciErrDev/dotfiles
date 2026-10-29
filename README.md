# Dotfiles

Personal macOS development environment configuration.

## Features

- Tmux with plugins and catppuccin theme
- Zsh with a native prompt, cached completions and custom functions
- CLI tools: ripgrep, fd, bat, eza, fzf, zoxide

## Installation

```bash
git clone git@github.com:glacierrdev/dotfiles.git "${HOME}/.dotfiles"
cd "${HOME}/.dotfiles"
make setup
```

The lazygit installer preserves existing state and backs up a previous
`config.yml` as `config.yml.before-dotfiles` (numbered if necessary).
Older directory links are migrated to a directory with only `config.yml`
linked into this repo.

## Prerequisites

**macOS:** Homebrew (`/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"`)

**Linux:** `sudo apt install git curl build-essential`

## Customization

Create these files for personal overrides:

- `~/.private_aliases` - Custom aliases
- `~/.private_functions` - Custom shell functions
- `~/.additional_exports` - Additional environment variables

## Tools Included


**Shell:** Zsh, Tmux, Fzf, Zoxide

**CLI:** ripgrep, fd, eza, bat, jq, yazi

**Languages:** Python 3.14.8, Node 24.21.0, Go

**Dev Tools:** Black, Pylint, Mypy, Pyright, Flake8, StyLua, YAPF

## Updates

```bash
cd ~/.dotfiles
git pull && make setup
```
