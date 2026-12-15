#!/usr/bin/env bash
# Orca `suspend`: stops the container. Its disk (checkout, git token, Podman storage) stays for resume.
set -euo pipefail
resource_id="$(jq -r '.recipeResult.userData.resourceId // empty')"
[ -n "$resource_id" ] || { echo "No resource id in lifecycle payload" >&2; exit 1; }
docker stop "$resource_id" >&2
