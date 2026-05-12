# Docker 使用指南

本目录包含 `jie_3d_nav` 项目的 Docker 开发环境配置。

## 目录结构

```
docker/
├── Dockerfile           # 开发环境镜像定义
├── docker-compose.yml   # Docker Compose 服务配置
├── build.sh             # 构建镜像脚本
├── run.sh               # 运行开发容器脚本（支持 GUI）
├── entrypoint.sh        # 容器入口点脚本
└── README.md            # 本文档
```

## 镜像说明

基于 `ros:humble` 镜像，预装以下依赖：

- **ROS 2 Humble** 核心包
- **导航相关**: nav2-bringup, octomap, rosbridge-server
- **开发库**: Eigen3, OpenCV, VTK9, Qt5, Open3D
- **Python**: NumPy, PyQt5, VTK, Open3D

## 快速开始

### 1. 构建镜像

```bash
cd docker
./build.sh
```

或手动构建：

```bash
docker compose build
```

### 2. 开发模式（带 GUI 支持）

需要 X11 转发以支持 RViz、Open3D 等 GUI 应用：

```bash
./run.sh
```

或手动运行：

```bash
# 允许 Docker 访问 X11
xhost +local:docker

# 启动容器
docker compose up -d jie-3d-nav-dev
docker compose exec jie-3d-nav-dev bash

# 退出后清理 X11 权限
xhost -local:docker
```

### 3. Web 可视化模式（无 GUI）

仅启动 Web 界面，用于浏览器访问：

```bash
docker compose up jie-3d-nav-web
```

访问地址：
- HTTP 服务: http://localhost:8000
- Rosbridge WebSocket: ws://localhost:9090

## Docker Compose 服务说明

### `jie-3d-nav-dev` - 开发容器

- **用途**: 开发调试，支持 GUI
- **特性**:
  - X11 转发（RViz、Open3D 可视化）
  - 工作空间挂载（代码实时同步）
  - 持久化 build/install/log 目录
  - Host 网络模式（ROS 2 DDS 通信）

### `jie-3d-nav-web` - Web 可视化容器

- **用途**: Web 浏览器访问
- **特性**:
  - 自动构建并启动 web_octomap.launch.py
  - 暴露端口 9090 (rosbridge) 和 8000 (HTTP)
  - 无需 X11 支持

## 工作空间挂载

容器内工作目录为 `/ros2_ws`，挂载如下：

| 容器路径 | 说明 |
|---------|------|
| `/ros2_ws/src/jie_3d_nav` | 源代码（读写） |
| `/ros2_ws/build` | 构建产物（持久化卷） |
| `/ros2_ws/install` | 安装产物（持久化卷） |
| `/ros2_ws/log` | 构建日志（持久化卷） |

## 常用操作

### 进入容器

```bash
docker compose exec jie-3d-nav-dev bash
```

### 构建项目

```bash
# 在容器内
cd /ros2_ws
source /opt/ros/humble/setup.bash
colcon build --packages-select jie_map_msgs jie_octomap octo_planner
source install/setup.bash
```

### 运行测试

```bash
# Web 测试（无硬件）
ros2 launch octo_planner web_test.launch.py

# 地图管理 GUI
ros2 launch jie_octomap map_manager.launch.py
```

### 停止容器

```bash
docker compose down
```

### 清理持久化卷

```bash
docker compose down -v
```

## 网络配置

使用 `network_mode: host` 以支持：

- ROS 2 DDS 零拷贝通信
- 多机器人场景下的组播发现
- 与宿主机 ROS 2 节点直接通信

如需隔离网络，可修改 `docker-compose.yml`：

```yaml
networks:
  ros-net:
    driver: bridge
```

## 故障排除

### GUI 无法显示

1. 确认 X11 转发已启用：
   ```bash
   xhost +local:docker
   ```

2. 检查 DISPLAY 环境变量：
   ```bash
   echo $DISPLAY
   ```

3. 在容器内测试：
   ```bash
   xeyes  # 应显示眼睛跟随鼠标的窗口
   ```

### ROS 2 节点无法通信

1. 确认使用 host 网络模式
2. 检查 ROS_DOMAIN_ID 一致性（默认为 0）
3. 检查防火墙设置：
   ```bash
   # 临时开放
   sudo ufw allow 7400:7500/udp
   ```

### 构建失败

1. 清理缓存重新构建：
   ```bash
   docker compose build --no-cache
   ```

2. 清理持久化卷：
   ```bash
   docker compose down -v
   ```

## 注意事项

- 镜像构建时跳过了 `rosdep update`（所有依赖已通过 apt 安装）
- 如需在容器内使用 rosdep，请手动执行：
  ```bash
  export ROSDISTRO_INDEX_URL=https://mirrors.tuna.tsinghua.edu.cn/rosdistro/index-v4.yaml
  rosdep update
  ```
