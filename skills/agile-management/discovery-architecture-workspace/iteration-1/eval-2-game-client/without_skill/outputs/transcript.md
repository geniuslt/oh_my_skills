# 2D Roguelike 技术架构设计文档

## 1. 项目概述

- **引擎**: Unity 2022 LTS
- **语言**: C#
- **类型**: 2D Roguelike（程序化地牢生成、回合制战斗、物品/背包系统、角色成长）
- **目标平台**: PC / Mobile（需确认）

---

## 2. 子系统模块划分

### 2.1 整体架构分层

```
┌─────────────────────────────────────────────────┐
│                 表现层 (View)                     │
│   UI / 2D Renderer / VFX / Audio                │
├─────────────────────────────────────────────────┤
│                 逻辑层 (Logic)                    │
│   GameFlow / Combat / Dungeon / Inventory / AI  │
├─────────────────────────────────────────────────┤
│                 数据层 (Data)                     │
│   ConfigManager / SaveManager / EventBus        │
├─────────────────────────────────────────────────┤
│                 框架层 (Framework)                │
│   ResourceManager / ObjectPool / FSM / Utility  │
└─────────────────────────────────────────────────┘
```

采用**分层架构 + 模块化设计**，逻辑层与表现层通过事件总线解耦，数据层提供统一的配置读取与存档接口，框架层封装通用能力。

### 2.2 子系统清单与职责

| 子系统 | 命名空间 | 核心职责 |
|--------|----------|----------|
| **GameCore** | `Game.Core` | 游戏生命周期、场景管理、全局状态机 |
| **DungeonGeneration** | `Game.Dungeon` | 程序化地牢生成、房间布局、走廊连接、Tile 管理 |
| **TurnSystem** | `Game.Turn` | 回合调度、行动点管理、回合事件广播 |
| **CombatSystem** | `Game.Combat` | 伤害计算、技能释放、Buff/Debuff、战斗结算 |
| **EntitySystem** | `Game.Entity` | 角色/怪物/NPC 实体管理、属性组件、状态机 |
| **InventorySystem** | `Game.Inventory` | 背包管理、物品拾取/使用/丢弃、装备槽位 |
| **ItemSystem** | `Game.Item` | 物品定义、效果执行、稀有度、词缀生成 |
| **ProgressionSystem** | `Game.Progression` | 经验值、等级、天赋树、永久解锁（Meta-progression） |
| **AISystem** | `Game.AI` | 怪物行为树/状态机、寻路、仇恨管理 |
| **UISystem** | `Game.UI` | UI 框架、面板管理、HUD、弹窗队列 |
| **AudioSystem** | `Game.Audio` | 音效/BGM 播放、音频池、音量控制 |
| **VFXSystem** | `Game.VFX` | 特效播放、Particle 池化、屏幕效果 |
| **InputSystem** | `Game.Input` | 输入抽象层、支持键鼠/手柄/触屏 |
| **SaveSystem** | `Game.Save` | 存档读写、存档版本迁移、云存档接口 |
| **ConfigSystem** | `Game.Config` | 配表加载、反序列化、热重载（Editor） |
| **ResourceSystem** | `Game.Resource` | 资源加载/卸载、Addressables 封装、对象池 |
| **EventSystem** | `Game.Event` | 全局事件总线、类型安全的事件订阅/分发 |
| **LocalizationSystem** | `Game.L10n` | 多语言文本、本地化资源切换 |

### 2.3 子系统依赖关系

```
GameCore
├── DungeonGeneration → ConfigSystem, ResourceSystem
├── TurnSystem → EventSystem
│   ├── CombatSystem → EntitySystem, ItemSystem, EventSystem
│   └── AISystem → EntitySystem, DungeonGeneration
├── EntitySystem → ConfigSystem, EventSystem
├── InventorySystem → ItemSystem, EventSystem, UISystem
├── ProgressionSystem → ConfigSystem, SaveSystem, EventSystem
├── UISystem → EventSystem, ResourceSystem
├── InputSystem (独立，仅广播事件)
├── SaveSystem → ConfigSystem
├── AudioSystem → ResourceSystem, EventSystem
└── VFXSystem → ResourceSystem, EventSystem
```

### 2.4 核心子系统详细设计

#### 2.4.1 DungeonGeneration（程序化地牢生成）

**生成算法**: BSP (Binary Space Partitioning) + 随机游走混合方案

```
生成流程:
1. BSP 递归分割区域 → 生成房间矩形
2. 随机游走连接走廊
3. 放置特殊房间（起始房、Boss 房、商店、宝藏房）
4. Tile 填充 → 根据规则自动选择 Tilemap 图块
5. 敌人/物品/陷阱 Spawn → 基于房间类型与难度曲线
```

**核心类**:
- `DungeonGenerator`: 入口，协调整个生成流程
- `BSPTree`: BSP 分割逻辑
- `RoomPlacer`: 房间放置与类型分配
- `CorridorBuilder`: 走廊连接
- `TileMapper`: Tile 规则映射与 Tilemap 填充
- `SpawnManager`: 实体放置（敌人、物品、陷阱）
- `DungeonData`: 纯数据结构，表示一个完整地牢

#### 2.4.2 TurnSystem（回合制系统）

```
回合流程:
1. TurnScheduler 按速度值排序实体行动队列
2. 当前实体获得行动权
   - 如果是玩家 → 等待 InputSystem 输入
   - 如果是怪物 → AISystem 决策
3. 执行行动（移动/攻击/使用物品/技能）
4. 结算 Buff/Debuff tick
5. 检查战斗结束条件
6. 推进到下一个实体
```

**核心类**:
- `TurnScheduler`: 行动队列管理，速度排序
- `TurnAction`: 行动基类（MoveAction, AttackAction, UseItemAction, SkillAction）
- `TurnContext`: 当前回合上下文数据

#### 2.4.3 CombatSystem（战斗系统）

**伤害公式**:
```
FinalDamage = (BaseDamage * SkillMultiplier + FlatBonus) * (1 - DamageReduction) * ElementMultiplier * CritMultiplier
```

**核心类**:
- `DamageCalculator`: 伤害计算管道，支持插入自定义修改器
- `BuffManager`: Buff/Debuff 管理，支持叠加、刷新、互斥规则
- `SkillExecutor`: 技能释放流程（前摇 → 判定 → 结算 → 后摇）
- `CombatEventLog`: 战斗日志记录

#### 2.4.4 EntitySystem（实体系统）

采用**组件化设计**（非 ECS，轻量组件模式）:

```
Entity
├── HealthComponent     → 生命值、护盾、死亡判定
├── AttributeComponent  → 力量、敏捷、智力等基础属性
├── MovementComponent   → 移动逻辑、碰撞检测
├── CombatComponent     → 攻击、防御、技能槽
├── InventoryComponent  → 背包（仅玩家）
├── AIComponent         → AI 行为（仅怪物/NPC）
├── AnimationComponent  → 动画状态驱动
└── BuffComponent       → Buff/Debuff 容器
```

#### 2.4.5 InventorySystem（背包系统）

- 固定格子数背包（可通过升级扩容）
- 物品堆叠（可堆叠物品有最大堆叠数）
- 装备槽位: 武器、护甲、头盔、饰品 x2、消耗品快捷栏 x3
- 支持拖拽排序、自动整理

#### 2.4.6 ProgressionSystem（角色成长）

**单局内成长（Roguelike 核心）**:
- 等级提升 → 选择 Perk（三选一）
- 装备获取与强化
- Buff 叠加

**跨局成长（Meta-progression）**:
- 永久货币（Soul / Crystal）
- 永久解锁: 新角色、新物品池、新地牢主题
- 永久升级: 初始属性加成、商店折扣

---

## 3. 配表方案设计

### 3.1 配表格式与工具链

| 环节 | 方案 |
|------|------|
| **编辑格式** | Excel (.xlsx) — 策划友好，支持多 sheet |
| **运行时格式** | JSON — Unity 原生支持 JsonUtility / Newtonsoft.Json |
| **转表工具** | 自研 Python 脚本或 ExcelToJson 开源工具，CI 集成自动转换 |
| **C# 数据类** | 自动生成（转表工具同时输出 C# POCO 类） |
| **版本控制** | Excel 源文件 + 生成的 JSON 均入 Git |

### 3.2 配表清单

#### 3.2.1 角色与属性

**CharacterConfig（角色配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 角色ID |
| name_key | string | 名称本地化Key |
| base_hp | int | 基础生命值 |
| base_atk | int | 基础攻击力 |
| base_def | int | 基础防御力 |
| base_speed | int | 基础速度 |
| move_range | int | 移动范围 |
| unlock_condition | string | 解锁条件表达式 |
| sprite_path | string | 立绘资源路径 |
| skill_ids | int[] | 初始技能ID列表 |

**LevelUpConfig（升级经验表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| level | int | 等级 |
| exp_required | int | 所需经验 |
| hp_growth | int | 生命成长 |
| atk_growth | int | 攻击成长 |
| def_growth | int | 防御成长 |

#### 3.2.2 物品与装备

**ItemConfig（物品配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 物品ID |
| name_key | string | 名称本地化Key |
| type | enum | 类型: Weapon/Armor/Consumable/Material/Key |
| rarity | enum | 稀有度: Common/Uncommon/Rare/Epic/Legendary |
| stackable | bool | 是否可堆叠 |
| max_stack | int | 最大堆叠数 |
| effect_id | int | 效果ID（关联 EffectConfig） |
| icon_path | string | 图标资源路径 |
| description_key | string | 描述本地化Key |
| sell_price | int | 售卖价格 |

**EquipmentConfig（装备配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| item_id | int | 关联 ItemConfig.id |
| slot | enum | 槽位: Weapon/Armor/Helmet/Accessory |
| atk_bonus | int | 攻击加成 |
| def_bonus | int | 防御加成 |
| hp_bonus | int | 生命加成 |
| speed_bonus | int | 速度加成 |
| special_effect_ids | int[] | 特殊效果ID列表 |
| required_level | int | 装备等级要求 |

**AffixConfig（词缀配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 词缀ID |
| name_key | string | 词缀名称 |
| type | enum | Prefix/Suffix |
| attribute | string | 影响属性名 |
| min_value | float | 最小值 |
| max_value | float | 最大值 |
| rarity_weight | dict | 各稀有度下的权重 |
| allowed_slots | enum[] | 可出现的装备槽位 |

#### 3.2.3 技能与效果

**SkillConfig（技能配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 技能ID |
| name_key | string | 名称本地化Key |
| type | enum | Active/Passive |
| target_type | enum | Self/Single/Area/Line |
| range | int | 施放范围 |
| area_size | int | 影响区域大小 |
| cooldown | int | 冷却回合数 |
| cost_type | enum | MP/HP/None |
| cost_value | int | 消耗值 |
| effect_ids | int[] | 效果ID列表 |
| animation_key | string | 动画Key |
| vfx_path | string | 特效资源路径 |

**EffectConfig（效果配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 效果ID |
| type | enum | Damage/Heal/Buff/Debuff/Teleport/Summon |
| value_base | float | 基础值 |
| value_scale | string | 缩放属性（如 "atk*1.5"） |
| duration | int | 持续回合数（0=即时） |
| tick_interval | int | 每N回合触发一次 |
| element | enum | 元素: Physical/Fire/Ice/Lightning/Poison/None |

#### 3.2.4 怪物与AI

**MonsterConfig（怪物配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 怪物ID |
| name_key | string | 名称Key |
| hp | int | 基础生命 |
| atk | int | 基础攻击 |
| def | int | 基础防御 |
| speed | int | 速度 |
| ai_type | enum | AI行为类型: Melee/Ranged/Support/Boss |
| skill_ids | int[] | 技能列表 |
| drop_group_id | int | 掉落组ID |
| exp_reward | int | 经验奖励 |
| sprite_path | string | 精灵路径 |
| elite_chance | float | 精英化概率 |

**DropGroupConfig（掉落组表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| group_id | int | 掉落组ID |
| item_id | int | 物品ID |
| weight | int | 权重 |
| min_count | int | 最小数量 |
| max_count | int | 最大数量 |

#### 3.2.5 地牢生成

**DungeonThemeConfig（地牢主题表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 主题ID |
| name_key | string | 主题名称 |
| tileset_path | string | Tileset 资源路径 |
| min_rooms | int | 最小房间数 |
| max_rooms | int | 最大房间数 |
| room_min_size | int | 房间最小尺寸 |
| room_max_size | int | 房间最大尺寸 |
| monster_pool_ids | int[] | 可出现的怪物ID池 |
| difficulty_curve | float | 难度曲线系数 |
| floor_count | int | 层数 |
| boss_id | int | Boss 怪物ID |

**RoomTemplateConfig（房间模板表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 模板ID |
| type | enum | Normal/Start/Boss/Shop/Treasure/Secret |
| layout_path | string | 预设布局文件路径（可选） |
| spawn_rules | string | 生成规则表达式 |
| trap_chance | float | 陷阱概率 |

#### 3.2.6 商店与经济

**ShopConfig（商店配置表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | 商品ID |
| item_id | int | 物品ID |
| price | int | 价格 |
| currency_type | enum | Gold/Soul/Crystal |
| stock | int | 库存数量（-1=无限） |
| refresh_type | enum | Never/PerFloor/PerRun |

**PerkConfig（天赋/Perk 表）**
| 字段 | 类型 | 说明 |
|------|------|------|
| id | int | PerkID |
| name_key | string | 名称 |
| description_key | string | 描述 |
| rarity | enum | 稀有度 |
| effect_ids | int[] | 效果ID列表 |
| icon_path | string | 图标路径 |
| tags | string[] | 标签（用于同类互斥/协同） |

### 3.3 配表加载架构

```csharp
// 配表管理器核心接口
public interface IConfigManager
{
    T GetConfig<T>(int id) where T : IConfig;
    List<T> GetAllConfigs<T>() where T : IConfig;
    void LoadAll();           // 启动时全量加载
    void Reload<T>();         // Editor 模式热重载
}

// 配表基类
public interface IConfig
{
    int Id { get; }
}

// 使用示例
var monster = ConfigManager.Instance.GetConfig<MonsterConfig>(1001);
```

**加载策略**:
- 游戏启动时全量加载所有配表到内存（Roguelike 配表体量通常不大）
- 使用 Dictionary<int, T> 做 O(1) 查询
- Editor 下支持热重载，修改 Excel → 一键转表 → 自动刷新内存

---

## 4. 资源管理策略

### 4.1 资源分类与目录结构

```
Assets/
├── _Project/                    # 项目资源根目录
│   ├── Prefabs/
│   │   ├── Characters/          # 角色预制体
│   │   ├── Monsters/            # 怪物预制体
│   │   ├── Items/               # 物品预制体
│   │   ├── VFX/                 # 特效预制体
│   │   ├── UI/                  # UI 预制体
│   │   └── Environment/         # 环境物件
│   ├── Sprites/
│   │   ├── Characters/          # 角色 Sprite Sheet
│   │   ├── Monsters/            # 怪物 Sprite Sheet
│   │   ├── Tilesets/            # 地图 Tileset
│   │   ├── Items/               # 物品图标
│   │   ├── UI/                  # UI 图片
│   │   └── VFX/                 # 特效序列帧
│   ├── Animations/              # 动画文件
│   ├── Audio/
│   │   ├── BGM/                 # 背景音乐
│   │   └── SFX/                 # 音效
│   ├── Configs/                 # 运行时配表（JSON）
│   ├── Scenes/                  # 场景文件
│   ├── Materials/               # 材质
│   └── Fonts/                   # 字体
├── _Project/Scripts/            # 代码目录
│   ├── Core/
│   ├── Dungeon/
│   ├── Combat/
│   ├── Entity/
│   ├── Inventory/
│   ├── Item/
│   ├── Turn/
│   ├── AI/
│   ├── UI/
│   ├── Audio/
│   ├── Config/
│   ├── Save/
│   ├── Resource/
│   ├── Event/
│   ├── Progression/
│   └── Utils/
└── ThirdParty/                  # 第三方插件
```

### 4.2 资源加载方案：Addressables

采用 **Unity Addressables** 作为资源管理核心方案。

**选择理由**:
- 统一的资源加载 API，与资源实际位置解耦
- 支持按需加载和异步加载
- 内置引用计数和卸载机制
- 为将来的 DLC / 热更新预留扩展空间

#### 4.2.1 Addressable Group 划分

| Group | 加载策略 | 包含内容 |
|-------|----------|----------|
| **Core** | 启动时常驻 | 核心预制体、通用 UI、字体、配表 |
| **Characters** | 选角时加载 | 角色 Sprite Sheet、动画、预制体 |
| **DungeonTheme_{N}** | 进入对应主题时加载 | Tileset、环境物件、主题BGM |
| **Monsters_{Theme}** | 随地牢主题加载 | 怪物 Sprite、动画、预制体 |
| **Items** | 启动时加载 | 物品图标、物品预制体（体量小） |
| **VFX** | 按需加载 | 特效预制体 |
| **Audio_BGM** | 按需加载 | BGM（流式播放） |
| **Audio_SFX** | 启动时加载 | 常用音效（体量小需常驻） |
| **UI_Panels** | 按需加载 | 各 UI 面板预制体 |

#### 4.2.2 ResourceManager 封装

```csharp
public class ResourceManager : Singleton<ResourceManager>
{
    // 同步/异步加载
    Task<T> LoadAssetAsync<T>(string address);

    // 实例化（自动引用计数）
    Task<GameObject> InstantiateAsync(string address, Transform parent = null);

    // 释放
    void Release(object asset);
    void ReleaseInstance(GameObject instance);

    // 按 Label 批量预加载
    Task PreloadByLabel(string label, Action<float> onProgress = null);

    // 卸载未使用的 Group
    void UnloadGroup(string groupName);
}
```

### 4.3 对象池策略

Roguelike 中大量实体频繁创建销毁（怪物、弹幕、特效、伤害数字），必须使用对象池。

```csharp
public class ObjectPool<T> where T : Component
{
    Queue<T> _pool;

    T Spawn(Vector3 position);    // 取出并激活
    void Despawn(T obj);          // 回收并隐藏
    void Prewarm(int count);     // 预热
    void Clear();                 // 清空
}

// 全局对象池管理
public class PoolManager : Singleton<PoolManager>
{
    ObjectPool<T> GetPool<T>(string prefabAddress);
    void DespawnAll();            // 切换楼层时全部回收
}
```

**池化对象清单**:
- 怪物实体
- 弹幕/投射物
- 特效（爆炸、受击、Buff 光环）
- 浮动伤害数字
- 地面掉落物
- Tile 装饰物

### 4.4 资源生命周期管理

```
游戏启动
  → 加载 Core Group（配表、通用资源）
  → 加载 Audio_SFX、Items

进入选角界面
  → 加载 Characters Group

开始一局游戏
  → 根据选择的地牢主题加载 DungeonTheme_{N}
  → 加载 Monsters_{Theme}
  → 预热对象池

楼层切换
  → 回收所有池化对象
  → 保留当前主题资源（同主题不重复加载）

主题切换（如从森林进入地下城）
  → 卸载旧主题 Group
  → 加载新主题 Group

游戏结束 / 返回主界面
  → 回收所有池化对象
  → 卸载 DungeonTheme / Monsters Group
  → 保留 Core / Items / Audio_SFX
```

### 4.5 Sprite 与图集管理

- 使用 **Sprite Atlas** 合图减少 Draw Call
- 按子系统分图集: `Atlas_Characters`, `Atlas_Monsters_{Theme}`, `Atlas_UI`, `Atlas_Items`, `Atlas_Tiles_{Theme}`
- Tilemap 使用 **Rule Tile** 实现自动地图拼接
- 角色/怪物动画使用 **Sprite Sheet** + Unity Animator
- 图集与 Addressable Group 对齐，避免交叉引用导致冗余加载

### 4.6 内存预算参考

| 资源类型 | 预估内存 | 备注 |
|----------|----------|------|
| 配表（全量） | ~2-5 MB | JSON 反序列化后的对象 |
| 当前主题 Tileset | ~5-10 MB | 一套 Tileset 含多个图集 |
| 角色 Sprite Sheet | ~2-3 MB | 单角色含所有动画帧 |
| 怪物 Sprites（当前主题） | ~5-10 MB | 约 8-15 种怪物 |
| UI 图集 | ~3-5 MB | |
| 物品图标图集 | ~2-3 MB | |
| 音效（常驻） | ~5-10 MB | |
| BGM（流式） | ~1-2 MB | 流式播放不占大内存 |
| 对象池预热 | ~5-10 MB | |
| **合计** | **~30-60 MB** | 2D 游戏内存友好 |

---

## 5. 关键技术决策摘要

| 决策项 | 方案 | 理由 |
|--------|------|------|
| 架构模式 | 分层架构 + 事件驱动 | 子系统解耦，易于扩展 |
| 地牢生成 | BSP + 随机游走 | 兼顾结构性与随机性 |
| 回合制调度 | 速度值优先队列 | 支持速度差异化的回合机制 |
| 实体设计 | 轻量组件模式 | 灵活组合，避免 ECS 过度工程 |
| 配表格式 | Excel 编辑 → JSON 运行时 | 策划友好 + 引擎原生支持 |
| 配表代码 | 自动生成 C# 类 | 减少手动维护成本，类型安全 |
| 资源加载 | Addressables | 统一 API，支持异步和按需加载 |
| 内存优化 | 对象池 + 按组加载/卸载 | 控制 GC 和峰值内存 |
| 图集策略 | Sprite Atlas 按主题/功能分组 | 减少 Draw Call，与加载生命周期对齐 |
| 存档格式 | JSON + AES 加密 | 简单可读（开发期），防篡改（发布期） |
| 事件系统 | 类型安全的 C# EventBus | 编译期检查，优于字符串事件 |
| AI 方案 | 行为树（轻量实现） | 扩展性好，适合多样化怪物行为 |

---

## 6. 风险与注意事项

1. **程序化生成的可玩性验证**: BSP 算法需要大量参数调优和 QA 测试，建议早期搭建快速迭代的生成器预览工具。
2. **配表膨胀**: 随着内容增长配表会变复杂，需要在转表工具中加入校验规则（ID 唯一性、外键引用完整性、数值区间检查）。
3. **Addressables 学习成本**: 团队需要理解 Group / Label / Profile 的概念，建议封装 ResourceManager 屏蔽底层细节。
4. **回合制性能**: 大量怪物同时存在时，AI 决策可能造成卡顿，需要限制单层怪物数量或分帧计算 AI。
5. **存档兼容性**: 版本迭代时配表结构变化需要存档迁移机制，建议存档带版本号并提前设计迁移管道。
