#!/bin/bash
# 运行 Web 测试环境

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 默认地图包路径
MAP_PACKAGE="${MAP_PACKAGE:-$HOME/maps/default}"

# 允许 X11 转发
xhost +local:docker 2>/dev/null || true

# 运行 Web 测试容器
cd "$SCRIPT_DIR"

if docker compose version &> /dev/null; then
    docker compose run --rm -e MAP_PACKAGE="$MAP_PACKAGE" web-test
else
    docker-compose run --rm -e MAP_PACKAGE="$MAP_PACKAGE" web-test
fi
