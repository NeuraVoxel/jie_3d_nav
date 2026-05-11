#!/bin/bash
set -e

# ROS 环境设置
source /opt/ros/${ROS_DISTRO}/setup.bash

# 如果工作空间存在且已编译，加载环境
if [ -f "/root/ros2_ws/install/setup.bash" ]; then
    source /root/ros2_ws/install/setup.bash
fi

# 执行传入的命令
exec "$@"
