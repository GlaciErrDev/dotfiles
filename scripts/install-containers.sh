#!/usr/bin/env bash
# Start and verify the platform's Docker-compatible container engine.
set -euo pipefail

case "$(uname -s)" in
  Darwin)
    kiri="$HOME/.kiri/bin/kiri"
    if [ ! -x "$kiri" ]; then
      kiri=/Applications/Kiri.app/Contents/MacOS/kiri
    fi
    if [ ! -x "$kiri" ]; then
      echo 'error: install Kiri before setting up the container engine' >&2
      exit 1
    fi
    kiri_socket="${KIRI_SOCKET:-$HOME/.kiri/run/docker.sock}"
    agent="$HOME/Library/LaunchAgents/dev.kiri.daemon.plist"
    if ! env -u DOCKER_HOST -u DOCKER_CONTEXT docker context inspect kiri >/dev/null 2>&1; then
      env -u DOCKER_HOST -u DOCKER_CONTEXT docker context create kiri \
        --docker "host=unix://$kiri_socket" >/dev/null
    fi
    context_host=$(env -u DOCKER_HOST -u DOCKER_CONTEXT docker context inspect kiri \
      --format '{{.Endpoints.docker.Host}}')
    if [ "$context_host" != "unix://$kiri_socket" ]; then
      echo "error: the existing kiri Docker context points to $context_host, not unix://$kiri_socket" >&2
      exit 1
    fi
    if ! "$kiri" info >/dev/null 2>&1; then
      if [ -f "$agent" ]; then
        domain="gui/$(id -u)"
        launchctl kickstart "$domain/dev.kiri.daemon" >/dev/null 2>&1 ||
          launchctl bootstrap "$domain" "$agent"
      else
        env -u DOCKER_HOST -u DOCKER_CONTEXT "$kiri" setup --no-domains
      fi
      # launchd can return before the daemon has created its socket.
      for attempt in {1..50}; do
        "$kiri" info >/dev/null 2>&1 && break
        sleep 0.2
      done
    fi
    "$kiri" info >/dev/null

    env -u DOCKER_HOST -u DOCKER_CONTEXT docker context use kiri >/dev/null

    # Context-unaware clients use the system socket. Kiri leaves other engines' sockets alone.
    if [ "$(readlink /var/run/docker.sock 2>/dev/null || :)" != "$kiri_socket" ]; then
      env -u DOCKER_HOST -u DOCKER_CONTEXT "$kiri" setup --docker-socket
    fi
    if [ "$(readlink /var/run/docker.sock 2>/dev/null || :)" != "$kiri_socket" ]; then
      echo "error: /var/run/docker.sock does not point to Kiri; release the existing socket and rerun setup" >&2
      exit 1
    fi
    env -u DOCKER_HOST -u DOCKER_CONTEXT docker --host unix:///var/run/docker.sock \
      version --format '{{.Server.Version}}' >/dev/null
    docker version --format '{{.Server.Version}}'
    ;;
  Linux)
    export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"
    systemctl --user enable --now podman.socket
    export DOCKER_HOST="${DOCKER_HOST:-unix://$XDG_RUNTIME_DIR/podman/podman.sock}"
    podman info >/dev/null
    docker version --format '{{.Server.Version}}'
    ;;
  *)
    echo "error: unsupported container host: $(uname -s)" >&2
    exit 1
    ;;
esac
