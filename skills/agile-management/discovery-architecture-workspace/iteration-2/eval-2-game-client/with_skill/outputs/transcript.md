# Architecture Design Transcript — 2D Roguelike Game (Unity)

> Skill: `oms-discovery-architecture-game`
> Date: 2026-03-24
> Role: Architect (loaded from `.agents/profiles/architect.md`)

---

## Step 1: 加载产品上下文

### 1.1 读取 PRD（模拟）

已完整阅读 `docs/1_prd/` 下的 PRD 文档。提取以下核心信息：

**核心玩法系统与交互流程：**

- **地牢生成系统**: 程序化生成地牢关卡，采用 BSP（Binary Space Partitioning）算法划分房间，走廊连接，每层地牢包含 8-15 个房间。支持多种房间类型：战斗房、宝箱房、商店房、Boss 房、事件房。
- **战斗系统**: 实时动作战斗，玩家通过普攻 + 技能组合输出。伤害公式: `FinalDmg = (ATK * SkillMultiplier - DEF * 0.6) * ElementBonus`。怪物 AI 分 3 类行为树：近战追击型、远程游击型、Boss 多阶段型。
- **物品与背包系统**: 装备（武器/防具/饰品）+ 消耗品 + 材料三大类。装备有品质（白/绿/蓝/紫/橙）和随机词条。背包容量上限 60 格，支持排序和筛选。
- **角色成长系统**: 经验等级（1-50）+ 天赋树（3 条路线）+ 装备强化。每次通关获得 Meta 货币用于永久升级。
- **Roguelike 核心循环**: 进入地牢 → 逐层探索 → 收集道具/装备 → 击败 Boss → 结算奖励 → 永久升级 → 再次挑战。单局时长目标 20-30 分钟。

**数据流向：**

```
策划配表（怪物属性/技能数据/物品表/地牢配置）
    ↓ 加载
运行时状态（当前地牢层/玩家血量/背包/Buff列表）
    ↓ 序列化
玩家存档（永久升级进度/解锁记录/设置偏好）
```

**非功能性需求：**

- 帧率目标: 移动端 30fps 稳定，PC 端 60fps
- 内存预算: 移动端峰值 < 512MB
- 目标平台: PC (Steam) + iOS + Android
- 热更新: 需要支持配表热更新，不要求代码热更新

### 1.2 浏览 TASK_BOARD（模拟）

已浏览 `docs/master/TASK_BOARD.md`，PM 的粗略 WBS 包含：

| 阶段 | 任务 | 状态 |
|------|------|------|
| 基础框架 | 项目初始化、架构搭建 | TODO |
| 核心玩法 | 地牢生成、战斗系统 | TODO |
| 内容系统 | 物品/装备/背包 | TODO |
| 角色成长 | 等级/天赋/强化 | TODO |
| UI/UX | 主界面/战斗HUD/背包UI | TODO |
| 打磨 | 音效/特效/手感调优 | TODO |

---

## Step 2: 探测技术栈与选型确认

### 2.1 技术底座探测结果

| 信号文件 | 探测结果 |
|----------|----------|
| `*.csproj` + `ProjectSettings/` | **Unity 2022 LTS** 确认 |
| `ProjectSettings/GraphicsSettings.asset` | **URP (Universal Render Pipeline)** — 适合 2D + 跨平台 |
| `Packages/manifest.json` | Input System (New), TextMeshPro, Addressables 已引入 |
| `ProjectSettings/ProjectSettings.asset` | Target: Standalone + iOS + Android |

**技术底座: Unity 2022 LTS + URP + C#**

### 2.2 选型建议（附理由）

#### 架构模式: Manager 单例 + 事件总线

**选择**: Manager 单例模式
**理由**: 2D Roguelike 属于中等复杂度项目，子系统数量可控（约 8-10 个）。Manager 单例模式团队学习成本低，调试直观，Unity 生态中有大量成熟实践。
**而非 ECS**: 纯 ECS（如 Unity DOTS）在 2D Roguelike 场景下性能优势不明显（实体数量不会超过数百），且 DOTS 的 API 仍在迭代中，2022 LTS 下稳定性有风险。学习成本高，不适合快速迭代。
**而非 MVC/MVP**: MVC 更适合 UI 密集型应用（如管理后台游戏），Roguelike 的核心复杂度在玩法系统而非界面层，Manager 模式更贴合。

#### 配表方案: ScriptableObject 为主 + JSON 辅助

**选择**: ScriptableObject 作为主要配表载体
**理由**: 策划可在 Unity Inspector 中所见即所得地编辑数据，支持直接拖拽引用（如技能引用特效 Prefab），类型安全（编译期检查）。Unity 原生序列化性能好。
**JSON 辅助**: 用于需要热更新的配表（如活动配置、平衡性调整），通过 Addressables 远程加载。
**而非 Excel→JSON 全方案**: 纯 JSON 工作流需要额外编辑器工具，策划体验割裂。且对于需要引用 Unity 资源（Sprite、Prefab）的配表，JSON 无法直接表达资源引用。
**而非 SQLite**: 纯客户端 Roguelike 不需要复杂查询，配表数据量小（百条级别），SQLite 引入不必要的依赖。

#### 资源管理: Addressables

**选择**: Addressables
**理由**: 支持按需加载 + 引用计数卸载，内存管理可控（满足移动端 512MB 预算）。原生支持远程更新（配表热更新需求）。支持 Label 分组，便于按地牢层预加载资源。
**而非 Resources**: Resources 文件夹下的资源全部打入包体，无法卸载，内存管理困难。不支持热更新。对于跨平台多端发布来说是致命缺陷。

#### 通信方式: 轻量事件总线

**选择**: 自研轻量 EventBus（基于 C# 泛型委托）
**理由**: 子系统间需要松耦合（如 BattleManager 广播 `OnEnemyDied`，UIManager 和 AudioManager 各自响应）。轻量事件总线实现简单（< 100 行代码），调试时可加日志追踪。
**而非直接引用**: 直接引用会导致子系统间紧耦合，改一个系统牵动多个系统，不利于并行开发。
**而非 Unity 内置 UnityEvent**: UnityEvent 依赖序列化，运行时动态注册不便，且无法传递复杂参数。
**而非重量级消息框架（如 UniRx）**: Roguelike 的事件复杂度不高，UniRx 的响应式编程范式学习成本大于收益。

---

### **CHECKPOINT 1 — 技术底座探测结果和选型建议**

> 以上是技术底座探测结果和选型建议，请确认：
> 1. 架构模式: Manager 单例 + 事件总线
> 2. 配表方案: ScriptableObject 为主 + JSON 辅助
> 3. 资源管理: Addressables
> 4. 通信方式: 轻量事件总线
>
> 如有异议请提出修改意见，确认后进入子系统划分。

**[模拟用户确认]**: 确认，继续。

---

## Step 3: 子系统模块划分与架构设计

### 3.1 架构骨架

```
GameManager (全局入口 / 游戏状态机)
  ├── EventBus — 全局事件总线（松耦合通信中枢）
  ├── DataManager — 配表加载与运行时数据缓存
  ├── ResourceManager — Addressables 资源加载/卸载/对象池
  ├── UIManager — UI 面板栈管理与层级控制
  ├── AudioManager — BGM / SFX 播放与混音
  ├── InputManager — 新输入系统映射与分发
  ├── DungeonManager — 地牢生成与关卡流程控制
  ├── BattleManager — 战斗状态机与伤害计算
  ├── InventoryManager — 背包与装备管理
  └── ProgressionManager — 角色成长与永久升级

各 Manager 通过 EventBus 松耦合通信，禁止循环依赖。
```

### 3.2 子系统定义

---

## 子系统: GameManager — 全局游戏状态机与流程控制

### 职责边界
- 负责: 游戏生命周期管理（启动→主菜单→地牢探索→战斗→结算→返回主菜单）；全局状态机切换；Manager 初始化顺序编排；暂停/恢复/退出流程
- 不负责: 具体玩法逻辑（战斗计算、地牢生成等由各子系统处理）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| CurrentState | GameState CurrentState { get; } | 当前游戏状态 |
| ChangeState | void ChangeState(GameState newState) | 切换游戏状态 |
| PauseGame | void PauseGame() | 暂停游戏 |
| ResumeGame | void ResumeGame() | 恢复游戏 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnGameStateChanged | GameState oldState, GameState newState | 状态切换完成后 |
| OnGamePaused | bool isPaused | 暂停/恢复时 |

### 依赖关系
- 依赖: 无（顶层入口）
- 被依赖: 所有子系统（通过 EventBus 监听状态变更）

---

## 子系统: EventBus — 全局事件总线

### 职责边界
- 负责: 事件注册/注销/分发；事件日志追踪（Debug 模式）
- 不负责: 业务逻辑判断；事件内容的合法性校验

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| Subscribe | void Subscribe\<T\>(Action\<T\> handler) | 注册事件监听 |
| Unsubscribe | void Unsubscribe\<T\>(Action\<T\> handler) | 注销事件监听 |
| Publish | void Publish\<T\>(T eventData) | 发布事件 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| N/A | — | EventBus 本身是通信基础设施，不对外广播业务事件 |

### 依赖关系
- 依赖: 无
- 被依赖: 所有子系统

---

## 子系统: DataManager — 配表加载与运行时数据缓存

### 职责边界
- 负责: ScriptableObject 配表的加载与缓存；JSON 配表的解析与缓存；运行时数据查询接口；配表热更新检查
- 不负责: 资源文件的加载/卸载（由 ResourceManager 处理）；玩家存档读写（由 SaveManager 处理）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| GetConfig | T GetConfig\<T\>(int id) where T : BaseConfig | 按 ID 获取配表数据 |
| GetAllConfigs | List\<T\> GetAllConfigs\<T\>() where T : BaseConfig | 获取某类型全部配表 |
| ReloadConfig | async Task ReloadConfig\<T\>() | 热更新重载指定配表 |
| IsLoaded | bool IsLoaded\<T\>() | 检查配表是否已加载 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnConfigReloaded | Type configType | 配表热更新完成后 |

### 依赖关系
- 依赖: ResourceManager（加载配表资源文件）
- 被依赖: BattleManager, DungeonManager, InventoryManager, ProgressionManager, UIManager

---

## 子系统: ResourceManager — Addressables 资源管理与对象池

### 职责边界
- 负责: Addressables 资源的异步加载/卸载；对象池（子弹、特效、怪物、拾取物）的创建/回收/预热；引用计数管理；内存监控与警告
- 不负责: 配表数据的解析（由 DataManager 处理）；具体业务对象的初始化逻辑

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| LoadAsync | async Task\<T\> LoadAsync\<T\>(string address) | 异步加载资源 |
| Release | void Release(object asset) | 释放资源引用 |
| SpawnFromPool | GameObject SpawnFromPool(string poolId, Vector3 pos) | 从对象池获取实例 |
| ReturnToPool | void ReturnToPool(string poolId, GameObject obj) | 回收到对象池 |
| PrewarmPool | async Task PrewarmPool(string poolId, int count) | 预热对象池 |
| GetMemoryUsage | long GetMemoryUsage() | 当前资源内存占用 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnMemoryWarning | long currentUsage, long threshold | 内存超过阈值时 |

### 依赖关系
- 依赖: 无
- 被依赖: DataManager, UIManager, DungeonManager, BattleManager, AudioManager

---

## 子系统: DungeonManager — 地牢生成与关卡流程控制

### 职责边界
- 负责: BSP 算法地牢地图生成；房间类型分配（战斗/宝箱/商店/Boss/事件）；走廊连接；Tilemap 渲染；当前层的关卡流程控制（房间进入→清怪→奖励→下一房间）；小地图数据提供
- 不负责: 具体战斗逻辑（由 BattleManager 处理）；物品掉落逻辑（由 InventoryManager 处理）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| GenerateFloor | async Task\<DungeonFloor\> GenerateFloor(int floorLevel) | 生成指定层地牢 |
| GetCurrentRoom | RoomData GetCurrentRoom() | 获取当前所在房间 |
| MoveToRoom | void MoveToRoom(int roomId) | 移动到指定房间 |
| GetMiniMapData | MiniMapData GetMiniMapData() | 获取小地图数据 |
| CurrentFloor | int CurrentFloor { get; } | 当前层数 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnFloorGenerated | DungeonFloor floorData | 新一层地牢生成完毕 |
| OnRoomEntered | RoomData room | 玩家进入新房间 |
| OnRoomCleared | RoomData room | 房间内敌人全部清除 |
| OnBossRoomReached | RoomData bossRoom | 到达 Boss 房 |

### 依赖关系
- 依赖: DataManager（读取地牢配表）、ResourceManager（加载 Tilemap/Prefab 资源）
- 被依赖: BattleManager（监听房间进入触发战斗）、UIManager（小地图显示）、GameManager（层通关判定）

---

## 子系统: BattleManager — 战斗状态机与伤害计算

### 职责边界
- 负责: 战斗状态机（进入战斗→战斗中→战斗结算）；伤害公式计算；Buff/Debuff 管理；怪物生成与 AI 调度；技能释放逻辑；死亡判定
- 不负责: 怪物 Prefab 的加载（由 ResourceManager 处理）；战利品掉落决定（由 InventoryManager 处理）；角色属性的永久修改（由 ProgressionManager 处理）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| StartBattle | void StartBattle(RoomData room) | 开始战斗 |
| CalculateDamage | int CalculateDamage(AttackData atk, DefenseData def) | 伤害计算 |
| ApplyBuff | void ApplyBuff(Entity target, BuffConfig buff) | 施加 Buff |
| RemoveBuff | void RemoveBuff(Entity target, int buffId) | 移除 Buff |
| IsInBattle | bool IsInBattle { get; } | 是否在战斗中 |
| GetActiveEnemies | List\<EnemyEntity\> GetActiveEnemies() | 获取存活敌人列表 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnBattleStart | RoomData room | 战斗开始 |
| OnBattleEnd | BattleResult result | 战斗结束（胜利/失败） |
| OnEnemyDied | EnemyEntity enemy | 敌人死亡 |
| OnPlayerDamaged | int damage, int currentHp | 玩家受伤 |
| OnPlayerDied | — | 玩家死亡 |
| OnBuffApplied | Entity target, BuffConfig buff | Buff 生效 |

### 依赖关系
- 依赖: DataManager（技能/怪物/Buff 配表）、ResourceManager（怪物 Prefab、特效对象池）、AudioManager（战斗音效）、InputManager（技能释放输入）
- 被依赖: UIManager（战斗 HUD 绑定）、DungeonManager（房间清除判定）、InventoryManager（战利品掉落）

---

## 子系统: InventoryManager — 背包与装备管理

### 职责边界
- 负责: 背包物品的增删改查；装备穿戴/卸下；物品使用（消耗品）；装备随机词条生成；掉落物计算（基于掉落表）；背包排序与筛选
- 不负责: 物品 UI 渲染（由 UIManager 处理）；物品配表定义（由 DataManager 提供）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| AddItem | bool AddItem(int itemId, int count) | 添加物品（返回是否成功） |
| RemoveItem | bool RemoveItem(int itemId, int count) | 移除物品 |
| EquipItem | void EquipItem(int slotIndex, int itemId) | 装备物品 |
| UnequipItem | void UnequipItem(int slotIndex) | 卸下装备 |
| UseItem | bool UseItem(int itemId) | 使用消耗品 |
| GetInventory | List\<ItemStack\> GetInventory() | 获取背包内容 |
| GetEquipment | Dictionary\<EquipSlot, ItemData\> GetEquipment() | 获取当前装备 |
| RollLoot | List\<ItemDrop\> RollLoot(int lootTableId) | 掷骰生成掉落物 |
| IsFull | bool IsFull { get; } | 背包是否已满 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnItemAdded | int itemId, int count | 物品入包 |
| OnItemRemoved | int itemId, int count | 物品移除 |
| OnEquipmentChanged | EquipSlot slot, ItemData newItem | 装备变更 |
| OnInventoryFull | — | 背包满时尝试添加物品 |

### 依赖关系
- 依赖: DataManager（物品/装备/掉落表配表）
- 被依赖: BattleManager（触发掉落）、UIManager（背包 UI）、ProgressionManager（装备属性加成）

---

## 子系统: ProgressionManager — 角色成长与永久升级

### 职责边界
- 负责: 经验值与等级计算；天赋树解锁与效果应用；装备强化；永久 Meta 升级（跨局保留）；玩家属性汇总计算（基础属性 + 装备加成 + 天赋加成 + Buff 加成）
- 不负责: 战斗中的临时 Buff（由 BattleManager 处理）；装备获取（由 InventoryManager 处理）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| AddExp | void AddExp(int amount) | 增加经验值 |
| GetPlayerStats | PlayerStats GetPlayerStats() | 获取汇总后的玩家属性 |
| UnlockTalent | bool UnlockTalent(int talentId) | 解锁天赋节点 |
| UpgradeEquipment | bool UpgradeEquipment(int itemId) | 强化装备 |
| ApplyMetaUpgrade | void ApplyMetaUpgrade(int upgradeId) | 应用永久升级 |
| PlayerLevel | int PlayerLevel { get; } | 当前等级 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnLevelUp | int newLevel | 升级 |
| OnTalentUnlocked | int talentId | 天赋解锁 |
| OnStatsChanged | PlayerStats newStats | 属性变更（任何来源） |

### 依赖关系
- 依赖: DataManager（等级表/天赋树/强化表配表）、InventoryManager（装备属性读取）
- 被依赖: BattleManager（读取玩家属性）、UIManager（属性面板）

---

## 子系统: UIManager — UI 面板栈管理与层级控制

### 职责边界
- 负责: UI 面板的打开/关闭/层级管理（面板栈）；UI 动画与过渡；HUD 生命周期管理；UI 对象池（如伤害数字飘字）
- 不负责: 具体面板的业务逻辑（各面板自行通过事件绑定数据）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| OpenPanel | async Task\<T\> OpenPanel\<T\>() where T : BasePanel | 打开 UI 面板 |
| ClosePanel | void ClosePanel\<T\>() where T : BasePanel | 关闭 UI 面板 |
| CloseAllPanels | void CloseAllPanels() | 关闭所有面板 |
| ShowHUD | void ShowHUD(string hudId) | 显示 HUD 元素 |
| HideHUD | void HideHUD(string hudId) | 隐藏 HUD 元素 |
| ShowFloatingText | void ShowFloatingText(Vector3 worldPos, string text, Color color) | 显示飘字 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnPanelOpened | Type panelType | 面板打开完成 |
| OnPanelClosed | Type panelType | 面板关闭完成 |

### 依赖关系
- 依赖: ResourceManager（加载 UI Prefab）、EventBus（监听各系统事件更新显示）
- 被依赖: 无（UI 是终端消费者，其他系统不应依赖 UI）

---

## 子系统: AudioManager — BGM / SFX 播放与混音

### 职责边界
- 负责: BGM 播放/切换/淡入淡出；SFX 播放（支持空间音频）；音量控制与混音；音频资源预加载
- 不负责: 音频文件的制作或转码

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| PlayBGM | void PlayBGM(string bgmId, float fadeTime = 1f) | 播放背景音乐 |
| StopBGM | void StopBGM(float fadeTime = 1f) | 停止背景音乐 |
| PlaySFX | void PlaySFX(string sfxId, Vector3? position = null) | 播放音效 |
| SetVolume | void SetVolume(AudioChannel channel, float volume) | 设置音量 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| 无 | — | AudioManager 是纯服务型系统，不广播事件 |

### 依赖关系
- 依赖: ResourceManager（加载音频 Clip）
- 被依赖: BattleManager（战斗音效）、DungeonManager（环境音）、UIManager（UI 音效）

---

## 子系统: InputManager — 输入映射与分发

### 职责边界
- 负责: 新输入系统 (Input System) 的 Action Map 管理；移动/攻击/技能/交互的输入事件分发；输入上下文切换（探索模式 vs 战斗模式 vs UI 模式）
- 不负责: 输入后的业务响应（由各系统自行处理）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| SwitchActionMap | void SwitchActionMap(string mapName) | 切换输入映射 |
| MoveInput | Vector2 MoveInput { get; } | 当前移动输入向量 |
| IsActionTriggered | bool IsActionTriggered(string action) | 检查动作是否触发 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnMoveInput | Vector2 direction | 移动输入持续中 |
| OnAttackPressed | — | 攻击键按下 |
| OnSkillPressed | int skillSlot | 技能键按下 |
| OnInteractPressed | — | 交互键按下 |
| OnPausePressed | — | 暂停键按下 |

### 依赖关系
- 依赖: 无
- 被依赖: BattleManager（攻击/技能输入）、PlayerController（移动输入）、UIManager（UI 交互输入）

---

## 子系统: SaveManager — 玩家存档管理

### 职责边界
- 负责: 玩家存档的序列化/反序列化（JSON）；自动存档与手动存档；存档文件 I/O；存档完整性校验
- 不负责: 运行时数据的修改（各系统自行管理状态）

### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| Save | async Task Save(string slotId) | 保存存档 |
| Load | async Task\<SaveData\> Load(string slotId) | 加载存档 |
| DeleteSave | void DeleteSave(string slotId) | 删除存档 |
| HasSave | bool HasSave(string slotId) | 检查存档是否存在 |
| GetAutoSaveData | SaveData GetAutoSaveData() | 获取自动存档 |

### 事件/信号 (向外广播)
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnSaveCompleted | string slotId | 存档完成 |
| OnLoadCompleted | SaveData data | 读档完成 |

### 依赖关系
- 依赖: ProgressionManager（读取进度数据）、InventoryManager（读取背包数据）
- 被依赖: GameManager（游戏启动时加载存档）

---

### 3.3 子系统设计原则

1. **禁止循环依赖**: 子系统间通过 EventBus 松耦合通信，数据流单向。依赖图呈有向无环图 (DAG)。
2. **对象池**: 高频创建/销毁的对象必须使用对象池 —— 怪物实体、子弹/投射物、伤害飘字、拾取物特效、Buff 图标。对象池由 ResourceManager 统一管理。
3. **资源生命周期**: 预加载（进入地牢层时）→ 使用中（引用计数 > 0）→ 缓存池（引用计数 = 0，保留一段时间）→ 卸载（超时或内存告警时释放）。
4. **配表编辑体验**: ScriptableObject 支持 Inspector 所见即所得编辑，策划无需离开 Unity 编辑器。自定义 Editor 窗口提供批量编辑和数据校验。

---

### **CHECKPOINT 2 — 子系统划分和架构骨架**

> 以上定义了 10 个子系统：GameManager, EventBus, DataManager, ResourceManager, DungeonManager, BattleManager, InventoryManager, ProgressionManager, UIManager, AudioManager, InputManager, SaveManager（共 12 个）。
>
> 请确认：
> 1. 子系统划分是否合理，有无多余或遗漏？
> 2. 各子系统的职责边界是否清晰？
> 3. 依赖关系是否有循环依赖风险？
>
> 确认后进入配表数据结构设计。

**[模拟用户确认]**: 确认，继续。

---

## Step 4: 配表数据结构与存储方案

### 4.1 配置数据（策划填表） — ScriptableObject 方案

---

## 配表: MonsterConfig — 怪物基础属性

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 1001 |
| monsterName | string | 怪物名称 | "哥布林战士" |
| hp | int | 生命值 | 150 |
| atk | int | 攻击力 | 25 |
| def | int | 防御力 | 10 |
| moveSpeed | float | 移动速度 | 3.5 |
| aiType | AIBehavior (enum) | AI 行为类型 | MeleeChase |
| sprite | Sprite | 怪物立绘 | (拖拽引用) |
| prefab | GameObject | 怪物 Prefab | (拖拽引用) |
| dropTableId | int | 掉落表 ID | 2001 |
| expReward | int | 击杀经验 | 30 |

### 使用方式
- 编辑器中 `Create > Config > MonsterConfig` 创建 Asset
- Inspector 直接编辑，Sprite/Prefab 拖拽引用
- 运行时通过 `DataManager.GetConfig<MonsterConfig>(id)` 访问

---

## 配表: SkillConfig — 技能数据

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 3001 |
| skillName | string | 技能名称 | "火球术" |
| damage Multiplier | float | 伤害倍率 | 2.5 |
| cooldown | float | 冷却时间(秒) | 5.0 |
| manaCost | int | 法力消耗 | 30 |
| element | ElementType (enum) | 元素类型 | Fire |
| range | float | 攻击范围 | 8.0 |
| aoeRadius | float | AOE 半径（0=单体） | 2.0 |
| effectPrefab | GameObject | 技能特效 Prefab | (拖拽引用) |
| icon | Sprite | 技能图标 | (拖拽引用) |
| description | string | 技能描述 | "发射一颗火球..." |

### 使用方式
- `Create > Config > SkillConfig` 创建 Asset
- 策划在 Inspector 中编辑，特效和图标直接拖拽
- 运行时通过 `DataManager.GetConfig<SkillConfig>(id)` 访问

---

## 配表: ItemConfig — 物品数据

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 4001 |
| itemName | string | 物品名称 | "精钢长剑" |
| itemType | ItemType (enum) | 物品类型 | Weapon |
| quality | Quality (enum) | 品质 | Blue |
| baseStats | StatBonus[] | 基础属性加成 | [{ATK, +15}] |
| maxStack | int | 最大堆叠数 | 1 |
| sellPrice | int | 出售价格 | 200 |
| icon | Sprite | 物品图标 | (拖拽引用) |
| description | string | 物品描述 | "一把锋利的长剑" |
| usable | bool | 是否可使用 | false |
| useEffect | string | 使用效果（消耗品） | "" |

---

## 配表: LootTableConfig — 掉落表

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 2001 |
| tableName | string | 掉落表名称 | "哥布林掉落" |
| entries | LootEntry[] | 掉落条目列表 | (见下方) |

**LootEntry 子结构：**
| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| itemId | int | 物品 ID | 4001 |
| weight | int | 权重 | 30 |
| minCount | int | 最小数量 | 1 |
| maxCount | int | 最大数量 | 3 |
| qualityOverride | Quality? | 品质覆盖（null=按物品默认） | null |

---

## 配表: DungeonFloorConfig — 地牢层配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识（即层数） | 1 |
| floorName | string | 层名称 | "废弃矿洞 1F" |
| minRooms | int | 最少房间数 | 8 |
| maxRooms | int | 最多房间数 | 12 |
| monsterPoolIds | int[] | 可出现的怪物 ID 列表 | [1001, 1002, 1003] |
| bossId | int | Boss 怪物 ID | 1101 |
| tilesetAddress | string | Tileset 资源地址 | "Tiles/Mine" |
| bgmId | string | 背景音乐 ID | "bgm_mine" |
| difficultyMultiplier | float | 难度系数 | 1.0 |

---

## 配表: TalentConfig — 天赋树配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 5001 |
| talentName | string | 天赋名称 | "强化体魄" |
| treePath | TalentPath (enum) | 天赋路线 | Warrior |
| tier | int | 天赋层级 | 1 |
| prerequisiteId | int | 前置天赋 ID（0=无） | 0 |
| effect | StatBonus | 属性加成 | {HP, +50} |
| cost | int | 天赋点消耗 | 1 |
| icon | Sprite | 天赋图标 | (拖拽引用) |
| description | string | 天赋描述 | "增加 50 点生命上限" |

---

## 配表: BuffConfig — Buff/Debuff 配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | int | 唯一标识 | 6001 |
| buffName | string | Buff 名称 | "灼烧" |
| buffType | BuffType (enum) | 增益/减益 | Debuff |
| duration | float | 持续时间(秒) | 5.0 |
| tickInterval | float | 触发间隔(秒) | 1.0 |
| effectPerTick | int | 每次触发的效果值 | -10 |
| stackable | bool | 是否可叠加 | true |
| maxStacks | int | 最大叠加层数 | 3 |
| icon | Sprite | Buff 图标 | (拖拽引用) |

---

### 4.2 运行时数据（玩家存档）

**存档方案选择: JSON 序列化**

| 方案 | 评估 | 结论 |
|------|------|------|
| PlayerPrefs | 仅适合简单设置，不安全（明文存储），不适合结构化存档 | 仅用于音量/语言等偏好 |
| **JSON 序列化** | 灵活，可读性好（Debug 友好），Unity JsonUtility 原生支持 | **主方案** |
| SQLite | 对 Roguelike 而言过重，背包查询可在内存中完成 | 不采用 |
| 云存档 | v1 为单机版，暂不需要跨设备同步 | 后期考虑 |

**存档数据结构：**

```csharp
[Serializable]
public class SaveData
{
    // 永久数据（跨局保留）
    public int metaCurrency;              // Meta 货币余额
    public List<int> unlockedMetaUpgrades; // 已解锁的永久升级
    public int highestFloorReached;        // 历史最高层数
    public int totalRuns;                  // 总通关次数

    // 局内数据（死亡时清除）
    public int currentFloor;              // 当前层数
    public int playerHp;                  // 当前血量
    public int playerMana;                // 当前法力
    public int playerLevel;              // 当前等级
    public int playerExp;                // 当前经验
    public List<InventorySlot> inventory; // 背包内容
    public Dictionary<string, int> equipment; // 已装备物品
    public List<int> unlockedTalents;     // 已解锁天赋

    // 偏好设置
    public float bgmVolume;
    public float sfxVolume;
    public string language;
}
```

**存档文件位置：** `Application.persistentDataPath + "/save_{slotId}.json"`

**安全措施：** Base64 编码 + 简单校验和（防止普通文本编辑篡改，不做强加密——单机 Roguelike 无需过度防作弊）

### 4.3 场景管理策略

**选择: 场景切换 + Loading 画面**

| 策略 | 评估 | 结论 |
|------|------|------|
| 单场景 + Additive | 适合 UI 密集型游戏，Roguelike 场景切换频率中等 | 不采用 |
| **场景切换 + Loading** | 每层地牢独立场景，进入新层时全量加载，适合关卡制游戏 | **采用** |
| 场景分区 + 流式加载 | 适合开放世界，Roguelike 单层地牢面积有限 | 不需要 |

**场景设计：**

| 场景名 | 用途 | 生命周期 |
|--------|------|----------|
| Boot | 启动初始化，Manager 实例化 | 启动后自动切换 |
| MainMenu | 主菜单 | 游戏开始/结束时加载 |
| Loading | 加载画面（过渡） | 场景切换时短暂显示 |
| Dungeon | 地牢探索（运行时程序化生成内容） | 每层地牢使用同一场景模板 |

**补充说明：** Dungeon 场景使用同一个场景文件，地牢内容通过 DungeonManager 程序化生成（Tilemap + 实体生成），避免维护大量场景文件。进入新层时清理旧内容 → Loading 画面 → 生成新内容。

### 4.4 资源管理策略

**Addressables 分组策略：**

| Group | 内容 | 加载时机 | 卸载时机 |
|-------|------|----------|----------|
| Core | Manager Prefab、全局 UI、通用 Shader | Boot 场景启动时预加载 | 永不卸载 |
| UI | 各功能面板 Prefab | 按需加载（打开面板时） | 关闭面板后延迟卸载 |
| Dungeon_Common | 通用地牢 Tileset、通用怪物 | 进入地牢时预加载 | 退出地牢时卸载 |
| Dungeon_Floor_{N} | 特定层的 Tileset、特有怪物 | 进入该层时预加载 | 离开该层时卸载 |
| Audio | BGM、SFX | 按场景预加载 | 切换场景时卸载（BGM 可跨场景保留） |
| VFX | 技能特效、Buff 特效 | 进入战斗时预加载到对象池 | 退出地牢时卸载 |
| Config_Remote | 需要热更新的 JSON 配表 | 启动时检查更新并加载 | 永不卸载 |

**对象池策略：**

| 池名称 | 对象类型 | 预热数量 | 上限 |
|--------|----------|----------|------|
| EnemyPool | 怪物实体 | 10 | 30 |
| ProjectilePool | 子弹/投射物 | 20 | 50 |
| VFXPool | 特效粒子 | 15 | 40 |
| FloatingTextPool | 伤害飘字 | 10 | 30 |
| PickupPool | 掉落拾取物 | 5 | 20 |

---

### **CHECKPOINT 3 — 配表结构和存储方案**

> 以上设计了：
> 1. 7 张核心配表（MonsterConfig, SkillConfig, ItemConfig, LootTableConfig, DungeonFloorConfig, TalentConfig, BuffConfig），均使用 ScriptableObject 方案
> 2. 运行时存档采用 JSON 序列化，存储永久数据 + 局内数据 + 偏好设置
> 3. 场景管理采用"场景切换 + Loading"策略，地牢使用单场景模板 + 程序化生成
> 4. Addressables 分 7 个 Group，对象池覆盖 5 类高频对象
>
> 请确认是否有需要调整的部分。确认后进入归档与任务拆解。

**[模拟用户确认]**: 确认，继续。

---

## Step 5: 归档与任务拆解

### 5.1 架构文档归档

按规范，架构设计应保存至以下位置：

- `docs/2_architecture/architecture.md` — 子系统划分、架构骨架、依赖关系、设计原则
- `docs/2_architecture/data_models.md` — 配表数据结构、存储方案、资源管理策略

> 注: 本次为 eval 运行，不实际创建文件，仅记录应归档的内容和路径。

### 5.2 TASK_BOARD 细化 — 技术基建任务拆解

以下任务追加到 `docs/master/TASK_BOARD.md`：

#### Phase 0: 框架基建（约 3-4 天）

| Task ID | 任务 | 依赖 | 预估 | 风险 |
|---------|------|------|------|------|
| T-ARCH-001 | 搭建 Manager 单例基类 + GameManager | 无 | 0.5d | 低 |
| T-ARCH-002 | 实现 EventBus（泛型委托 + Debug 日志） | 无 | 0.5d | 低 |
| T-ARCH-003 | 实现 ResourceManager（Addressables 封装 + 对象池） | T-ARCH-001 | 1d | 中 — Addressables API 变更风险 |
| T-ARCH-004 | 实现 DataManager（ScriptableObject 配表加载框架） | T-ARCH-003 | 0.5d | 低 |
| T-ARCH-005 | 实现 UIManager（面板栈 + 层级管理） | T-ARCH-003 | 1d | 低 |
| T-ARCH-006 | 实现 AudioManager（BGM/SFX 播放） | T-ARCH-003 | 0.5d | 低 |
| T-ARCH-007 | 实现 InputManager（New Input System 封装） | T-ARCH-001 | 0.5d | 低 |
| T-ARCH-008 | 实现 SaveManager（JSON 序列化存档） | T-ARCH-001 | 0.5d | 低 |
| T-ARCH-009 | 场景流程搭建（Boot→MainMenu→Loading→Dungeon） | T-ARCH-001, T-ARCH-005 | 0.5d | 低 |

#### Phase 1: 配表工具链（约 1-2 天）

| Task ID | 任务 | 依赖 | 预估 | 风险 |
|---------|------|------|------|------|
| T-CONF-001 | 定义 BaseConfig 基类 + 各配表 ScriptableObject 类 | T-ARCH-004 | 0.5d | 低 |
| T-CONF-002 | 自定义 Editor Inspector 扩展（配表批量编辑 + 校验） | T-CONF-001 | 1d | 中 — Editor 脚本调试较慢 |
| T-CONF-003 | 填充初始测试数据（每张表至少 3 条） | T-CONF-001 | 0.5d | 低 |

#### Phase 2: 核心玩法系统（约 5-7 天）

| Task ID | 任务 | 依赖 | 预估 | 风险 |
|---------|------|------|------|------|
| T-PLAY-001 | DungeonManager — BSP 地牢生成算法 | T-ARCH-004, T-CONF-003 | 2d | 高 — 算法调参需要迭代 |
| T-PLAY-002 | DungeonManager — Tilemap 渲染 + 房间类型逻辑 | T-PLAY-001 | 1d | 中 |
| T-PLAY-003 | BattleManager — 战斗状态机 + 伤害公式 | T-ARCH-002, T-ARCH-004 | 1.5d | 中 |
| T-PLAY-004 | BattleManager — 怪物 AI 行为树（3 种类型） | T-PLAY-003 | 2d | 高 — AI 调试耗时 |
| T-PLAY-005 | InventoryManager — 背包增删改查 + 装备系统 | T-ARCH-004 | 1d | 低 |
| T-PLAY-006 | ProgressionManager — 等级/经验/天赋 | T-ARCH-004, T-PLAY-005 | 1d | 低 |

### 5.3 技术风险清单

| 风险 | 影响 | 缓解措施 |
|------|------|----------|
| BSP 地牢生成算法调参耗时 | 关卡体验不达标 | 准备 2 套算法（BSP + Random Walk）做 A/B 对比 |
| Addressables 在移动端内存管理 | 内存超预算 | 每层地牢进入时跑 Memory Profiler，设置内存水位线告警 |
| 对象池上限不足 | 大量怪物场景卡顿 | 对象池动态扩容 + 帧率监控，低于 25fps 触发强制回收 |
| 配表热更新 CDN 延迟 | 玩家获取旧数据 | 启动时版本号校验 + 强制更新提示 |

---

## Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/

归档文件：
- docs/2_architecture/architecture.md — 子系统划分、架构骨架、依赖关系图、设计原则
- docs/2_architecture/data_models.md — 配表结构定义、存储方案、资源管理策略、对象池规划

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## 附录: CHECKPOINT 汇总

| CHECKPOINT | 位置 | 内容 | 确认状态 |
|------------|------|------|----------|
| CHECKPOINT 1 | Step 2 末尾 | 技术底座探测结果 + 选型建议（架构模式/配表/资源管理/通信） | [已确认] |
| CHECKPOINT 2 | Step 3 末尾 | 子系统划分（12 个系统）+ 架构骨架 + 依赖关系 | [已确认] |
| CHECKPOINT 3 | Step 4 末尾 | 配表结构（7 张表）+ 存档方案 + 场景策略 + 资源分组 | [已确认] |
