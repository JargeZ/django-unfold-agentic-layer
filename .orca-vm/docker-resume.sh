#!/usr/bin/env bash
# Orca `resume`: starts the stopped container and prints the recipe result again with the new SSH
# port: Docker can give `-p 127.0.0.1::22` another host port on each start. Lifecycle JSON arrives on stdin.
set -euo pipefail
payload="$(cat)"
resource_id="$(jq -r '.recipeResult.userData.resourceId // empty' <<<"$payload")"
key="$(jq -r '.recipeResult.connection.target.identityFile // empty' <<<"$payload")"
[ -n "$resource_id" ] && [ -n "$key" ] || { echo "No resource id or identity file in lifecycle payload" >&2; exit 1; }

docker start "$resource_id" >&2
port="" host_key=""
for _ in $(seq 50); do
  port="$(docker port "$resource_id" 22/tcp 2>/dev/null | head -1 | sed 's/.*://')"
  host_key="$(docker exec "$resource_id" cat /etc/ssh/ssh_host_ed25519_key.pub 2>/dev/null | cut -d' ' -f1,2)" || true
  [ -z "$port" ] || [ -z "$host_key" ] || break
  sleep 0.2
done
[ -n "$port" ] && [ -n "$host_key" ] || { echo "SSH of $resource_id did not come back after start" >&2; exit 1; }

# Host key read via trusted `docker exec`, as in docker-create.sh: replacing the port's entry is safe.
known_hosts="$HOME/.ssh/known_hosts"
mkdir -p "$HOME/.ssh" && touch "$known_hosts"
ssh-keygen -R "[127.0.0.1]:$port" -f "$known_hosts" >/dev/null 2>&1 || true
echo "[127.0.0.1]:$port $host_key" >> "$known_hosts"

ssh_opts=(-i "$key" -p "$port" -o BatchMode=yes -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes)
for i in $(seq 50); do
  ssh "${ssh_opts[@]}" dev@127.0.0.1 true 2>/dev/null && break
  [ "$i" != 50 ] || { echo "No SSH to dev@127.0.0.1:$port after start" >&2; exit 1; }
  sleep 0.2
done

jq --argjson port "$port" --arg hk "$host_key" \
  '.recipeResult | .connection.target.port = $port | .userData.hostKey = $hk' <<<"$payload"
