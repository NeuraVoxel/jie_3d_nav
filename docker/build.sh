#!/bin/bash
# Build Docker image for jie_3d_nav

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Building Docker image..."
docker compose -f "${SCRIPT_DIR}/docker-compose.yml" build

echo ""
echo "Build complete. Run with:"
echo "  cd ${SCRIPT_DIR}"
echo "  docker compose up -d jie-3d-nav-dev"
echo "  docker compose exec jie-3d-nav-dev bash"
echo ""
echo "Or for web visualization:"
echo "  docker compose up jie-3d-nav-web"
