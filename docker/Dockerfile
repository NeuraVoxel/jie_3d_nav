# ROS 2 Humble with 3D Navigation dependencies
# Target: Ubuntu 22.04 (jammy)

FROM ros:humble

# Avoid interactive prompts
ENV DEBIAN_FRONTEND=noninteractive

# Set ROS distro
ENV ROS_DISTRO=humble

# Install base dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    git \
    curl \
    gnupg \
    lsb-release \
    software-properties-common \
    python3-colcon-common-extensions \
    python3-pip \
    python3-rosdep \
    python3-vcstool \
    # Python deps
    python3-vtk9 \
    python3-numpy \
    python3-pil \
    python3-pyqt5 \
    python3-yaml \
    # Dev libraries
    libeigen3-dev \
    liboctomap-dev \
    libopencv-dev \
    libqt5gui5 \
    libqt5opengl5 \
    libqt5widgets5 \
    libqt5x11extras5 \
    libtinyxml2-dev \
    libvtk9-dev \
    # Qt5
    qt5-qmake \
    qtbase5-dev \
    qtbase5-dev-tools \
    # ROS 2 packages
    ros-${ROS_DISTRO}-ament-cmake \
    ros-${ROS_DISTRO}-ament-cmake-python \
    ros-${ROS_DISTRO}-builtin-interfaces \
    ros-${ROS_DISTRO}-geometry-msgs \
    ros-${ROS_DISTRO}-launch \
    ros-${ROS_DISTRO}-launch-ros \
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
    # Gazebo Classic
    ros-${ROS_DISTRO}-gazebo-ros-pkgs \
    ros-${ROS_DISTRO}-gazebo-ros2-control \
    && rm -rf /var/lib/apt/lists/*

# Install Open3D (try apt first, fallback to pip)
RUN apt-get update && \
    (apt-get install -y libopen3d-dev || echo "libopen3d-dev not available via apt") && \
    rm -rf /var/lib/apt/lists/*

# Install Python Open3D (use --ignore-installed to avoid conflicts with system packages)
RUN python3 -m pip install --no-cache-dir --upgrade pip && \
    python3 -m pip install --no-cache-dir --ignore-installed open3d

# Initialize rosdep (skip update since all deps are installed via apt)
RUN if [ ! -d /etc/ros/rosdep/sources.list.d ]; then \
        rosdep init; \
    fi

# Create workspace
WORKDIR /ros2_ws

# Source ROS setup
RUN echo "source /opt/ros/${ROS_DISTRO}/setup.bash" >> ~/.bashrc

# Set entrypoint
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]

CMD ["bash"]
