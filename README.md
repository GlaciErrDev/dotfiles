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
