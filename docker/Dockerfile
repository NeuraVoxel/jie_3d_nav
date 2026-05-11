# ROS 2 Humble + jie_3d_nav 开发环境
# 基于 Ubuntu 22.04 + ROS 2 Humble 官方镜像
# 
# 如果国内镜像源不可用，请使用以下方法之一：
# 1. 配置Docker镜像加速器（推荐）
# 2. 使用代理
# 3. 使用其他可用的镜像源

# 尝试多个镜像源
# 官方源: ros:humble-desktop-full
# 阿里云: registry.cn-hangzhou.aliyuncs.com/ros/ros:humble-desktop-full
# 腾讯云: ccr.ccs.tencentyun.com/ros/ros:humble-desktop-full

FROM ros:humble-desktop

LABEL maintainer="zhangwanjie@126.com"
LABEL description="jie_3d_nav 3D Navigation System Development Environment"

# 设置环境变量
ENV DEBIAN_FRONTEND=noninteractive
ENV ROS_DISTRO=humble
ENV LANG=C.UTF-8
ENV LC_ALL=C.UTF-8

# 设置工作目录
WORKDIR /root/ros2_ws

# 更新并安装基础工具
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    cmake \
    git \
    curl \
    wget \
    gnupg \
    lsb-release \
    software-properties-common \
    ca-certificates \
    && rm -rf /var/lib/apt/lists/*

# 安装 ROS 2 开发工具
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    python3-pip \
    && rm -rf /var/lib/apt/lists/*

# 安装项目依赖 - ROS 包
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-${ROS_DISTRO}-ament-cmake \
    ros-${ROS_DISTRO}-ament-cmake-python \
    ros-${ROS_DISTRO}-builtin-interfaces \
    ros-${ROS_DISTRO}-geometry-msgs \
    ros-${ROS_DISTRO}-nav-msgs \
    ros-${ROS_DISTRO}-nav2-bringup \
    ros-${ROS_DISTRO}-nav2-lifecycle-manager \
    ros-${ROS_DISTRO}-nav2-map-server \
    ros-${ROS_DISTRO}-octomap \
    ros-${ROS_DISTRO}-octomap-msgs \
    ros-${ROS_DISTRO}-robot-state-publisher \
    ros-${ROS_DISTRO}-rosbridge-server \
    ros-${ROS_DISTRO}-rosidl-default-generators \
    ros-${ROS_DISTRO}-rosidl-default-runtime \
    ros-${ROS_DISTRO}-rviz2 \
    ros-${ROS_DISTRO}-sensor-msgs \
    ros-${ROS_DISTRO}-std-msgs \
    ros-${ROS_DISTRO}-tf2 \
    ros-${ROS_DISTRO}-tf2-geometry-msgs \
    ros-${ROS_DISTRO}-tf2-msgs \
    ros-${ROS_DISTRO}-tf2-ros \
    ros-${ROS_DISTRO}-visualization-msgs \
    ros-${ROS_DISTRO}-launch \
    ros-${ROS_DISTRO}-launch-ros \
    && rm -rf /var/lib/apt/lists/*

# 安装系统库依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    libeigen3-dev \
    liboctomap-dev \
    libopencv-dev \
    libtinyxml2-dev \
    && rm -rf /var/lib/apt/lists/*

# 安装 Qt5/VTK 依赖 (用于 GUI)
RUN apt-get update && apt-get install -y --no-install-recommends \
    libqt5gui5 \
    libqt5opengl5 \
    libqt5widgets5 \
    libqt5x11extras5 \
    libvtk9-dev \
    python3-vtk9 \
    qt5-qmake \
    qtbase5-dev \
    qtbase5-dev-tools \
    && rm -rf /var/lib/apt/lists/*

# 安装 Python 依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3-numpy \
    python3-pil \
    python3-pyqt5 \
    python3-yaml \
    python3-opencv \
    python3-sensor-msgs \
    && rm -rf /var/lib/apt/lists/*

# 安装 Open3D (Python 版本)
RUN pip3 install --no-cache-dir open3d

# 尝试安装 Open3D C++ 开发库 (如果可用)
RUN apt-get update && \
    (apt-get install -y libopen3d-dev || echo "libopen3d-dev not available, will need manual install") && \
    rm -rf /var/lib/apt/lists/*

# 初始化 rosdep
RUN if [ ! -d /etc/ros/rosdep/sources.list.d ]; then \
        rosdep init || true; \
    fi && \
    rosdep update

# 设置 ROS 环境
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> /root/.bashrc

# 创建工作空间目录结构
RUN mkdir -p /root/ros2_ws/src

# 设置入口点脚本
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# 暴露端口
# 8080: Web 界面
# 9090: rosbridge websocket
# 11311: ROS Master (可选)
EXPOSE 8080 9090

ENTRYPOINT ["/entrypoint.sh"]
CMD ["bash"]
