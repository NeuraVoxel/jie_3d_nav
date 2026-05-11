#!/bin/bash
# 构建并运行 Docker 开发环境

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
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

# 检查并配置 Docker 镜像加速器
echo -e "${YELLOW}检查 Docker 镜像配置...${NC}"
DAEMON_JSON="/etc/docker/daemon.json"

if [ ! -f "$DAEMON_JSON" ]; then
    echo -e "${YELLOW}未找到 Docker 配置文件，正在创建...${NC}"
    echo -e "${BLUE}建议手动配置镜像加速器：${NC}"
    echo ""
    echo "sudo cp $SCRIPT_DIR/daemon.json /etc/docker/daemon.json"
    echo "sudo systemctl restart docker"
    echo ""
elif ! grep -q "registry-mirrors" "$DAEMON_JSON" 2>/dev/null; then
    echo -e "${YELLOW}当前 Docker 配置未启用镜像加速器${NC}"
    echo -e "${BLUE}建议手动配置：${NC}"
    echo ""
    echo "sudo cp $SCRIPT_DIR/daemon.json /etc/docker/daemon.json"
    echo "sudo systemctl restart docker"
    echo ""
fi

# 允许 X11 转发
echo -e "${YELLOW}配置 X11 转发...${NC}"
xhost +local:docker 2>/dev/null || true

# 构建镜像
echo -e "${GREEN}构建 Docker 镜像...${NC}"
echo -e "${BLUE}提示: 如果镜像拉取失败，请配置 Docker 镜像加速器${NC}"
cd "$SCRIPT_DIR"

# 使用 --no-cache 选项可以强制重新构建
NO_CACHE=""
if [ "$1" == "--no-cache" ]; then
    NO_CACHE="--no-cache"
    echo -e "${YELLOW}使用 --no-cache 重新构建...${NC}"
fi

if docker compose version &> /dev/null; then
    docker compose build $NO_CACHE
else
    docker-compose build $NO_CACHE
fi

echo -e "${GREEN}构建完成！${NC}"
echo ""
echo -e "${BLUE}使用方法:${NC}"
echo "  开发环境:    docker/run_dev.sh"
echo "  Web 测试:    docker/run_web.sh"
echo "  完整导航:    docker/run_nav.sh"
echo ""
echo -e "${BLUE}如果遇到镜像拉取问题，请:${NC}"
echo "  1. 配置 Docker 镜像加速器"
echo "  2. 或使用代理: export HTTP_PROXY=http://your-proxy:port"
echo "  3. 或手动拉取镜像: docker pull ros:humble-desktop"
