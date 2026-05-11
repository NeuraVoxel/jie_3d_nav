#!/bin/bash
# 运行开发环境容器

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 允许 X11 转发
xhost +local:docker 2>/dev/null || true

# 运行开发容器
cd "$SCRIPT_DIR"

if docker compose version &> /dev/null; then
    docker compose run --rm dev
else
    docker-compose run --rm dev
fi
