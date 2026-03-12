# 游戏客户端架构设计参考指南

本文件为 `oms-discovery-architecture` Skill 的参考资料，当识别到项目为游戏客户端技术栈（Unity / Unreal / Godot 等）时加载。

---

## 子系统模块划分模板

游戏架构的核心是**子系统 (Subsystem)** 的清晰划分和松耦合通信。每个子系统按以下格式描述：

```
## 子系统: {SystemName} — {职责一句话}

### 职责边界
- 负责: {列出该系统管辖的功能}
- 不负责: {明确不属于该系统的功能，避免职责模糊}

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| {MethodName} | {ReturnType} {Method}({Params}) | {用途} |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| {OnEventName} | {EventArgs} | {何时触发} |

### 依赖关系
- 依赖: {列出该系统需要调用的其他系统}
- 被依赖: {列出依赖该系统的其他系统}
```

### 常见子系统划分参考

| 子系统 | 典型职责 | 通信方式 |
|--------|----------|----------|
| GameManager | 游戏状态机、流程控制 | 全局单例，事件广播 |
| UIManager | UI 面板生命周期、层级管理 | 消息队列 / 事件总线 |
| AudioManager | BGM、SFX 播放与混音 | 直接调用 |
| InputManager | 输入映射与分发 | 事件/委托 |
| NetworkManager | 服务器通信、协议序列化 | 回调/协程 |
| DataManager | 配表加载、运行时数据缓存 | 直接调用 |
| ResourceManager | 资源加载/卸载/缓存池 | 异步回调 |

---

## 数据存储与配表方案

### 配置数据 (策划填表)

适合存储关卡配置、物品属性、技能参数等由策划维护的静态数据。

#### ScriptableObject 方案 (Unity)

```
## 配表: {ConfigName}Config — {用途}

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 1001 |
| {field} | {type} | {说明} | {示例} |

### 使用方式
- 编辑器中创建 Asset，Inspector 直接编辑
- 运行时通过 DataManager 统一访问
```

#### JSON / CSV 配表方案

```
## 配表: {table_name}.json — {用途}

结构示例:
[
  {
    "id": 1001,
    "name": "铁剑",
    "atk": 15,
    "rarity": "common"
  }
]

### 字段定义
| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 唯一 ID |
| {field} | {type} | {是/否} | {说明} |
```

### 运行时数据 (玩家存档)

适合存储玩家进度、背包物品、设置偏好等需要持久化的动态数据。

| 方案 | 适用场景 | 优缺点 |
|------|----------|--------|
| PlayerPrefs | 简单设置（音量、语言） | 简单但不安全，不适合大量数据 |
| JSON 序列化 | 中等复杂度存档 | 灵活，但需自行管理文件 I/O |
| SQLite | 复杂查询需求（如背包筛选） | 查询高效，但增加依赖 |
| 云存档 | 跨设备同步 | 需要服务端支持 |

---

## 架构模式参考

### Manager 单例模式 (最常用)

```
GameManager (全局入口)
  ├── UIManager — UI 面板栈管理
  ├── DataManager — 配表加载与缓存
  ├── AudioManager — 音频播放
  ├── NetworkManager — 网络通信
  └── SceneManager — 场景加载与切换

各 Manager 通过事件总线 (EventBus) 松耦合通信
```

适用场景：中小型项目，团队对 Manager 模式熟悉。
注意点：避免 Manager 之间形成循环依赖，通过事件总线解耦。

### MVC / MVP 模式

```
Model (数据层)
  ├── PlayerData — 玩家运行时数据
  └── ConfigData — 配表静态数据

View (表现层)
  ├── UIView — UI 界面
  └── SceneView — 场景表现

Controller / Presenter (逻辑层)
  ├── BattleController — 战斗逻辑
  └── InventoryPresenter — 背包逻辑
```

适用场景：中大型项目，需要清晰的数据/表现分离。

### ECS 模式 (Unity DOTS)

```
Entity: 纯 ID，无逻辑
Component: 纯数据（struct），无方法
System: 纯逻辑，批量处理同类 Component

示例:
  Entity: Enemy_001
  Components: Position, Health, MoveSpeed, AITarget
  Systems: MovementSystem, DamageSystem, AISystem
```

适用场景：大量同类实体的高性能处理（如弹幕、RTS 单位）。

---

## 场景管理参考

### 场景切换策略

| 策略 | 说明 | 适用 |
|------|------|------|
| 单场景 + Additive | 主场景常驻，功能场景叠加加载 | UI 密集型游戏 |
| 场景切换 + Loading | 完全卸载旧场景，加载新场景 | 关卡制游戏 |
| 场景分区 + 流式加载 | 按区域动态加载/卸载 | 开放世界 |

### 资源生命周期

```
预加载 (Preload) → 使用中 (Active) → 缓存池 (Pool) → 卸载 (Unload)

原则:
- 高频使用的资源放入对象池 (Object Pool)，避免频繁 Instantiate/Destroy
- 低频大资源使用 Addressables 异步加载，用完释放引用计数
- 场景切换时，通过引用计数决定是否卸载
```
