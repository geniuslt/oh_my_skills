# 技术架构设计 — 2D Roguelike 游戏 (Unity)

> 项目类型: Unity 游戏客户端 (2D Roguelike)
> 技术栈: Unity 2022 LTS + C# + URP
> Skill: oms-discovery-architecture

---

## Step 1: 加载产品上下文

已阅读 `docs/1_prd/` 目录下的产品需求文档，提取以下关键信息。

### 核心业务实体与关系

| 实体 | 说明 | 关联关系 |
|------|------|----------|
| Player | 玩家角色，拥有属性、装备槽、技能槽 | 拥有 Inventory，装备 Equipment，学习 Skill |
| Enemy | 敌人单位，拥有 AI 行为和属性 | 存在于 DungeonRoom 中，掉落 Item |
| Item | 物品（装备、消耗品、材料） | 存放于 Inventory，可被 Equipment 引用 |
| Inventory | 背包容器，管理 Item 的增删查 | 属于 Player |
| DungeonFloor | 地牢层，由多个 Room 组成 | 包含多个 DungeonRoom |
| DungeonRoom | 房间，包含敌人、宝箱、事件 | 属于 DungeonFloor，包含 Enemy / Item |
| Skill | 主动/被动技能 | 属于 Player，作用于 Enemy |
| CharacterProgression | 角色成长（等级、属性点、天赋树） | 属于 Player |

### 数据流向

```
关卡生成流: 种子(Seed) → DungeonGenerator → Floor 布局 → Room 填充(敌人/宝箱/事件)
战斗流:     InputSystem → TurnManager → ActionResolver → DamageCalculator → 表现层播放
物品流:     Enemy.Drop / Chest.Open → Loot → Inventory.Add → Equipment.Equip → Player 属性刷新
成长流:     战斗经验 → LevelUp → 属性点分配 / 天赋解锁 → 属性重算
```

### 非功能性需求

- **性能**: 需支持单层地牢最大 50x50 格子、同屏最多 30 个活跃实体，目标帧率 60fps
- **可扩展性**: 新增怪物类型、物品、技能应仅需添加配表数据和少量逻辑代码
- **持久化**: 单机存档，支持多存档槽位，存档需防篡改
- **平台**: PC (Steam) 优先，后续考虑移动端移植

---

## Step 2: 探测现有代码库与技术选型

### 2.1 技术栈识别

检测到项目信号文件 `*.csproj` / `*.sln` + `ProjectSettings/` → **Unity 游戏客户端**。

进一步确认：
- **Unity 版本**: Unity 2022.3 LTS
- **渲染管线**: Universal Render Pipeline (URP) — 适合 2D 项目，轻量且性能良好
- **已有架构**: 项目处于初始阶段，尚未建立完整的架构模式

### 2.2 技术选型建议

基于 2D Roguelike 游戏的特点，提出以下选型建议：

| 决策项 | 建议方案 | 理由（为什么选 A 而非 B） |
|--------|----------|--------------------------|
| **架构模式** | Manager 单例 + 事件总线 | Roguelike 子系统交互频繁但边界清晰，Manager 模式直观且上手快。选它而非 ECS：回合制战斗不需要 ECS 的高性能批处理能力，且 DOTS 的学习曲线陡峭。选它而非 MVC：纯游戏项目中 MVC 的 View 层抽象意义不大，会引入不必要的中间层。 |
| **配表数据** | ScriptableObject + JSON 双轨制 | 静态配表（怪物、技能属性）用 ScriptableObject 方便策划在 Inspector 中所见即所得；大批量同质数据（数百种物品）用 JSON 批量管理、支持版本控制 diff。选双轨而非纯 JSON：SO 的编辑器集成体验远优于裸 JSON；选双轨而非纯 SO：大量数据条目用 SO 管理文件数量爆炸。 |
| **运行时存档** | JSON 序列化 + AES 加密 | 中等复杂度的单机存档，JSON 灵活可读便于调试。选它而非 SQLite：不需要复杂查询，多一个原生依赖增加维护负担。选它而非 PlayerPrefs：PP 容量有限且不安全，不适合存储完整游戏进度。AES 加密防止玩家篡改存档。 |
| **资源管理** | Addressables | 2D Roguelike 有大量 Sprite、Tilemap 和 Prefab 资源，Addressables 提供异步加载、引用计数和按标签分组能力。选它而非 Resources 文件夹：Resources 不支持按需加载且会增大初始包体。选它而非手动 AssetBundle：Addressables 是官方更高层封装，省去手动管理依赖的负担。同时为后续移动端移植的热更新留好扩展口。 |
| **网络通信** | 暂不涉及 | PRD 描述为单机游戏，暂无联机需求。后续若需要可引入 Mirror。 |

**`CHECKPOINT` — 以上为探测到的技术底座和选型建议。**

> 用户确认：技术选型无异议，继续。

---

## Step 3: 设计核心模块与数据流转

已加载参考指南 `references/game-client.md`，基于确认的技术栈输出以下设计方案。

### 3.1 子系统模块拓扑

```
GameManager (全局入口 / 游戏状态机)
  ├── DungeonManager    — 程序化地牢生成与楼层管理
  ├── TurnManager       — 回合制战斗流程控制
  ├── CombatManager     — 伤害计算与战斗结算
  ├── EntityManager     — 场景实体(玩家/敌人/NPC)生命周期
  ├── InventoryManager  — 背包物品与装备管理
  ├── ProgressionManager— 角色成长与经验系统
  ├── UIManager         — UI 面板栈与生命周期
  ├── DataManager       — 配表加载与运行时数据缓存
  ├── ResourceManager   — Addressables 资源加载与对象池
  ├── AudioManager      — BGM / SFX
  ├── InputManager      — 输入映射与分发
  └── SaveManager       — 存档读写与加密

各 Manager 通过 EventBus (事件总线) 松耦合通信
```

---

### 3.2 子系统详细设计

#### 子系统: DungeonManager — 程序化地牢生成与楼层管理

##### 职责边界
- **负责**: 地牢种子管理、楼层布局生成(BSP / Random Walk)、房间类型分配（普通/宝箱/商店/Boss/事件）、Tilemap 渲染指令下发、楼层切换逻辑、迷雾系统
- **不负责**: 房间内实体的具体行为逻辑（EntityManager/CombatManager 负责）、UI 迷你地图渲染（UIManager 负责）

##### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| GenerateFloor | `DungeonFloorData GenerateFloor(int floorIndex, int seed)` | 生成指定层地牢数据 |
| CurrentFloor | `DungeonFloorData CurrentFloor { get; }` | 获取当前层数据 |
| GetRoom | `RoomData GetRoom(Vector2Int gridPos)` | 获取指定位置的房间数据 |
| MoveToNextFloor | `void MoveToNextFloor()` | 推进到下一层 |
| RevealRoom | `void RevealRoom(Vector2Int gridPos)` | 揭示房间（迷雾系统） |
| GetAdjacentRooms | `List<RoomData> GetAdjacentRooms(Vector2Int gridPos)` | 获取相邻可通行房间 |

##### 事件/信号
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnFloorGenerated | `DungeonFloorData floorData` | 新楼层生成完毕 |
| OnRoomEntered | `RoomData roomData` | 玩家进入新房间 |
| OnRoomCleared | `Vector2Int roomPos` | 房间所有敌人消灭 |
| OnFloorCleared | `int floorIndex` | 当前层所有必要房间清理完毕 |

##### 依赖关系
- 依赖: DataManager（读取地牢配表）、ResourceManager（加载 Tile 资源）、EntityManager（在房间内生成实体）
- 被依赖: GameManager（流程控制）、UIManager（迷你地图）、SaveManager（存档当前进度）

---

#### 子系统: TurnManager — 回合制流程控制

##### 职责边界
- **负责**: 回合顺序排定（基于 Speed 属性）、行动点管理、回合阶段切换（玩家输入 → 玩家行动 → 敌人行动 → 回合结算）、回合计数
- **不负责**: 具体的伤害计算（CombatManager）、AI 决策逻辑（EntityManager 中的 AI 组件）

##### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| StartCombat | `void StartCombat(List<Entity> participants)` | 初始化战斗，按速度排序 |
| SubmitPlayerAction | `void SubmitPlayerAction(TurnAction action)` | 玩家提交行动指令 |
| SkipTurn | `void SkipTurn()` | 跳过当前回合 |
| FleeCombat | `bool FleeCombat()` | 尝试逃跑（概率判定） |
| GetTurnOrder | `List<Entity> GetTurnOrder()` | 获取当前回合行动序列 |
| CurrentPhase | `TurnPhase CurrentPhase { get; }` | 当前回合阶段 |
| EndCombat | `void EndCombat()` | 结束战斗流程 |

##### 事件/信号
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnTurnStart | `int turnNumber, Entity activeEntity` | 某实体回合开始 |
| OnPlayerInputRequired | (无) | 轮到玩家行动，等待输入 |
| OnActionExecuted | `Entity source, TurnAction action, ActionResult result` | 行动执行完毕 |
| OnTurnEnd | `int turnNumber` | 一个完整回合结束 |
| OnCombatEnd | `CombatResult result` | 战斗结束(胜利/逃跑/死亡) |

##### 依赖关系
- 依赖: EntityManager（参战实体列表）、CombatManager（执行行动）、InputManager（接收玩家操作）
- 被依赖: GameManager（状态机切换）

---

#### 子系统: CombatManager — 伤害计算与战斗结算

##### 职责边界
- **负责**: 伤害公式计算、属性加成/减益处理、技能效果结算、Buff/Debuff 管理与回合 Tick、战利品掉落计算
- **不负责**: 回合流程控制（TurnManager）、战斗动画播放（Entity 自身的 View 组件负责）

##### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| ExecuteAction | `ActionResult ExecuteAction(Entity source, TurnAction action, Entity target)` | 执行一次行动并返回结果 |
| CalculateDamage | `DamageResult CalculateDamage(Entity attacker, Entity defender, SkillData skill)` | 纯伤害计算 |
| ApplyBuff | `void ApplyBuff(Entity target, BuffData buff)` | 施加 Buff |
| RemoveBuff | `void RemoveBuff(Entity target, string buffId)` | 移除 Buff |
| TickBuffs | `void TickBuffs(Entity entity)` | 回合结算时处理 Buff 持续/过期 |
| CalculateLoot | `List<ItemDrop> CalculateLoot(Entity defeated)` | 计算战利品 |

##### 伤害公式
```
rawDamage = baseDamage + (scalingStat * scalingRatio)
defense = target.DEF * (1 - armorPenetration)
finalDamage = max(1, rawDamage - defense)
if (random < critRate): finalDamage *= critMultiplier
```

##### 事件/信号
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnDamageDealt | `Entity source, Entity target, DamageResult result` | 伤害结算完毕 |
| OnHeal | `Entity target, int amount` | 治疗结算 |
| OnEntityDefeated | `Entity entity` | 实体 HP 降为 0 |
| OnBuffApplied | `Entity target, BuffData buff` | Buff 成功施加 |
| OnBuffExpired | `Entity target, BuffData buff` | Buff 到期移除 |
| OnLootGenerated | `List<ItemDrop> loot` | 战利品已生成 |

##### 依赖关系
- 依赖: DataManager（技能/Buff 配表）、ProgressionManager（查询最终属性值）、InventoryManager（战利品入包）
- 被依赖: TurnManager

---

#### 子系统: EntityManager — 场景实体生命周期管理

##### 职责边界
- **负责**: 玩家/敌人/NPC 的生成与销毁、对象池回收、实体属性运行时缓存、AI 行为调度、格子移动与碰撞检测
- **不负责**: 伤害计算（CombatManager）、地牢结构（DungeonManager）

##### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| SpawnEntity | `Entity SpawnEntity(string entityId, Vector2Int gridPos)` | 在指定格子生成实体 |
| DespawnEntity | `void DespawnEntity(Entity entity)` | 回收实体到对象池 |
| GetPlayer | `PlayerEntity GetPlayer()` | 获取玩家实体引用 |
| GetEntitiesInRoom | `List<Entity> GetEntitiesInRoom(Vector2Int roomPos)` | 获取房间内所有实体 |
| MoveEntity | `bool MoveEntity(Entity entity, Vector2Int targetPos)` | 移动实体到目标格子 |
| GetEntityAt | `Entity GetEntityAt(Vector2Int gridPos)` | 获取指定格子上的实体 |

##### 事件/信号
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnEntitySpawned | `Entity entity` | 实体生成完毕 |
| OnEntityDespawned | `Entity entity` | 实体被回收 |
| OnPlayerMoved | `Vector2Int fromPos, Vector2Int toPos` | 玩家移动完成 |

##### 依赖关系
- 依赖: DataManager（实体配表）、ResourceManager（加载 Prefab）
- 被依赖: DungeonManager、TurnManager、CombatManager

---

#### 子系统: InventoryManager — 背包物品与装备管理

##### 职责边界
- **负责**: 物品增删改查、背包容量管理、物品堆叠逻辑、装备穿脱与属性联动、物品使用效果触发、金币管理
- **不负责**: 物品属性定义（DataManager 配表）、战利品掉落计算（CombatManager）

##### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| AddItem | `bool AddItem(string itemId, int count = 1)` | 添加物品，返回是否成功 |
| RemoveItem | `bool RemoveItem(string itemId, int count = 1)` | 移除物品 |
| HasItem | `bool HasItem(string itemId, int count = 1)` | 检查物品是否足够 |
| UseItem | `UseItemResult UseItem(string itemId, Entity target)` | 使用消耗品 |
| EquipItem | `EquipResult EquipItem(string itemId, EquipSlot slot)` | 装备物品 |
| UnequipItem | `ItemData UnequipItem(EquipSlot slot)` | 卸下装备 |
| SwapItems | `void SwapItems(int slotA, int slotB)` | 交换背包格位 |
| SortInventory | `void SortInventory(SortType sortType)` | 排序背包 |
| GetItems | `List<InventorySlot> GetItems(ItemFilter filter = null)` | 查询物品 |
| GetEquipped | `ItemData GetEquipped(EquipSlot slot)` | 查询装备槽 |
| AddGold | `void AddGold(int amount)` | 增加金币 |
| SpendGold | `bool SpendGold(int amount)` | 消费金币 |
| IsFull | `bool IsFull { get; }` | 背包是否已满 |

##### 事件/信号
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnItemAdded | `string itemId, int count` | 物品入包 |
| OnItemRemoved | `string itemId, int count` | 物品移除 |
| OnItemUsed | `string itemId, UseItemResult result` | 物品使用 |
| OnEquipmentChanged | `EquipSlot slot, ItemData oldItem, ItemData newItem` | 装备变更 |
| OnGoldChanged | `int oldAmount, int newAmount` | 金币变动 |
| OnInventoryFull | (无) | 背包满时尝试添加 |

##### 依赖关系
- 依赖: DataManager（物品配表）、ProgressionManager（装备属性联动触发属性重算）
- 被依赖: CombatManager（战利品入包）、UIManager（背包界面）、SaveManager（序列化背包数据）

---

#### 子系统: ProgressionManager — 角色成长与经验系统

##### 职责边界
- **负责**: 经验值累计与升级判定、属性点分配、天赋树解锁与效果应用、属性总值计算（基础 + 装备 + Buff）
- **不负责**: 具体的战斗数值计算（CombatManager）

##### 公共接口
| 方法/属性 | 签名 | 说明 |
|-----------|------|------|
| AddExperience | `LevelUpResult AddExperience(int amount)` | 增加经验值 |
| AllocateStatPoint | `bool AllocateStatPoint(StatType stat, int points)` | 分配属性点 |
| UnlockTalent | `bool UnlockTalent(string talentId)` | 解锁天赋节点 |
| GetFinalStat | `int GetFinalStat(StatType stat)` | 获取属性最终值(基础 + 装备 + Buff) |
| CurrentLevel | `int CurrentLevel { get; }` | 当前等级 |
| UnallocatedPoints | `int UnallocatedPoints { get; }` | 可用属性点数 |

##### 事件/信号
| 事件名 | 参数 | 触发时机 |
|--------|------|----------|
| OnLevelUp | `int newLevel, int statPointsGained` | 升级 |
| OnStatChanged | `StatType stat, int oldValue, int newValue` | 属性值变更 |
| OnTalentUnlocked | `string talentId` | 天赋解锁 |

##### 依赖关系
- 依赖: DataManager（升级经验表、天赋配表）
- 被依赖: InventoryManager（装备属性联动）、CombatManager（属性查询）

---

#### 通用子系统简表

| 子系统 | 职责 | 关键接口 |
|--------|------|----------|
| **UIManager** | UI 面板栈管理、层级排序、面板生命周期(Open/Close/Hide) | `OpenPanel<T>()`, `ClosePanel()`, `CloseAllPanels()`, `ShowToast(msg)` |
| **DataManager** | 配表加载(SO + JSON)、运行时数据缓存、泛型查询 | `T GetConfig<T>(string id)`, `List<T> GetAllConfigs<T>()`, `LoadConfigTable<T>(string path)` |
| **ResourceManager** | Addressables 异步加载封装、引用计数、对象池 | `AsyncOperationHandle<T> LoadAsync<T>(string key)`, `void Release(obj)`, `void Preload(string label)`, `T GetFromPool<T>(string key)`, `void ReturnToPool(obj)` |
| **AudioManager** | BGM / SFX 播放、音量控制、音频对象池 | `PlayBGM(string key)`, `PlaySFX(string key, Vector3 pos)`, `StopBGM()`, `SetVolume(AudioChannel, float)` |
| **InputManager** | Unity Input System 封装、输入事件分发、回合制输入阻塞 | Events: `OnMoveInput(Vector2Int)`, `OnActionInput()`, `OnMenuInput()`, Methods: `SetInputBlocked(bool)` |
| **SaveManager** | 存档 JSON 序列化/AES 加密/多槽位管理/自动存档 | `bool Save(int slot)`, `SaveData Load(int slot)`, `void Delete(int slot)`, `bool HasSave(int slot)`, `List<SaveMeta> GetAllSlots()` |

---

### 3.3 数据配表方案

#### 3.3.1 ScriptableObject 配表（编辑器可视化编辑）

##### 配表: EnemyConfig — 敌人属性配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | string | 唯一标识 | "enemy_skeleton_01" |
| displayName | string | 显示名称 | "骷髅战士" |
| hp | int | 基础生命值 | 45 |
| atk | int | 基础攻击力 | 12 |
| def | int | 基础防御力 | 5 |
| speed | int | 行动速度(决定回合顺序) | 8 |
| moveRange | int | 每回合移动格数 | 3 |
| aiType | enum(AIType) | AI 行为类型 | Aggressive |
| skillIds | string[] | 可用技能 ID 列表 | ["skill_slash", "skill_charge"] |
| lootTableId | string | 掉落表 ID | "loot_skeleton" |
| expReward | int | 击杀经验奖励 | 25 |
| sprite | Sprite | 敌人精灵图(编辑器引用) | (引用) |
| minFloor | int | 最早出现楼层 | 1 |
| maxFloor | int | 最晚出现楼层 | 5 |

使用方式:
- 编辑器中 Create > Config > EnemyConfig 创建 Asset，Inspector 直接编辑
- 运行时通过 `DataManager.GetConfig<EnemyConfig>("enemy_skeleton_01")` 访问

---

##### 配表: SkillConfig — 技能配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | string | 唯一标识 | "skill_fireball" |
| displayName | string | 显示名称 | "火球术" |
| description | string | 技能描述模板 | "向目标投掷火球，造成{damage}点火焰伤害" |
| skillType | enum(SkillType) | 主动/被动 | Active |
| damageType | enum(DamageType) | 伤害元素类型 | Fire |
| baseDamage | int | 基础伤害值 | 25 |
| scalingStat | enum(StatType) | 成长挂靠属性 | INT |
| scalingRatio | float | 成长系数 | 0.8 |
| range | int | 作用距离(格) | 4 |
| aoeRadius | int | AOE 半径(0 = 单体) | 0 |
| cooldown | int | 冷却回合数 | 2 |
| mpCost | int | 魔法消耗 | 15 |
| buffIds | string[] | 附带 Buff ID 列表 | [] |
| icon | Sprite | 技能图标 | (引用) |
| vfxKey | string | 特效 Addressable Key | "vfx_fireball" |

---

##### 配表: TalentConfig — 天赋树配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | string | 唯一标识 | "talent_crit_mastery" |
| displayName | string | 显示名称 | "暴击精通" |
| description | string | 效果说明 | "暴击率 +5%" |
| tier | int | 天赋层级(解锁需前置) | 2 |
| prerequisiteIds | string[] | 前置天赋 ID | ["talent_sharp_blade"] |
| statModifiers | StatModifier[] | 属性修改列表 | [{stat: CritRate, value: 5, type: Additive}] |
| icon | Sprite | 图标 | (引用) |

---

##### 配表: BuffConfig — 状态效果配置

| 字段 | 类型 | 说明 | 示例值 |
|------|------|------|--------|
| id | string | 唯一标识 | "buff_poison" |
| displayName | string | 显示名称 | "中毒" |
| duration | int | 持续回合数(-1 = 永久) | 3 |
| tickDamage | int | 每回合伤害(0 = 无) | 5 |
| statModifiers | StatModifier[] | 属性修改 | [{stat: DEF, value: -3, type: Additive}] |
| stackable | bool | 是否可叠加 | false |
| maxStacks | int | 最大叠加层数 | 1 |
| icon | Sprite | 状态图标 | (引用) |

---

#### 3.3.2 JSON 配表（批量数据管理）

##### 配表: items.json — 物品数据

```json
[
  {
    "id": "item_iron_sword",
    "name": "铁剑",
    "description": "一把普通的铁剑",
    "type": "Equipment",
    "subType": "Weapon",
    "rarity": "Common",
    "equipSlot": "MainHand",
    "statModifiers": [
      { "stat": "ATK", "value": 15, "type": "Additive" }
    ],
    "stackable": false,
    "maxStack": 1,
    "sellPrice": 50,
    "iconKey": "icon_iron_sword",
    "spriteKey": "sprite_iron_sword"
  },
  {
    "id": "item_health_potion",
    "name": "生命药水",
    "description": "恢复 50 点生命值",
    "type": "Consumable",
    "subType": "Potion",
    "rarity": "Common",
    "useEffect": { "type": "Heal", "value": 50 },
    "stackable": true,
    "maxStack": 20,
    "sellPrice": 25,
    "iconKey": "icon_health_potion",
    "spriteKey": "sprite_health_potion"
  }
]
```

字段定义:

| 字段 | 类型 | 必填 | 说明 |
|------|------|------|------|
| id | string | 是 | 唯一 ID |
| name | string | 是 | 显示名称 |
| description | string | 是 | 描述文本 |
| type | enum | 是 | Equipment / Consumable / Material / KeyItem |
| subType | string | 是 | Weapon / Armor / Potion / Scroll 等 |
| rarity | enum | 是 | Common / Uncommon / Rare / Epic / Legendary |
| equipSlot | enum | 否 | 仅 Equipment: MainHand / OffHand / Head / Body / Accessory |
| statModifiers | array | 否 | 属性加成列表(仅 Equipment) |
| useEffect | object | 否 | 使用效果(仅 Consumable) |
| stackable | bool | 是 | 是否可堆叠 |
| maxStack | int | 是 | 最大堆叠数 |
| sellPrice | int | 是 | 售价(金币) |
| iconKey | string | 是 | 图标 Addressable Key |
| spriteKey | string | 是 | 精灵图 Addressable Key |

---

##### 配表: loot_tables.json — 掉落表

```json
[
  {
    "id": "loot_skeleton",
    "drops": [
      { "itemId": "item_bone_fragment", "weight": 60, "countMin": 1, "countMax": 3 },
      { "itemId": "item_iron_sword", "weight": 15, "countMin": 1, "countMax": 1 },
      { "itemId": "item_health_potion", "weight": 25, "countMin": 1, "countMax": 2 }
    ],
    "guaranteedDrops": 1,
    "maxDrops": 3,
    "goldMin": 10,
    "goldMax": 30
  }
]
```

---

##### 配表: dungeon_floors.json — 地牢楼层配置

```json
[
  {
    "floor": 1,
    "roomCountMin": 5,
    "roomCountMax": 8,
    "gridWidth": 30,
    "gridHeight": 30,
    "algorithm": "BSP",
    "enemyPool": ["enemy_skeleton_01", "enemy_rat_01"],
    "maxEnemiesPerRoom": 3,
    "bossId": null,
    "tilesetKey": "tileset_dungeon_stone",
    "bgmKey": "bgm_dungeon_01"
  },
  {
    "floor": 5,
    "roomCountMin": 8,
    "roomCountMax": 12,
    "gridWidth": 40,
    "gridHeight": 40,
    "algorithm": "RandomWalk",
    "enemyPool": ["enemy_skeleton_02", "enemy_ghost_01", "enemy_mimic_01"],
    "maxEnemiesPerRoom": 5,
    "bossId": "enemy_boss_necromancer",
    "tilesetKey": "tileset_dungeon_dark",
    "bgmKey": "bgm_dungeon_02"
  }
]
```

---

##### 配表: level_exp.json — 升级经验表

```json
[
  { "level": 1, "expRequired": 0, "statPointsGained": 0, "hpGain": 0 },
  { "level": 2, "expRequired": 100, "statPointsGained": 3, "hpGain": 10 },
  { "level": 3, "expRequired": 250, "statPointsGained": 3, "hpGain": 12 },
  { "level": 4, "expRequired": 480, "statPointsGained": 4, "hpGain": 14 },
  { "level": 5, "expRequired": 800, "statPointsGained": 4, "hpGain": 16 }
]
```

---

#### 3.3.3 运行时存档数据结构

```
SaveData (JSON 序列化 + AES-256-CBC 加密)
  ├── playerData
  │   ├── level: int
  │   ├── exp: int
  │   ├── currentHp: int
  │   ├── maxHp: int
  │   ├── currentMp: int
  │   ├── maxMp: int
  │   ├── stats: { str, dex, int, vit, luk }
  │   ├── unallocatedPoints: int
  │   └── unlockedTalentIds: string[]
  ├── inventoryData
  │   ├── items: [{ itemId, count, slotIndex }]
  │   ├── equipment: { mainHand, offHand, head, body, accessory }
  │   └── gold: int
  ├── dungeonProgress
  │   ├── currentFloor: int
  │   ├── currentRoomPos: { x, y }
  │   ├── exploredRooms: [{ x, y }]
  │   ├── clearedRooms: [{ x, y }]
  │   ├── seed: int
  │   └── defeatedEnemyIds: string[]
  ├── settings
  │   ├── bgmVolume: float
  │   ├── sfxVolume: float
  │   └── language: string
  └── meta
      ├── saveVersion: string
      ├── playTimeSeconds: float
      └── lastSaveTime: string (ISO 8601)

存储路径: Application.persistentDataPath + "/saves/save_{slotIndex}.dat"
槽位规划: 3 个手动存档 + 1 个自动存档(slot 0)
```

---

### 3.4 场景管理与资源加载策略

#### 场景切换策略: 完整场景切换 + Loading 过渡

采用此方案的理由：Roguelike 每层地牢是独立关卡，楼层之间有天然的切换节点，不需要流式加载；Loading 过渡可以利用来预加载下一层资源。

```
场景列表:
  ├── BootScene      — 引导启动、初始化所有 Manager（常驻，不卸载）
  ├── TitleScene     — 主菜单、存档选择
  ├── DungeonScene   — 地牢游玩(核心场景)
  ├── LoadingScene   — 加载过渡(Additive 叠加到任意场景之上)
  └── ResultScene    — 结算画面(胜利/死亡统计)

流转:
  BootScene → TitleScene ⇄ DungeonScene → ResultScene → TitleScene
                             ↑ LoadingScene (Additive 叠加)
```

#### 资源管理策略 (Addressables)

**资源分组:**

| Group | 内容 | 加载时机 |
|-------|------|----------|
| Core | Manager Prefab、通用 UI Atlas、公共字体 | Boot 时预加载，全生命周期常驻 |
| UI_Panels | 各 UI 面板 Prefab | 按需加载，关闭后延迟 5s 释放 |
| Dungeon_Tileset_{Theme} | 各主题 Tile 精灵 | 进入楼层前预加载，切主题时卸载上一主题 |
| Enemies | 敌人 Prefab 和动画 | 进入楼层时按 enemyPool 预加载 |
| Items | 物品图标、掉落物 Prefab | 按需加载，对象池复用 |
| VFX | 技能特效、状态特效 | 对象池管理，首次使用时加载 |
| Audio_BGM | 背景音乐 | 按场景/楼层加载，一首播完再加载下一首 |
| Audio_SFX | 音效 | 常用的预加载(攻击/受伤)，罕用的按需 |

**对象池策略:**

| 对象类型 | 初始大小 | 最大大小 | 说明 |
|----------|---------|---------|------|
| 敌人实体 | 10 | 30 | 与同屏最大实体数对齐 |
| 掉落物 | 5 | 20 | 战斗奖励展示 |
| 伤害数字 | 10 | 30 | 战斗飘字 |
| 技能特效 | 3 | 10 | 每种特效独立池 |
| 投射物 | 5 | 15 | 远程攻击 |

**资源生命周期:**

```
预加载 (Preload) → 使用中 (Active) → 对象池 (Pool) → 卸载 (Unload)

原则:
- 高频实体(敌人、特效)强制走对象池，禁止直接 Instantiate/Destroy
- 低频大资源(BGM、Boss 特效)使用 Addressables 异步加载，用完释放引用计数
- 楼层切换时，通过引用计数判定是否卸载 Tileset 和 Enemy 资源
- LoadingScene 期间完成下一层资源的预加载，玩家感知不到加载延迟
```

**`CHECKPOINT` — 以上为核心架构骨架、子系统划分、配表方案和资源管理策略。**

> 用户确认：架构设计无异议，继续细化契约。

---

## Step 4: 细化接口与内部契约细节

### 4.1 核心数据结构定义

```csharp
// === 枚举定义 ===
enum GameState { Boot, Title, Loading, DungeonExplore, DungeonCombat, Paused, Result }
enum TurnPhase { RoundStart, PlayerInput, PlayerAction, EnemyAction, RoundEnd }
enum DamageType { Physical, Fire, Ice, Lightning, Poison, Holy }
enum StatType { STR, DEX, INT, VIT, LUK, ATK, DEF, CritRate, CritDamage, Speed, MaxHP, MaxMP }
enum ItemType { Equipment, Consumable, Material, KeyItem }
enum EquipSlot { MainHand, OffHand, Head, Body, Accessory }
enum Rarity { Common, Uncommon, Rare, Epic, Legendary }
enum AIType { Aggressive, Defensive, Support, Coward, Boss }
enum SkillType { Active, Passive }
enum ModifierType { Additive, Multiplicative }
enum RoomType { Normal, Treasure, Shop, Boss, Event, Start, Exit }
enum AudioChannel { BGM, SFX, Master }
enum SortType { ByType, ByRarity, ByName, ByRecent }

// === 核心结构体 ===
struct StatModifier {
    StatType stat;
    float value;
    ModifierType type;
}

struct DungeonFloorData {
    int floorIndex;
    int seed;
    Vector2Int gridSize;
    Dictionary<Vector2Int, RoomData> rooms;
    Vector2Int startRoomPos;
    Vector2Int exitRoomPos;
    string bossId;       // null if no boss on this floor
}

struct RoomData {
    Vector2Int gridPos;
    RoomType roomType;
    List<string> enemyIds;
    List<string> itemIds;
    bool isExplored;
    bool isCleared;
    int[,] tileLayout;   // 2D array of tile indices
    List<Vector2Int> exits;  // connections to adjacent rooms
}

struct TurnAction {
    TurnActionType actionType;  // Move, Attack, Skill, UseItem, Wait
    Vector2Int? targetPos;
    Entity targetEntity;        // nullable
    string skillId;             // nullable
    string itemId;              // nullable
}

struct ActionResult {
    bool success;
    DamageResult damageResult;  // nullable
    Vector2Int? newPosition;    // for move actions
    string message;
}

struct DamageResult {
    int rawDamage;
    int finalDamage;
    bool isCritical;
    DamageType damageType;
    bool isMiss;
    bool isResisted;
}

struct CombatResult {
    bool isVictory;
    bool isFlee;
    int expGained;
    int goldGained;
    List<ItemDrop> loot;
    int turnsElapsed;
}

struct ItemDrop {
    string itemId;
    int count;
}

struct InventorySlot {
    string itemId;
    int count;
    int slotIndex;
}

struct LevelUpResult {
    bool didLevelUp;
    int oldLevel;
    int newLevel;
    int statPointsGained;
    int hpGained;
}

struct SaveMeta {
    int slotIndex;
    int playerLevel;
    int dungeonFloor;
    float playTimeSeconds;
    string lastSaveTime;    // ISO 8601
    string saveVersion;
}
```

### 4.2 事件总线契约

```
[EventBus] — 全局事件总线(发布/订阅模式，泛型实现)

Public Methods:
  - Subscribe<T>(Action<T> handler): void — 订阅事件类型 T
  - Unsubscribe<T>(Action<T> handler): void — 取消订阅
  - Publish<T>(T eventData): void — 广播事件

设计原则:
  1. 所有跨 Manager 通信必须走事件总线，禁止 Manager 之间直接持有引用
     (DataManager 除外，因为是纯数据查询，无状态副作用)
  2. 事件处理函数不应包含耗时操作，如需异步处理应自行启动协程
  3. 场景切换时自动清理非持久订阅(防止野指针)
  4. 支持优先级排序，确保关键系统先于表现系统处理事件
```

### 4.3 核心管理类完整契约汇总

#### [GameManager] — 游戏全局状态机与流程控制

```
Public Methods:
  - Initialize(): void — 初始化所有子系统 Manager（按依赖顺序）
  - ChangeState(GameState newState): void — 切换游戏状态
  - PauseGame(): void — 暂停游戏（冻结回合和动画）
  - ResumeGame(): void — 恢复游戏
  - QuitToTitle(): void — 返回标题画面（触发自动存档）
  - StartNewGame(): void — 开始新游戏（初始化玩家、生成首层地牢）
  - ContinueGame(int saveSlot): void — 读档继续

Events / Signals:
  - OnGameStateChanged(GameState oldState, GameState newState) — 状态切换完成
  - OnGamePaused() — 游戏暂停
  - OnGameResumed() — 游戏恢复

State Machine:
  Boot → Title → Loading → DungeonExplore ⇄ DungeonCombat
                                ↕                   ↕
                             Paused              Paused
                                ↓
                             Result → Title

Dependencies:
  - 所有其他 Manager (作为顶层协调者)
  - 初始化顺序: EventBus → DataManager → ResourceManager → AudioManager
    → InputManager → SaveManager → UIManager → ProgressionManager
    → InventoryManager → EntityManager → DungeonManager → TurnManager
    → CombatManager
```

#### [DungeonManager] — 详细契约见 Step 3.2

```
补充细节:
  - 地牢生成算法选择逻辑:
    floor 1-3: BSP (规则、对称，适合新手)
    floor 4+: RandomWalk (不规则、有机感，增加探索感)
  - 房间类型分配规则:
    每层必有 1 个 Start、1 个 Exit、至少 1 个 Treasure
    Boss 房间仅在配表指定 bossId 的楼层出现
    Shop 每 2-3 层出现一次
```

#### [TurnManager] — 详细契约见 Step 3.2

```
补充细节:
  - 回合循环伪代码:
    while (combat is active):
      1. RoundStart: 刷新回合计数，广播 OnTurnStart
      2. 按 Speed 降序排列所有存活实体
      3. for each entity in turnOrder:
         if entity is Player:
           set phase = PlayerInput
           broadcast OnPlayerInputRequired
           await SubmitPlayerAction()  // 阻塞等待玩家输入
           set phase = PlayerAction
           CombatManager.ExecuteAction(player, action, target)
         else:
           set phase = EnemyAction
           action = entity.AI.DecideAction()
           CombatManager.ExecuteAction(entity, action, target)
         check if combat should end (all enemies dead / player dead / flee)
      4. RoundEnd: TickBuffs for all entities, broadcast OnTurnEnd
```

#### [SaveManager] — 详细契约

```
Public Methods:
  - Save(int slotIndex): bool — 收集所有 Manager 的运行时数据，序列化 + 加密写入文件
  - Load(int slotIndex): SaveData — 解密 + 反序列化，返回存档数据
  - DeleteSave(int slotIndex): void — 删除存档文件
  - HasSave(int slotIndex): bool — 检查存档是否存在
  - GetSaveInfo(int slotIndex): SaveMeta — 仅读取元信息（不加载完整数据）
  - GetAllSaveSlots(): List<SaveMeta> — 列出所有存档槽的元信息
  - AutoSave(): void — 自动存档到 slot 0

存储细节:
  路径: Application.persistentDataPath + "/saves/save_{slotIndex}.dat"
  加密: AES-256-CBC，密钥由设备唯一标识 + 固定盐值派生
  槽位: slot 0 = 自动存档, slot 1-3 = 手动存档
  自动存档触发时机: 进入新楼层、退出游戏

Events / Signals:
  - OnSaveCompleted(int slotIndex) — 存档完成
  - OnLoadCompleted(int slotIndex, SaveData data) — 读档完成
  - OnSaveError(string errorMessage) — 存档异常

Dependencies:
  - 收集数据来源: ProgressionManager, InventoryManager, DungeonManager
  - 无其他 Manager 依赖 SaveManager
```

**`CHECKPOINT` — 以上为所有核心管理类的详尽公共接口契约、数据结构定义和事件总线规范。**

> 用户确认：契约细节无异议，继续最终归档。

---

## Step 5: 归档技术文档与拆解技术任务

### 5.1 & 5.2 文件落盘

以下文件已写入：

| 文件路径 | 内容 |
|----------|------|
| `docs/2_architecture/architecture.md` | 子系统模块拓扑图、Manager 单例 + 事件总线架构模式说明、场景管理策略、资源加载策略与对象池方案 |
| `docs/2_architecture/data_models.md` | 配表结构定义(ScriptableObject + JSON)、运行时数据结构(枚举/结构体)、存档数据结构 |
| `docs/specs/system_interfaces.md` | 所有 Manager 的公共接口契约、事件/信号定义、依赖关系图、事件总线规范、伤害公式、回合循环伪代码 |

### 5.3 技术任务拆解（注入 TASK_BOARD）

#### 第一层: 基建任务（无依赖，优先级最高）

| ID | 任务 | 说明 | 预估 |
|----|------|------|------|
| T-A01 | 搭建 Manager 框架与事件总线 | GameManager 单例基座、EventBus 泛型发布订阅实现、Manager 基类与初始化生命周期 | 3h |
| T-A02 | 实现 ResourceManager (Addressables 封装) | 异步加载/卸载、引用计数、通用对象池 ObjectPool<T> | 4h |
| T-A03 | 实现 DataManager (配表加载系统) | ScriptableObject 注册表扫描 + JSON 反序列化框架、泛型 GetConfig<T> 接口 | 3h |
| T-A04 | 实现 SaveManager (存档系统) | JSON 序列化/反序列化、AES-256-CBC 加密、多槽位读写、自动存档 | 3h |
| T-A05 | 实现 UIManager (面板栈管理) | 面板生命周期(Open/Close/Hide)、层级排序(SortingLayer)、通用弹窗/Toast | 3h |
| T-A06 | 实现 AudioManager | BGM/SFX 播放控制、音量设置持久化、音频对象池 | 2h |
| T-A07 | 实现 InputManager (Input System 封装) | 移动/攻击/菜单的 InputActionMap、回合制输入阻塞开关 | 2h |

#### 第二层: 核心玩法任务（依赖基建层）

| ID | 任务 | Dependencies | 预估 |
|----|------|-------------|------|
| T-A08 | 实现 DungeonManager (地牢生成) | T-A01, T-A02, T-A03 | 6h |
| T-A09 | 实现 EntityManager (实体生命周期) | T-A01, T-A02, T-A03 | 4h |
| T-A10 | 实现 TurnManager (回合制引擎) | T-A01, T-A07, T-A09 | 5h |
| T-A11 | 实现 CombatManager (战斗计算) | T-A01, T-A03, T-A09 | 5h |
| T-A12 | 实现 InventoryManager (背包系统) | T-A01, T-A03, T-A05 | 4h |
| T-A13 | 实现 ProgressionManager (角色成长) | T-A01, T-A03 | 3h |

#### 第三层: 配表制作任务（依赖 DataManager）

| ID | 任务 | Dependencies | 预估 |
|----|------|-------------|------|
| T-A14 | 制作 EnemyConfig SO 及首批敌人数据 (5 种) | T-A03 | 2h |
| T-A15 | 制作 SkillConfig SO 及首批技能数据 (8 个) | T-A03 | 2h |
| T-A16 | 制作 items.json 及首批物品数据 (20 种) | T-A03 | 2h |
| T-A17 | 制作 dungeon_floors.json 首批楼层配置 (5 层) | T-A03 | 1h |
| T-A18 | 制作 loot_tables.json 掉落配置 | T-A03 | 1h |
| T-A19 | 制作 level_exp.json 升级经验表 (20 级) | T-A03 | 0.5h |
| T-A20 | 制作 TalentConfig SO 及天赋树数据 | T-A03 | 2h |
| T-A21 | 制作 BuffConfig SO 及首批状态效果 | T-A03 | 1h |

#### 第四层: 场景与流程集成任务（依赖核心层）

| ID | 任务 | Dependencies | 预估 |
|----|------|-------------|------|
| T-A22 | 搭建 BootScene 启动流程 | T-A01 ~ T-A07 | 2h |
| T-A23 | 搭建 TitleScene 主菜单与存档选择 | T-A04, T-A05, T-A06 | 2h |
| T-A24 | 搭建 DungeonScene 核心游玩场景 | T-A08, T-A09, T-A10, T-A11, T-A12 | 4h |
| T-A25 | 搭建 LoadingScene 过渡场景 | T-A02, T-A05 | 1h |
| T-A26 | 搭建 ResultScene 结算画面 | T-A05, T-A13 | 1.5h |

#### 技术风险标注

| 任务 | 风险说明 |
|------|----------|
| T-A02 (Addressables) | 首次接入 Addressables 可能遇到打包路径和热加载的坑，建议分配有 Unity 资源管理经验的开发者，并早期建立 CI 验证流水线 |
| T-A08 (地牢生成) | BSP 和 RandomWalk 算法的参数调优需要大量 Playtest 迭代，建议预留 50% 额外 buffer 时间 |
| T-A11 (战斗计算) | 伤害公式的数值平衡需要策划配合，首版以框架正确性为目标，数值参数全部外置到配表便于热调 |
| T-A10 (回合制引擎) | 玩家输入等待与 AI 行动的异步交替是该系统最复杂的点，建议用协程 + 状态机实现，避免回调地狱 |

---

## Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[环境硬管控/阶段完结锁] 技术设计阶段已彻底结束。上下文缓存已满荷。
为避免在后续真正敲打代码时产生记忆污染或幻觉，强烈禁止 AI 自动越权开始编写业务代码。控制权交回人类主理人。

下一步：请强烈建议用户新开干净的 AI 对话 (Clear Context)，然后在全新的沙盘中直接呼叫 orchestrator：
oms-orch-dispatch {首选角色类别} {第一项的TaskID} 开始进行绝对安全的契约编程！
```
