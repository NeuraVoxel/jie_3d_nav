# 路径规划核心算法

本文档详细说明 `jie_3d_nav` 项目中路径规划系统的核心算法实现。

## 系统架构

路径规划系统由两个核心模块组成：

1. **A\* 3D 路径规划器** (`jie_path_node`) - 全局路径规划
2. **Pure Pursuit 路径跟踪器** (`d1_controller`) - 局部路径跟踪

---

## 一、A\* 3D 路径规划算法

### 1.1 核心数据结构

```cpp
// 3D 体素网格索引
struct GridIndex {
  int x, y, z;
};

// A* 优先队列节点
struct QueueNode {
  GridIndex idx;  // 网格位置
  double f;       // f = g + h (总代价)
  double g;       // 从起点到当前的实际代价
};
```

**坐标系转换：**
- `worldToGrid(x, y, z)` - 世界坐标 → 体素索引
- `gridToWorld(idx)` - 体素索引 → 世界坐标

### 1.2 算法流程

#### 步骤 1: 起点/终点吸附

用户点击的位置可能不在可行区域，需要吸附到最近的可行单元格：

```cpp
GridIndex start_raw = worldToGrid(start_point);
GridIndex goal_raw = worldToGrid(goal_point);

// 在 snap_search_radius_cells 范围内搜索可行单元格
findNearestFreeCell(start_raw, robot_radius, snap_radius, start);
findNearestFreeCell(goal_raw, robot_radius, snap_radius, goal);
```

**搜索策略：** 从种子点向外扩展，按距离优先搜索 26 邻域。

#### 步骤 2: A\* 搜索主循环

```cpp
// 初始化
std::priority_queue<QueueNode> open_set;  // f 值最小优先
std::unordered_map<GridIndex, double> g_score;
std::unordered_map<GridIndex, GridIndex> came_from;  // 路径回溯
std::unordered_set<GridIndex> closed_set;

g_score[start] = 0.0;
open_set.push({start, euclidean(start, goal), 0.0});

// 26 方向邻域（3D 空间）
const std::vector<GridIndex> directions = make26Directions();

while (!open_set.empty() && iters < max_iterations) {
  // 取出 f 值最小的节点
  QueueNode current = open_set.top();
  open_set.pop();
  
  // 跳过已处理的节点
  if (closed_set.count(current.idx)) continue;
  closed_set.insert(current.idx);
  
  // 到达目标
  if (current.idx == goal) {
    auto path = reconstructPath(came_from, current.idx);
    publishPath(path);
    return true;
  }
  
  // 扩展 26 邻域
  for (const auto& d : directions) {
    GridIndex nbr = current.idx + d;
    
    // 可行性检查
    if (!isCellTraversable(nbr, robot_radius)) continue;
    
    // 计算代价
    double step_cost = euclidean(current.idx, nbr);
    double tentative_g = current.g + step_cost;
    
    // 添加预阻挡风险代价
    tentative_g += preblocked_costmap_weight * getPreblockedCost(nbr);
    
    // 更新最优路径
    if (!g_score.count(nbr) || tentative_g < g_score[nbr]) {
      came_from[nbr] = current.idx;
      g_score[nbr] = tentative_g;
      double f = tentative_g + euclidean(nbr, goal);  // f = g + h
      open_set.push({nbr, f, tentative_g});
    }
  }
}
```

**关键特性：**
- **启发式函数**: 欧氏距离 `h(n) = euclidean(n, goal)`
- **邻域扩展**: 26 连通（3D 空间所有相邻体素）
- **代价函数**: `g(n) = 步进代价 + 风险代价`

#### 步骤 3: 路径回溯

```cpp
std::vector<GridIndex> reconstructPath(came_from, goal) {
  std::vector<GridIndex> path;
  path.push_back(goal);
  
  GridIndex current = goal;
  while (came_from.count(current)) {
    current = came_from[current];
    path.push_back(current);
  }
  
  std::reverse(path.begin(), path.end());
  return path;
}
```

### 1.3 可行性检查

**`isCellTraversable(idx)` 检查条件：**

#### 1. 地面支撑检查

```cpp
bool hasGroundSupport(GridIndex idx) {
  if (strict_direct_ground_support) {
    // 严格模式：正下方必须有障碍物
    GridIndex below = {idx.x, idx.y, idx.z - 1};
    return isOccupiedCell(below);
  }
  
  // 宽松模式：在指定范围内有障碍物
  for (int dz = 1; dz <= support_depth_cells; dz++) {
    for (int dx = -xy_radius; dx <= xy_radius; dx++) {
      for (int dy = -xy_radius; dy <= xy_radius; dy++) {
        GridIndex below = {idx.x + dx, idx.y + dy, idx.z - dz};
        if (isOccupiedCell(below)) return true;
      }
    }
  }
  return false;
}
```

**参数说明：**
- `strict_direct_ground_support`: 严格模式（仅检查正下方）
- `ground_support_xy_radius_cells`: 横向搜索半径（默认 1）
- `ground_support_depth_cells`: 垂直搜索深度（默认 2）

#### 2. 机器人碰撞检查

```cpp
// 在 robot_radius 范围内检查碰撞
double r = octree_->getResolution();
int n = ceil(robot_radius / r);
double radius_sq = robot_radius * robot_radius;

for (int dx = -n; dx <= n; dx++) {
  for (int dy = -n; dy <= n; dy++) {
    for (int dz = 0; dz <= n; dz++) {  // 仅检查同层及以上
      double dist_sq = (dx*dx + dy*dy + dz*dz) * r*r;
      if (dist_sq > radius_sq) continue;
      
      GridIndex nearby = worldToGrid(center.x + dx*r, center.y + dy*r, center.z + dz*r);
      
      // 检查障碍物和预阻挡区域
      if (isOccupiedCell(nearby) || preblocked_cells.count(nearby))
        return false;
    }
  }
}
```

**碰撞检测范围：**
- 仅检查同高度及以上层（允许地面支撑）
- 使用机器人半径进行球形碰撞检测

### 1.4 预阻挡代价地图

预阻挡区域是用户标记的"危险区域"，算法会膨胀这些区域并添加额外代价：

```cpp
void rebuildPreblockedCostmap() {
  for (const auto& c : preblocked_cells) {
    // 在 radius_cells 范围内膨胀
    for (int dx = -radius; dx <= radius; dx++) {
      for (int dy = -radius; dy <= radius; dy++) {
        for (int dz = -radius; dz <= radius; dz++) {
          GridIndex neighbor = {c.x + dx, c.y + dy, c.z + dz};
          
          // 仅影响可行区域
          if (!traversable_cells.count(neighbor)) continue;
          if (preblocked_cells.count(neighbor)) continue;
          
          // 计算距离衰减代价
          double d = sqrt(dx*dx + dy*dy + dz*dz);
          double cost = max(0.0, (radius + 1 - d) / (radius + 1));
          
          // 保留最大代价
          preblocked_costmap[neighbor] = max(cost, preblocked_costmap[neighbor]);
        }
      }
    }
  }
}
```

**代价计算：**
- 距离越近，代价越高
- 代价范围：`[0, 1]`
- 在 A\* 中乘以 `preblocked_costmap_weight`（默认 1.5）

---

## 二、Pure Pursuit 路径跟踪算法

### 2.1 算法原理

Pure Pursuit 是一种路径跟踪算法，机器人持续追踪路径上的一个"前瞻点"。

### 2.2 核心控制循环

```cpp
void onControlTimer() {
  // 1. 获取机器人位姿
  RobotPose2D robot_pose;
  lookupRobotPose2D(robot_pose);
  
  // 2. 选择跟踪目标点
  TrackingTarget target;
  selectTrackingTarget(target);
  
  // 3. 检查是否到达最终点
  if (isFinalTrackingPointReached(target)) {
    pose_adjusting = true;
    trackFinalPose();
    return;
  }
  
  // 4. 计算控制指令
  geometry_msgs::Twist cmd_vel;
  
  // 前向速度
  cmd_vel.linear.x = clamp(target.base_x * linear_gain, -max_linear, max_linear);
  
  // 横向速度（四足机器人特有）
  if (enable_lateral_motion) {
    cmd_vel.linear.y = clamp(target.base_y * lateral_gain, -max_lateral, max_lateral);
  }
  
  // 角速度 = 航向误差 + 横向偏差修正
  double heading_error = atan2(target.base_y, target.base_x);
  cmd_vel.angular.z = heading_error * heading_gain + 
                       target.base_y * cross_track_angular_gain;
  
  publishCmd(cmd_vel);
}
```

### 2.3 跟踪目标点选择

```cpp
bool selectTrackingTarget(TrackingTarget& target) {
  RobotPose2D robot_pose;
  lookupRobotPose2D(robot_pose);
  
  // 当前目标点距离
  double target_dist = xyDistanceToPlanPoint(robot_pose, target_index);
  
  // 如果当前点已到达，切换到下一个
  if (target_dist < reached_tolerance && target_index < path.size() - 1) {
    // 找到下一个超出容忍范围的点
    for (int i = target_index + 1; i < path.size(); i++) {
      if (xyDistanceToPlanPoint(robot_pose, i) > reached_tolerance) {
        target_index = i;
        break;
      }
    }
  }
  
  // 计算目标点在机器人坐标系中的位置
  const auto& target_point = path[target_index].pose.position;
  double dx_map = target_point.x - robot_pose.x;
  double dy_map = target_point.y - robot_pose.y;
  
  // 旋转变换到机器人坐标系
  double cos_yaw = cos(robot_pose.yaw);
  double sin_yaw = sin(robot_pose.yaw);
  target.base_x = cos_yaw * dx_map + sin_yaw * dy_map;
  target.base_y = -sin_yaw * dx_map + cos_yaw * dy_map;
  
  return true;
}
```

### 2.4 最终姿态调整

到达最后一个路径点后，进行精确的位置和航向调整：

```cpp
void trackFinalPose(final_pose_base, final_pose_map) {
  // 位置控制
  cmd_vel.linear.x = final_pose_base.x * linear_gain;
  cmd_vel.linear.y = final_pose_base.y * lateral_gain;
  
  // 航向角调整
  if (align_final_yaw) {
    double goal_yaw = getYaw(final_pose_map.pose.orientation);
    double yaw_error = normalizeAngle(goal_yaw - robot_yaw);
    cmd_vel.angular.z = yaw_error * final_yaw_gain;
  }
  
  // 检查是否到达目标
  bool position_reached = hypot(final_pose_base.x, final_pose_base.y) < goal_position_tolerance;
  bool yaw_reached = abs(yaw_error) < goal_yaw_tolerance;
  
  if (position_reached && yaw_reached) {
    finishNavigationAtGoal();
  }
}
```

### 2.5 控制参数

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `linear_gain` | 1.5 | 前向速度增益 |
| `lateral_gain` | 1.5 | 横向速度增益 |
| `heading_gain` | 2.5 | 航向角速度增益 |
| `cross_track_angular_gain` | 1.0 | 横向偏差修正增益 |
| `final_yaw_gain` | 0.5 | 最终航向调整增益 |
| `max_linear_speed` | 0.60 m/s | 最大前向速度 |
| `max_lateral_speed` | 0.60 m/s | 最大横向速度 |
| `max_angular_speed` | 1.50 rad/s | 最大角速度 |
| `tracking_point_reached_xy_tolerance` | 0.20 m | 路径点到达容忍度 |
| `goal_position_tolerance` | 0.05 m | 目标位置容忍度 |
| `goal_yaw_tolerance` | 0.10 rad | 目标航向容忍度 |

---

## 三、算法特点总结

### A\* 规划器特点

| 特性 | 说明 |
|------|------|
| **维度** | 3D 体素网格 |
| **启发式** | 欧氏距离 |
| **邻域** | 26 连通 |
| **约束** | 地面支撑、碰撞检测 |
| **优化** | 预阻挡风险代价膨胀 |
| **特殊能力** | 起点/终点吸附、多层地图支持 |

### Pure Pursuit 跟踪器特点

| 特性 | 说明 |
|------|------|
| **维度** | 2D 平面跟踪 |
| **控制策略** | 增益控制 + 死区 |
| **特殊能力** | 四足横向运动、最终姿态对齐 |
| **可视化** | OpenCV 调试窗口 |

### 四足机器人适配

- **横向运动支持**: `enable_lateral_motion` 参数允许机器人横向平移
- **地面支撑检查**: 确保规划路径在可行走的表面上
- **风险规避**: 预阻挡代价地图让机器人避开危险区域

---

## 四、源码位置

- **A\* 规划器**: `octo_planner/src/jie_path_node.cpp`
- **Pure Pursuit 跟踪器**: `octo_planner/src/d1_controller.cpp`
- **配置文件**: `octo_planner/config/nav_params.yaml`