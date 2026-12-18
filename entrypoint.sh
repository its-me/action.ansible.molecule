#!/bin/sh
set -eu

# Molecule creates test instances through the engine socket mounted into the
# container: Docker's, which GitHub runners mount into container actions, or
# Podman's at the path CONTAINER_HOST points to.
docker_socket=/var/run/docker.sock
podman_socket=${CONTAINER_HOST:-unix:///run/podman/podman.sock}
podman_socket=${podman_socket#unix://}
if [ ! -S "$docker_socket" ] && [ ! -S "$podman_socket" ]; then
  echo "::error::Neither the Docker socket $docker_socket nor the Podman socket $podman_socket found"
  exit 1
fi

cd "$GITHUB_WORKSPACE/$WORKING_DIRECTORY"

# Split ARGS on whitespace only, without glob expansion.
set -f
# The image's entrypoint runs molecule, picking the engine whose socket is
# mounted for the containers driver.
# shellcheck disable=SC2086
exec /entrypoint.sh "$COMMAND" $ARGS
