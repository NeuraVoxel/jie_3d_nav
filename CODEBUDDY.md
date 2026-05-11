# CODEBUDDY.md

This file provides guidance to CodeBuddy Code when working with code in this repository.

## Overview

This is a ROS 2 Humble 3D navigation system for quadruped robots (tested on Zhiyuan D1). It converts various map formats to OctoMap and provides 3D path planning with Web-based visualization.

## Build Commands

```bash
# From ROS 2 workspace root (e.g., ~/ros2_ws)
source /opt/ros/humble/setup.bash
colcon build --packages-select jie_map_msgs jie_octomap octo_planner
source install/setup.bash

# Clean cache if source directory was moved
colcon build --packages-select jie_map_msgs jie_octomap octo_planner --cmake-clean-cache
```

## Dependency Installation

```bash
bash install_deps_humble.sh
```

Requires: Ubuntu 22.04, ROS 2 Humble, Open3D C++ dev library, OctoMap, PyQt5/VTK for GUI.

Note: `d1_bringup` and `d1_description` are not required for basic build, but needed for full robot navigation launch.

## Package Structure

Three ROS 2 packages:

### jie_map_msgs
Custom service interfaces for map package operations:
- `SaveNavigationMapPackage.srv`
- `LoadNavigationMapPackage.srv`
- `ExportNavigationSnapshot.srv`
- `GetNavigationMapMeta.srv`

### jie_octomap
OctoMap management and visualization. Key nodes:

**C++ nodes:**
- `pcd_to_octomap_node` - Convert PCD point cloud to OctoMap
- `occupancy_grid_to_octomap_node` - Convert ROS 2D occupancy grid to 3D OctoMap
- `world_to_octomap_node` - Convert Gazebo .world/.sdf to OctoMap
- `octomap_to_occupied_markers_node` - Publish OctoMap as visualization markers
- `octomap_open3d_viewer_node` - Open3D-based 3D viewer

**Python nodes/scripts:**
- `map_package_manager` - Central node managing map save/load via jie_map_msgs services
- `map_viewer_gui` - Qt/VTK GUI for viewing and editing OctoMap voxels
- `map_save_gui` - Qt GUI for saving map packages
- `web_click_selector.py` - Web interface click handler

### octo_planner
3D path planning and control. Key nodes:

**C++ nodes:**
- `jie_path_node` - A* 3D path planner using OctoMap, publishes `/planned_path`
- `d1_controller` - Path tracking controller with pure pursuit, outputs `/cmd_vel`

## Key Launch Files

**Map import:**
```bash
ros2 launch jie_octomap import_pcd_map.launch.py          # PCD to OctoMap
ros2 launch jie_octomap import_ros_map.launch.py          # 2D occupancy grid to OctoMap
ros2 launch jie_octomap import_gazebo_world.launch.py world_name:=field.world  # Gazebo world
```

**Map management and editing:**
```bash
ros2 launch jie_octomap map_manager.launch.py             # OctoMap GUI viewer/editor
```

**Web visualization:**
```bash
ros2 launch jie_octomap web_octomap.launch.py map_package:=~/maps/map
ros2 launch octo_planner web_test.launch.py               # Web testing (no robot hardware)
```

**Full robot navigation (requires d1_bringup, d1_description, odin_ros_driver):**
```bash
ros2 launch octo_planner nav.launch.py
```

## Configuration

Main config file: `octo_planner/config/nav_params.yaml`

Required fields for navigation:
- `relocalization_bin_file` - Odin 1 relocalization map
- `map_package_dir` - Saved OctoMap package directory
- `relocalization_pcd_file` - PCD for RViz visualization (optional)

Controller params under `d1_controller.ros__parameters`: tracking gains, speed limits, goal tolerances.

## ROS Topics

**OctoMap:**
- `/octomap` - OctoMap binary message
- `/octomap_occupied_markers` - Visualization markers

**Planning:**
- `/start_point`, `/goal_point` - PointStamped for start/goal selection
- `/planned_path` - nav_msgs/Path output
- `/planned_path_marker` - Path visualization

**Control:**
- `/cmd_vel` - Velocity commands
- `/start_navigation`, `/stop_navigation` - Bool triggers

## Architecture Notes

**Map Package Format:** A saved map package directory contains OctoMap data plus optional layers: preblocked cells (user-marked obstacles), traversable cells (marked walkable), risk cost map. Managed by `map_package_manager.py`.

**Planning Algorithm:** `jie_path_node` uses A* search on 3D voxel grid with ground support checking, preblocked costmap inflation, and collision avoidance based on `robot_radius`.

**Path Tracking:** `d1_controller` implements pure pursuit with lookahead distance, supports lateral motion (strafe) for quadruped robots. Has OpenCV debug view for tracking visualization.

**Web Integration:** Uses rosbridge_websocket for browser communication. Web files in `jie_octomap/web/`. HTTP server served by `no_cache_http_server.py`.

**Frame Convention:**
- `map` frame for all map-related data
- `odin1_base_link` from Odin 1 localization module
- `base_link`/`base_footprint` from D1 robot description