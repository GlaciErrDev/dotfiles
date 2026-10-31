#!/usr/bin/env bash
# Podman 6 no longer supports Intel Macs; use its supported 5.8 series.
set -euo pipefail

if command -v podman >/dev/null 2>&1; then
  exit 0
fi

tmpdir=$(mktemp -d)
trap 'rm -rf "$tmpdir"' EXIT
pkg="$tmpdir/podman.pkg"
curl -fsSL -o "$pkg" \
  https://github.com/podman-container-tools/podman/releases/download/v5.8.9/podman-installer-macos-amd64.pkg
printf '%s  %s\n' '3d600c6a1efd41445b56ed9864b9daba0765cfeae9d62604e87cf6c01b613403' "$pkg" | shasum -a 256 -c -
sudo installer -pkg "$pkg" -target /
