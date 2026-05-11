# jie_3d_nav Docker 环境

本目录包含 jie_3d_nav 项目的 Docker 运行环境配置。

## 环境要求

- Docker 20.10+
- Docker Compose 2.0+
- X11 图形环境 (用于 GUI 应用)

## 快速开始

### 0. 配置 Docker 镜像加速器（国内用户必做）

如果在国内遇到镜像拉取失败，需要配置镜像加速器：

```bash
# 方法1: 使用提供的配置文件
sudo cp docker/daemon.json /etc/docker/daemon.json
sudo systemctl restart docker

# 方法2: 手动编辑
sudo vim /etc/docker/daemon.json
```

配置内容示例（已包含在 `docker/daemon.json`）：
```json
{
  "registry-mirrors": [
    "https://docker.m.daocloud.io",
    "https://docker.rainbond.cc",
    "https://dockerhub.icu"
  ]
}
```

配置后重启 Docker：
```bash
sudo systemctl restart docker
```

### 1. 构建 Docker 镜像

```bash
cd docker
chmod +x *.sh
./build.sh
```

### 2. 运行开发环境

```bash
./run_dev.sh
```

进入容器后：

```bash
# 编译项目
source /opt/ros/humble/setup.bash
cd /root/ros2_ws
colcon build --packages-select jie_map_msgs jie_octomap octo_planner

# 加载环境
source install/setup.bash

# 运行测试
ros2 launch octo_planner web_test.launch.py
```

### 3. 运行 Web 测试环境

```bash
# 指定地图包路径
export MAP_PACKAGE=~/maps/your_map
./run_web.sh
```

浏览器访问: `http://localhost:8080`

## 服务说明

| 服务 | 用途 | 端口 |
|------|------|------|
| dev | 开发编译环境 | host 模式 |
| web-test | Web 界面测试 | 8080, 9090 |
| nav | 完整导航环境 | host 模式 |

## 挂载目录

- 项目源码: `..` -> `/root/ros2_ws/src/jie_3d_nav`
- X11 套接字: `/tmp/.X11-unix`

## 常见问题

### X11 转发不工作

```bash
xhost +local:docker
```

### Open3D C++ 库找不到

如果系统没有 `libopen3d-dev` 包，需要手动安装：

```bash
# 方法1: 从源码编译 Open3D
git clone https://github.com/isl-org/Open3D.git
cd Open3D
mkdir build && cd build
cmake -DCMAKE_INSTALL_PREFIX=/usr/local ..
make -j$(nproc)
sudo make install

# 方法2: 使用预编译包
# 参考: http://www.open3d.org/docs/release/compilation.html
```

### 权限问题

```bash
# 将当前用户添加到 docker 组
sudo usermod -aG docker $USER
# 重新登录
```

## 自定义配置

### 修改 ROS_DOMAIN_ID

编辑 `docker-compose.yml`:

```yaml
environment:
  - ROS_DOMAIN_ID=42  # 修改为你的域 ID
```

### 添加设备挂载

编辑 `docker-compose.yml` 添加设备：

```yaml
devices:
  - /dev/ttyUSB0:/dev/ttyUSB0
  - /dev/video0:/dev/video0
```

## 目录结构

```
docker/
├── Dockerfile          # 镜像定义
├── docker-compose.yml  # 服务编排
├── entrypoint.sh       # 容器入口点
├── build.sh            # 构建脚本
├── run_dev.sh          # 开发环境启动
├── run_web.sh          # Web 测试启动
└── README.md           # 本文档
```
