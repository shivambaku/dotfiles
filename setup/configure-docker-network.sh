#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/_common.sh"

log 'Defaulting published Docker ports to localhost'
config=/etc/docker/daemon.json
sudo mkdir -p /etc/docker
if sudo test -L "$config" || { sudo test -e "$config" && ! sudo test -f "$config"; }; then
  printf 'Refusing to replace a symlink or non-regular file: %s\n' "$config" >&2
  exit 1
fi

pending="$(sudo mktemp "$config.XXXXXXXX")"
trap 'sudo rm -f "$pending"' EXIT

# The default bridge and new user-defined bridges (including Compose) use separate settings.
if sudo test -f "$config"; then
  sudo cat "$config"
else
  printf '{}\n'
fi | jq -es --arg ip '127.0.0.1' '
  if length != 1 or (.[0] | type) != "object" then
    error("Expected one JSON object in /etc/docker/daemon.json")
  end
  | .[0]
  | .ip = $ip
  | ."default-network-opts".bridge."com.docker.network.bridge.host_binding_ipv4" = $ip
' | sudo tee "$pending" >/dev/null

sudo dockerd --validate --config-file "$pending"
if sudo cmp -s "$config" "$pending"; then
  exit 0
fi
if sudo test -f "$config"; then
  sudo chmod --reference="$config" "$pending"
fi
sudo mv -T "$pending" "$config"
trap - EXIT

if systemctl is-active --quiet docker.service; then
  printf 'Restart Docker when safe to apply the defaults: sudo systemctl restart docker.service\n'
fi
