# Dotfiles

Personal development environment configuration for Apple Silicon Macs running
macOS 14 or later, and Ubuntu.

## Installation

On Ubuntu, install the bootstrap tools:

```bash
sudo apt-get update
sudo apt-get install -y git make curl ca-certificates
```

On macOS, install the Command Line Tools:

```bash
xcode-select --install
```

Then clone and install:

```bash
git clone https://github.com/glacierrdev/dotfiles.git "${HOME}/.dotfiles"
cd "${HOME}/.dotfiles"
make setup
```

On macOS, setup selects the Kiri Docker context and configures
`/var/run/docker.sock` for clients that do not use contexts. macOS asks for
administrator permission to install the socket helper. If another engine owns
that socket, setup leaves it untouched and stops; release it before rerunning.
An explicit `DOCKER_HOST` or `DOCKER_CONTEXT` still takes precedence and must
point to a reachable engine. Ubuntu continues to use rootless Podman.

Homebrew setup installs llama.cpp on macOS and Ubuntu. On macOS, it also
installs Transmission, LocalSend, Search and blueutil. Splash is installed on
macOS 26.4 or later.

## Shell

Tab completion ignores ASCII letter case; Zsh's matcher does not fold
multibyte letters. Ctrl+Left and Ctrl+Right move by word. Run `exec zsh` in
an existing shell to load changes.

## LazyVim

Setup installs Neovim and the configured LazyVim plugins. Start the editor with
`nv` or `nvim`; without a file argument, it opens an empty unnamed buffer. Add
plugin overrides in `nvim/lua/plugins/` as needed. Relative line numbers,
Markdown concealment, UI animations, and LazyVim's terminal and terminal-based
lazygit shortcuts are disabled. The window bar shows the listed-buffer count,
current path, and hostname. Use `<leader>,` or `<leader>fb` to pick a buffer;
`<leader>` is Space. In terminals that report appearance changes, the Tokyo
Night Day and Night themes follow the terminal's light and dark modes. Editor,
sidebar, and floating-window backgrounds inherit the terminal's transparency.

`<leader>qq` saves modified existing files and discards unsaved new and scratch
buffers before quitting. It stops if an existing file changed on disk or a save
fails. Mason installs the configured language tools automatically.

When adopting an existing Neovim installation, setup preserves its configuration,
data, state, and cache alongside their original paths with a `.before-dotfiles`
suffix (and a number if needed).

## Antigravity CLI

Antigravity CLI follows terminal appearance: light mode uses the terminal palette,
and dark mode uses Tokyo Night. `make setup` applies only these color settings
while preserving machine-specific preferences such as trusted workspaces.

## Updating

```bash
cd ~/.dotfiles
git pull && make setup
```

## Gmail helper

`.gmail-auth` reauthorizes an existing `gws` Gmail client and checks filter access without displaying filters. It requires the OAuth client configuration and `npx` with Node.js 18 or newer. It uses the Gmail REST API, so Google's AI-agent MCP policy applies.
