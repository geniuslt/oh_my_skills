---
name: oms-discovery-architecture-game
description: 承接 PRD 进行游戏客户端项目的架构设计，产出子系统模块划分、配表数据结构、资源管理策略与技术任务拆解。适用于 Unity/C#、Unreal/C++、Godot/GDScript 等游戏引擎技术栈。当用户提到游戏架构设计、子系统划分、配表设计、资源管理、对象池、事件总线，或项目中存在 .csproj/.sln/ProjectSettings/project.godot 等游戏引擎信号文件时，应当使用此 Skill。即使用户只说"帮我设计架构"，只要项目是游戏客户端项目，也应激活。
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/2_architecture/*", "*.csproj", "*.sln", "ProjectSettings/**", "project.godot", "*.uproject"]
---

# Skill: oms-discovery-architecture-game（游戏客户端架构设计）

在 PM 完成 PRD 后，由 Architect 主导游戏客户端项目的技术架构设计。产出子系统模块划分、配表数据结构、资源管理策略与技术任务拆解。

所有设计决策必须附带理由（为什么选 A 而非 B），便于团队回溯。不向纯客户端项目强加 Web 后端架构（如 SQL 建表、REST API）。

---

## 执行模式

> 本 Skill 是交互式流程。标注 `CHECKPOINT` 的地方必须暂停等待用户确认。
> 架构规范输出完毕后必须立刻停止，绝对禁止自动开始编写业务代码。

---

## 执行步骤

### Step 1: 加载产品上下文

**角色上下文（可选）**: 如果 `.agents/profiles/architect.md` 存在则读取，不存在则直接以 Architect 视角开始。

1. 完整阅读 `docs/1_prd/` 下的最新 PRD，提取：
   - 核心玩法系统与交互流程
   - 数据流向（策划配表 → 运行时状态 → 玩家存档）
   - 非功能性需求（帧率目标、内存预算、目标平台）
2. 浏览 `docs/master/TASK_BOARD.md`，了解 PM 的粗略 WBS

### Step 2: 探测技术栈与选型确认

扫描项目信号文件，识别技术底座：

| 信号文件 | 技术栈 | 进一步确认 |
|----------|--------|-----------|
| `*.csproj` + `ProjectSettings/` | Unity | 检查 URP/HDRP、Addressables、Input System |
| `*.uproject` | Unreal Engine | 检查 C++ / Blueprint 比例 |
| `project.godot` | Godot | 检查 GDScript / C# 模式 |

基于探测结果，提出**有依据的选型建议**（而非开放式提问）：

- **架构模式**: Manager 单例 vs MVC/MVP vs ECS，附理由（如"中小型卡牌游戏适合 Manager 模式，ECS 的学习成本不值得"）
- **配表方案**: ScriptableObject vs JSON/CSV，附策划编辑体验分析
- **资源管理**: Addressables vs Resources，附热更新和内存控制考量
- **通信方式**: 事件总线 vs 直接引用，附解耦需求分析

**`CHECKPOINT` — 展示技术底座探测结果和选型建议，等待用户确认。**

### Step 3: 子系统模块划分与架构设计

#### 3.1 子系统定义

每个子系统按以下格式输出：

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

**常见子系统参考：**

| 子系统 | 典型职责 | 通信方式 |
|--------|----------|----------|
| GameManager | 游戏状态机、流程控制 | 全局单例，事件广播 |
| UIManager | UI 面板生命周期、层级管理 | 消息队列 / 事件总线 |
| AudioManager | BGM、SFX 播放与混音 | 直接调用 |
| InputManager | 输入映射与分发 | 事件/委托 |
| NetworkManager | 服务器通信、协议序列化 | 回调/协程 |
| DataManager | 配表加载、运行时数据缓存 | 直接调用 |
| ResourceManager | 资源加载/卸载/缓存池 | 异步回调 |

#### 3.2 架构模式输出

根据 Step 2 选型，输出对应架构骨架：

**Manager 单例模式（最常用）：**
```
GameManager (全局入口)
  ├── UIManager — UI 面板栈管理
  ├── DataManager — 配表加载与缓存
  ├── AudioManager — 音频播放
  ├── NetworkManager — 网络通信
  └── SceneManager — 场景加载与切换

各 Manager 通过事件总线 (EventBus) 松耦合通信
```

**子系统设计原则：**
- 子系统间禁止循环依赖，通过事件总线 (EventBus) 松耦合通信
- 高频使用的对象（子弹、特效、UI 元素）必须使用对象池 (Object Pool)，避免频繁 Instantiate/Destroy
- 资源生命周期：预加载 → 使用中 → 缓存池 → 卸载，通过引用计数管理
- 配表方案必须考虑策划编辑体验（Inspector 所见即所得 / 可视化编辑器）

**`CHECKPOINT` — 展示子系统划分和架构骨架，等待用户确认。**

### Step 4: 配表数据结构与存储方案

#### 4.1 配置数据（策划填表）

根据选型方案输出配表定义：

**ScriptableObject 方案 (Unity)：**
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

**JSON / CSV 配表方案：**
```
## 配表: {table_name}.json — {用途}

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | int | 是 | 唯一 ID |
| {field} | {type} | {是/否} | {说明} |
```

#### 4.2 运行时数据（玩家存档）

| 方案 | 适用场景 | 优缺点 |
|------|----------|--------|
| PlayerPrefs | 简单设置（音量、语言） | 简单但不安全，不适合大量数据 |
| JSON 序列化 | 中等复杂度存档 | 灵活，但需自行管理文件 I/O |
| SQLite | 复杂查询需求（如背包筛选） | 查询高效，但增加依赖 |
| 云存档 | 跨设备同步 | 需要服务端支持 |

#### 4.3 场景管理策略

| 策略 | 说明 | 适用 |
|------|------|------|
| 单场景 + Additive | 主场景常驻，功能场景叠加加载 | UI 密集型游戏 |
| 场景切换 + Loading | 完全卸载旧场景，加载新场景 | 关卡制游戏 |
| 场景分区 + 流式加载 | 按区域动态加载/卸载 | 开放世界 |

**`CHECKPOINT` — 展示配表结构和存储方案，等待用户确认。**

### Step 5: 归档与任务拆解

1. **保存架构文档** → `docs/2_architecture/architecture.md` + `docs/2_architecture/data_models.md`
2. **细化 TASK_BOARD** → 补充基建任务（框架初始化、Manager 骨架、配表工具链）、精细化依赖关系、标注技术风险

增量规则：已有文件以追加/合并方式修改，禁止全盘覆盖。

### Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## Few-Shot 范例

### Do

```
Step 2: 选型建议
- 架构模式: Manager 单例（团队熟悉，中型卡牌游戏无需 ECS 的性能优势），而非 ECS（学习成本高，小团队不适合）
- 配表: ScriptableObject（策划 Inspector 直接编辑，所见即所得），而非 Excel→JSON（策划需额外工具链，编辑体验割裂）
- 资源管理: Addressables（支持热更新 + 按需加载），而非 Resources（不支持卸载、内存管理困难）

Step 3: 子系统片段
BattleManager: 战斗状态机、回合逻辑、伤害计算
  - 依赖: DataManager（读取技能配表）、AudioManager（播放音效）
  - 被依赖: UIManager（战斗 UI 绑定）
  - 事件: OnBattleEnd(BattleResult) → 通知 GameManager 流程切换
```

### Don't

```
错误: 给纯客户端游戏设计了 PostgreSQL 数据库和 REST API
原因: 纯客户端游戏应聚焦子系统划分 + 配表结构 + 资源管理

错误: 配表方案只说"用 JSON"但不讨论策划编辑体验
原因: 配表方案必须考虑策划的工作流（Inspector 编辑 vs Excel 导出 vs 自定义编辑器）
```
