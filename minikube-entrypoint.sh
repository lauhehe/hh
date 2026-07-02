#!/bin/bash
set -euo pipefail

if [ -S /var/run/docker.sock ]; then
  echo "Using host Docker socket at /var/run/docker.sock"
else
  echo "Warning: /var/run/docker.sock not mounted. The docker driver requires the host Docker socket."
fi

# Forward any args to the command (default runs the minikube start from Dockerfile CMD)
exec "$@"
