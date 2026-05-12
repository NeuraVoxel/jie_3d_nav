#!/bin/bash
# Docker run helper script for jie_3d_nav

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Allow X11 forwarding
xhost +local:docker 2>/dev/null || true

# Build image
echo "Building Docker image..."
docker compose -f "${SCRIPT_DIR}/docker-compose.yml" build

# Run container
echo "Starting container..."
docker compose -f "${SCRIPT_DIR}/docker-compose.yml" run --rm jie-3d-nav-dev

# Cleanup X11
xhost -local:docker 2>/dev/null || true
