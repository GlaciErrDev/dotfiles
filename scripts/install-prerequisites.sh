#!/usr/bin/env bash
# Install the system prerequisites needed before the dotfiles and tools.
set -euo pipefail

case "$(uname -s)" in
  Linux)
    if [ ! -r /etc/os-release ] || ! grep -q '^ID=ubuntu$' /etc/os-release; then
      echo 'error: this installer supports Ubuntu and macOS' >&2
      exit 1
    fi
    sudo apt-get update
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y \
      git make zsh curl ca-certificates unzip build-essential \
      libssl-dev zlib1g-dev libbz2-dev libreadline-dev libsqlite3-dev \
      libffi-dev liblzma-dev libncursesw5-dev xz-utils tk-dev \
      libxml2-dev libxmlsec1-dev locales python3 \
      podman docker.io docker-compose-v2 ffmpeg mpv yt-dlp default-jdk libpq-dev \
      xclip wl-clipboard
    sudo locale-gen en_US.UTF-8
    if [ "$(getent passwd "$(id -un)" | cut -d: -f7)" != "$(command -v zsh)" ]; then
      sudo chsh -s "$(command -v zsh)" "$(id -un)"
    fi
    # Google's native packages support both x86-64 and ARM64 Ubuntu.
    if ! command -v google-chrome >/dev/null 2>&1; then
      (
        arch="$(dpkg --print-architecture)"
        case "$arch" in
          amd64|arm64) ;;
          *) echo "error: Google Chrome is unavailable for $arch" >&2; exit 1 ;;
        esac
        tmpdir="$(mktemp -d)"
        trap 'rm -rf "$tmpdir"' EXIT
        chmod 755 "$tmpdir"
        curl -fsSL -o "$tmpdir/google-chrome.deb" \
          "https://dl.google.com/linux/direct/google-chrome-stable_current_${arch}.deb"
        sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "$tmpdir/google-chrome.deb"
      )
    fi
    # Older Ubuntu releases need the community-maintained Ghostty package.
    if ! apt-cache show ghostty >/dev/null 2>&1; then
      sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y software-properties-common
      sudo add-apt-repository -y ppa:mkasberg/ghostty-ubuntu
      sudo apt-get update
    fi
    sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y ghostty
    ;;
  Darwin)
    if ! xcode-select -p >/dev/null 2>&1 || ! command -v cc >/dev/null 2>&1; then
      echo 'error: install the Xcode Command Line Tools with xcode-select --install, then rerun make setup' >&2
      exit 1
    fi
    ;;
  *)
    echo 'error: this installer supports Ubuntu and macOS' >&2
    exit 1
    ;;
esac

if ! command -v brew >/dev/null 2>&1 &&
   [ ! -x /opt/homebrew/bin/brew ] &&
   [ ! -x /usr/local/bin/brew ] &&
   [ ! -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  homebrew_installer="$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  /bin/bash -c "$homebrew_installer"
fi
