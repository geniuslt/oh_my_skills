# 动画系统指南

## 目录
1. [Animator Controller vs Playable API](#animator-controller-vs-playable-api)
2. [Animator Controller 最佳实践](#animator-controller-最佳实践)
3. [Playable API 使用场景与示例](#playable-api-使用场景与示例)
4. [性能优化](#性能优化)

---

## Animator Controller vs Playable API

| 特性 | Animator Controller | Playable API |
|------|---------------------|--------------|
| 适用场景 | 固定状态机（角色 Idle/Run/Jump） | 动态混合、程序化动画 |
| 编辑方式 | 可视化状态机编辑器 | 纯代码 |
| 运行时修改 | 困难（需重新构建状态机） | 灵活（随时增删节点） |
| 性能 | 中等（默认勾选 Apply Root Motion 有开销） | 高（可精确控制求值） |
| 学习曲线 | 低 | 高 |
| 适合的团队 | 美术/动画师驱动 | 程序员驱动 |
| GC 开销 | 低 | 需注意 Playable 生命周期 |

### 选型指导

- **角色基础动画**（走跑跳蹲攻击）→ Animator Controller
- **技能系统动画**（动态组合多段攻击动作）→ Playable API
- **过场动画/CutScene** → Timeline（基于 Playable API）
- **UI 动画** → DOTween 或 Animation Component（简单补间）
- **大量相似 NPC** → GPU Instancing + 简单 Animator 或自定义骨骼动画

---

## Animator Controller 最佳实践

### 状态机设计原则

1. **扁平化层级** — 避免超过 3 层 Sub-State Machine 嵌套，难以维护
2. **使用 Any State 谨慎** — Any State 到某状态的 Transition 会在每帧检查所有条件，状态多时性能差。考虑用代码 `CrossFade` 替代
3. **参数命名规范** — 使用 Hash 缓存参数名

```csharp
// 用 Hash 缓存 Animator 参数，避免每帧字符串查找
private static readonly int IsRunning = Animator.StringToHash("IsRunning");
private static readonly int Speed = Animator.StringToHash("Speed");
private static readonly int AttackTrigger = Animator.StringToHash("Attack");

private Animator _animator;

private void Awake()
{
    _animator = GetComponent<Animator>();
}

public void SetRunning(bool running)
{
    _animator.SetBool(IsRunning, running);
}

public void SetSpeed(float speed)
{
    _animator.SetFloat(Speed, speed);
}

public void PlayAttack()
{
    _animator.SetTrigger(AttackTrigger);
}
```

### Blend Tree 使用

```
推荐用 Blend Tree 处理连续动画过渡（而非离散 State Transition）：
- 2D Freeform Directional — 8 方向移动
- 1D — 速度渐变（Walk → Run → Sprint）
- 2D Simple Directional — 倾斜/瞄准
```

### Animator Override Controller

当多个角色共享相同的状态机结构但使用不同的动画片段时：

```csharp
// 运行时替换动画片段（如换武器时切换攻击动画）
[SerializeField] private AnimatorOverrideController swordOverride;
[SerializeField] private AnimatorOverrideController bowOverride;

public void EquipSword()
{
    _animator.runtimeAnimatorController = swordOverride;
}
```

---

## Playable API 使用场景与示例

### 基础：播放单个动画片段

```csharp
using UnityEngine;
using UnityEngine.Animations;
using UnityEngine.Playables;

public class SimplePlayable : MonoBehaviour
{
    [SerializeField] private AnimationClip clip;

    private PlayableGraph _graph;

    private void OnEnable()
    {
        _graph = PlayableGraph.Create("SimplePlayable");
        _graph.SetTimeUpdateMode(DirectorUpdateMode.GameTime);

        var output = AnimationPlayableOutput.Create(_graph, "Animation",
            GetComponent<Animator>());

        var clipPlayable = AnimationClipPlayable.Create(_graph, clip);
        output.SetSourcePlayable(clipPlayable);

        _graph.Play();
    }

    private void OnDisable()
    {
        if (_graph.IsValid())
        {
            _graph.Destroy();
        }
    }
}
```

### 进阶：动态混合多个动画

```csharp
using UnityEngine;
using UnityEngine.Animations;
using UnityEngine.Playables;

public class DynamicBlend : MonoBehaviour
{
    [SerializeField] private AnimationClip idleClip;
    [SerializeField] private AnimationClip[] attackClips;

    private PlayableGraph _graph;
    private AnimationMixerPlayable _mixer;

    private void OnEnable()
    {
        _graph = PlayableGraph.Create("DynamicBlend");
        var output = AnimationPlayableOutput.Create(_graph, "Anim",
            GetComponent<Animator>());

        // Mixer 允许运行时动态添加输入
        _mixer = AnimationMixerPlayable.Create(_graph, 1);
        output.SetSourcePlayable(_mixer);

        // 默认播放 Idle
        var idlePlayable = AnimationClipPlayable.Create(_graph, idleClip);
        _graph.Connect(idlePlayable, 0, _mixer, 0);
        _mixer.SetInputWeight(0, 1f);

        _graph.Play();
    }

    // 运行时动态添加攻击动画并混合
    public void PlayAttack(int attackIndex)
    {
        var attackPlayable = AnimationClipPlayable.Create(_graph,
            attackClips[attackIndex]);

        int inputIndex = _mixer.AddInput(attackPlayable, 0, 0f);

        // 渐变混合（实际项目中用 Coroutine/UniTask 做平滑过渡）
        for (int i = 0; i < _mixer.GetInputCount(); i++)
        {
            _mixer.SetInputWeight(i, i == inputIndex ? 1f : 0f);
        }
    }

    private void OnDisable()
    {
        if (_graph.IsValid()) _graph.Destroy();
    }
}
```

---

## 性能优化

### 1. Culling 设置

```
Animator 组件 Inspector 设置：
- Culling Mode = "Cull Completely" — 不可见时完全停止动画求值
- 注意：如果动画影响逻辑（如 Root Motion 控制位置），不要使用 Cull Completely
```

### 2. 减少骨骼数量

| 平台 | 推荐骨骼数 |
|------|-----------|
| 移动端 | 30-50 根 |
| PC/主机 | 50-100 根 |
| 背景 NPC | 15-25 根 |

### 3. Optimize Game Objects

在 Animator 的 Rig Import Settings 中勾选 "Optimize Game Objects"，将骨骼层级从 Transform 层级中移除，减少 Transform 同步开销。需要暴露特定骨骼（如手持武器挂点）时，添加到 "Extra Transforms to Expose" 列表。

### 4. 动画压缩

```
Animation Import Settings:
- Anim. Compression = "Optimal"
- Rotation Error / Position Error / Scale Error 根据视觉质量调整
- 移除不需要的 Scale 曲线（多数动画不需要 Scale）
```

### 5. 大量同类角色

- 使用 GPU Instancing + 顶点动画纹理（VAT）
- 或使用 DOTS Animation（Entities Graphics）
- 避免每个 NPC 都有独立的 Animator Controller 实例
