#!/bin/bash
# 构建并运行 Docker 开发环境

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== jie_3d_nav Docker 环境构建 ===${NC}"

# 检查 Docker 是否安装
if ! command -v docker &> /dev/null; then
    echo -e "${RED}错误: Docker 未安装，请先安装 Docker${NC}"
    exit 1
fi

# 检查 Docker Compose 是否安装
if ! command -v docker-compose &> /dev/null && ! docker compose version &> /dev/null; then
    echo -e "${RED}错误: Docker Compose 未安装，请先安装 Docker Compose${NC}"
    exit 1
fi

# 允许 X11 转发
echo -e "${YELLOW}配置 X11 转发...${NC}"
xhost +local:docker 2>/dev/null || true

# 构建镜像
echo -e "${GREEN}构建 Docker 镜像...${NC}"
cd "$SCRIPT_DIR"

if docker compose version &> /dev/null; then
    docker compose build
else
    docker-compose build
fi

echo -e "${GREEN}构建完成！${NC}"
echo ""
echo "使用方法:"
echo "  开发环境:    docker/run_dev.sh"
echo "  Web 测试:    docker/run_web.sh"
echo "  完整导航:    docker/run_nav.sh"
