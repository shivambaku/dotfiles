#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/_common.sh"

log 'Configuring services'
sudo systemctl enable docker.socket

log 'Configuring authenticated Docker access'
user="$(id -un)"
if [[ ! $user =~ ^[a-z_][a-zA-Z0-9_.-]*$ ]]; then
  printf 'Cannot safely use this account name in sudoers: %s\n' "$user" >&2
  exit 1
fi

# sudo ignores filenames containing a dot in /etc/sudoers.d.
rule=/etc/sudoers.d/with-docker
pending="$(sudo mktemp "$rule.XXXXXXXX")"
trap 'sudo rm -f "$pending"' EXIT
printf '%s ALL=(%s:docker) PASSWD: /usr/bin/env\n' "$user" "$user" | sudo tee "$pending" >/dev/null
sudo chmod 0440 "$pending"
sudo visudo -cf "$pending" >/dev/null

# Publish the validated file atomically, leaving any existing policy intact.
if sudo test -e "$rule"; then
  if ! sudo cmp -s "$pending" "$rule"; then
    printf 'Refusing to overwrite a different sudoers rule: %s\n' "$rule" >&2
    exit 1
  fi
else
  sudo ln -T "$pending" "$rule"
fi

# Check the effective policy too: a valid drop-in might not be included.
if ! sudo visudo -c || ! sudo -l -u "#$UID" -g docker -- /usr/bin/env -- "PATH=$PATH" /usr/bin/id -gn >/dev/null; then
  if sudo test "$pending" -ef "$rule"; then
    sudo rm -f "$rule"
  fi
  printf 'Could not verify sudo access for with-docker.\n' >&2
  exit 1
fi
