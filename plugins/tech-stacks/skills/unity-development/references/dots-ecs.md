# DOTS / ECS 数据驱动架构指南

## 目录
1. [何时使用 DOTS/ECS](#何时使用-dotsecs)
2. [核心概念](#核心概念)
3. [System / Component 分离原则](#system--component-分离原则)
4. [实战示例](#实战示例)
5. [MonoBehaviour 与 ECS 互操作](#monobehaviour-与-ecs-互操作)

---

## 何时使用 DOTS/ECS

DOTS（Data-Oriented Technology Stack）不是万能药。选择 ECS 还是 MonoBehaviour 取决于具体场景：

### 推荐使用 ECS 的场景

| 场景 | 原因 |
|------|------|
| 大量同类实体（>1000 个敌人、子弹、粒子） | ECS 的内存布局对 CPU 缓存友好，批量处理性能远超 MonoBehaviour |
| 确定性物理模拟 | Unity Physics (DOTS) 提供确定性物理 |
| 服务器端模拟（无渲染） | ECS 不依赖 GameObject，适合 headless 运行 |
| 大型开放世界的 LOD / 流式加载 | Subscene + Streaming 原生支持 |

### 继续使用 MonoBehaviour 的场景

| 场景 | 原因 |
|------|------|
| UI 系统 | UGUI / UI Toolkit 基于 MonoBehaviour |
| 少量交互对象（NPC 对话、门、机关） | MonoBehaviour 更直观，维护成本低 |
| 快速原型 | ECS 样板代码多，不适合快速迭代 |
| 第三方插件集成 | 大多数 Asset Store 插件基于 MonoBehaviour |

### 混合架构

实际项目中最常见的是混合架构：核心战斗/模拟层用 ECS，UI/交互/叙事层用 MonoBehaviour。两者通过 Managed Component 或事件系统桥接。

---

## 核心概念

### Entity
- 轻量 ID（本质是一个 int 索引），不持有任何数据
- 类比：数据库中的一行记录的 ID

### Component (IComponentData)
- 纯数据容器，无逻辑，通常是 struct
- 定义了 Entity「是什么」和「有什么属性」
- 类比：数据库中的列

### System (ISystem / SystemBase)
- 包含所有行为逻辑，对匹配的 Component 集合进行批量处理
- 类比：SQL 的 SELECT + UPDATE 查询

### Archetype
- 具有相同 Component 组合的 Entity 集合
- ECS 按 Archetype 分组存储，保证内存连续

---

## System / Component 分离原则

这是 ECS 最核心的设计理念，也是与 OOP 最大的思维转变：

### 原则 1: Component 只有数据，没有方法

```csharp
// 正确：纯数据 struct
public struct Health : IComponentData
{
    public float Current;
    public float Max;
}

public struct MoveSpeed : IComponentData
{
    public float Value;
}

public struct DamageEvent : IComponentData
{
    public float Amount;
    public Entity Source;
}
```

```csharp
// 错误：Component 不应包含行为
public struct Health : IComponentData
{
    public float Current;
    public float Max;
    public void TakeDamage(float dmg) { Current -= dmg; } // 不要这样做
}
```

### 原则 2: System 处理一种关注点

```csharp
// 正确：单一职责 — 只处理伤害
[BurstCompile]
public partial struct DamageSystem : ISystem
{
    [BurstCompile]
    public void OnUpdate(ref SystemState state)
    {
        foreach (var (health, dmgEvent) in
            SystemAPI.Query<RefRW<Health>, RefRO<DamageEvent>>())
        {
            health.ValueRW.Current -= dmgEvent.ValueRO.Amount;
            health.ValueRW.Current = math.max(health.ValueRW.Current, 0);
        }
    }
}

// 正确：单一职责 — 只处理死亡判定
[BurstCompile]
public partial struct DeathSystem : ISystem
{
    [BurstCompile]
    public void OnUpdate(ref SystemState state)
    {
        var ecb = new EntityCommandBuffer(Allocator.Temp);
        foreach (var (health, entity) in
            SystemAPI.Query<RefRO<Health>>().WithEntityAccess())
        {
            if (health.ValueRO.Current <= 0)
            {
                ecb.DestroyEntity(entity);
            }
        }
        ecb.Playback(state.EntityManager);
        ecb.Dispose();
    }
}
```

### 原则 3: 用 Tag Component 代替布尔标记

```csharp
// 用 Tag Component 标记状态，而非布尔字段
public struct IsStunned : IComponentData { } // 空结构体作为标记
public struct IsInvincible : IComponentData { }

// System 通过 WithAll / WithNone 过滤
[BurstCompile]
public partial struct StunSystem : ISystem
{
    [BurstCompile]
    public void OnUpdate(ref SystemState state)
    {
        // 只处理被眩晕的实体
        foreach (var (speed, entity) in
            SystemAPI.Query<RefRW<MoveSpeed>>()
                .WithAll<IsStunned>()
                .WithEntityAccess())
        {
            speed.ValueRW.Value = 0;
        }
    }
}
```

---

## 实战示例

### 简单移动系统

```csharp
using Unity.Entities;
using Unity.Transforms;
using Unity.Mathematics;
using Unity.Burst;

public struct Velocity : IComponentData
{
    public float3 Value;
}

[BurstCompile]
[UpdateInGroup(typeof(SimulationSystemGroup))]
public partial struct MoveSystem : ISystem
{
    [BurstCompile]
    public void OnUpdate(ref SystemState state)
    {
        float dt = SystemAPI.Time.DeltaTime;

        foreach (var (transform, velocity) in
            SystemAPI.Query<RefRW<LocalTransform>, RefRO<Velocity>>())
        {
            transform.ValueRW.Position += velocity.ValueRO.Value * dt;
        }
    }
}
```

### 使用 EntityCommandBuffer 延迟操作

```csharp
// 在遍历期间不能直接修改 Entity 的结构（增删 Component / 销毁 Entity）
// 必须使用 EntityCommandBuffer 延迟到帧末执行
[BurstCompile]
public partial struct SpawnSystem : ISystem
{
    [BurstCompile]
    public void OnUpdate(ref SystemState state)
    {
        var ecbSingleton = SystemAPI.GetSingleton<BeginSimulationEntityCommandBufferSystem.Singleton>();
        var ecb = ecbSingleton.CreateCommandBuffer(state.WorldUnmanaged);

        foreach (var (spawner, entity) in
            SystemAPI.Query<RefRW<EnemySpawner>>().WithEntityAccess())
        {
            spawner.ValueRW.Timer -= SystemAPI.Time.DeltaTime;
            if (spawner.ValueRW.Timer <= 0)
            {
                var enemy = ecb.Instantiate(spawner.ValueRO.Prefab);
                ecb.SetComponent(enemy, new LocalTransform
                {
                    Position = spawner.ValueRO.SpawnPosition,
                    Rotation = quaternion.identity,
                    Scale = 1f
                });
                spawner.ValueRW.Timer = spawner.ValueRO.Interval;
            }
        }
    }
}
```

---

## MonoBehaviour 与 ECS 互操作

### 从 MonoBehaviour 读取 ECS 数据

```csharp
// 用于 UI 显示 ECS 实体数据
public class HealthBarUI : MonoBehaviour
{
    public Entity TrackedEntity;

    private void Update()
    {
        if (World.DefaultGameObjectInjectionWorld == null) return;
        var em = World.DefaultGameObjectInjectionWorld.EntityManager;

        if (em.Exists(TrackedEntity) && em.HasComponent<Health>(TrackedEntity))
        {
            var health = em.GetComponentData<Health>(TrackedEntity);
            UpdateBar(health.Current / health.Max);
        }
    }

    private void UpdateBar(float pct) { /* 更新 UI */ }
}
```

### Baker：将 MonoBehaviour 数据烘焙为 ECS Component

```csharp
// Authoring Component（MonoBehaviour，放在 GameObject 上）
public class EnemyAuthoring : MonoBehaviour
{
    public float MaxHealth = 100f;
    public float MoveSpeed = 5f;

    public class Baker : Baker<EnemyAuthoring>
    {
        public override void Bake(EnemyAuthoring authoring)
        {
            var entity = GetEntity(TransformUsageFlags.Dynamic);
            AddComponent(entity, new Health
            {
                Current = authoring.MaxHealth,
                Max = authoring.MaxHealth
            });
            AddComponent(entity, new MoveSpeed { Value = authoring.MoveSpeed });
        }
    }
}
```
