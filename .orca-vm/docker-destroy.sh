#!/usr/bin/env bash
# Orca `destroy`: removes the container (with its Podman storage volume) and its known_hosts entry. Lifecycle JSON arrives on stdin.
set -euo pipefail
payload="$(cat)"
resource_id="$(jq -r '.recipeResult.userData.resourceId // empty' <<<"$payload")"
host_key="$(jq -r '.recipeResult.userData.hostKey // empty' <<<"$payload")"
port="$(jq -r '.recipeResult.connection.target.port // empty' <<<"$payload")"
# A create that failed or was cut off has no recipeResult: build the name the way docker-create.sh does.
instance_id="$(jq -r '.instanceId // empty' <<<"$payload")"
instance_id="${instance_id:-${ORCA_VM_INSTANCE_ID:-}}"
if [ -z "$resource_id" ] && [ -n "$instance_id" ]; then
  resource_id="$(printf 'orca-%s-%s' "${ORCA_RECIPE_ID:-docker}" "$instance_id" | tr -c 'a-zA-Z0-9_.-' '-' | cut -c1-60)"
fi
[ -n "$resource_id" ] || { echo "No resource id or instance id in lifecycle payload" >&2; exit 1; }

docker rm -fv "$resource_id" >&2  # -v: the Podman storage volume, if any

# Drop the known_hosts entry only if it still belongs to this container.
known_hosts="$HOME/.ssh/known_hosts"
if [ -n "$port" ] && [ -n "$host_key" ] && ssh-keygen -F "[127.0.0.1]:$port" -f "$known_hosts" 2>/dev/null | grep -qF "$host_key"; then
  ssh-keygen -R "[127.0.0.1]:$port" -f "$known_hosts" >/dev/null 2>&1
fi
