# Dotfiles

Personal macOS and Ubuntu development environment configuration.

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

## Updating

```bash
cd ~/.dotfiles
git pull && make setup
```

## Gmail helper

`.gmail-auth` reauthorizes an existing `gws` Gmail client and checks filter access without displaying filters. It requires the OAuth client configuration and `npx` with Node.js 18 or newer. It uses the Gmail REST API, so Google's AI-agent MCP policy applies.
