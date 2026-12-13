#!/bin/sh
set -eu

# The runner mounts its Docker socket into container actions, which molecule
# uses to create test instances.
if [ ! -S /var/run/docker.sock ]; then
  echo "::error::Docker socket /var/run/docker.sock not found"
  exit 1
fi

cd "$GITHUB_WORKSPACE/$WORKING_DIRECTORY"

# Split ARGS on whitespace only, without glob expansion.
set -f
# shellcheck disable=SC2086
exec molecule "$COMMAND" $ARGS
