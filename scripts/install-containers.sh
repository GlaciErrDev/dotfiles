#!/usr/bin/env bash
# Start and verify the Podman engine used by the Docker-compatible aliases.
set -euo pipefail

case "$(uname -s)" in
  Darwin)
    # Preserve any existing machine. A fresh installation needs the default
    # Podman VM before the configured Docker-compatible socket can work.
    if ! podman info >/dev/null 2>&1; then
      if [ "$(podman machine info --format '{{.Host.VMType}}')" = libkrun ] &&
         ! command -v krunkit >/dev/null 2>&1; then
        echo 'error: the configured libkrun Podman provider requires krunkit (brew install libkrun/krun/krunkit), or select a different provider' >&2
        exit 1
      fi
      if podman machine inspect >/dev/null 2>&1; then
        podman machine start
      elif [ -z "$(podman machine list --format '{{.Name}}')" ]; then
        podman machine init --now
      else
        echo 'error: start the existing Podman machine and rerun make setup' >&2
        exit 1
      fi
    fi
    if [ -z "${DOCKER_HOST:-}" ]; then
      socket=$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}')
      export DOCKER_HOST="unix://$socket"
    fi
    ;;
  Linux)
    export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"
    systemctl --user enable --now podman.socket
    export DOCKER_HOST="${DOCKER_HOST:-unix://$XDG_RUNTIME_DIR/podman/podman.sock}"
    ;;
esac

podman info >/dev/null
docker version --format '{{.Server.Version}}'
