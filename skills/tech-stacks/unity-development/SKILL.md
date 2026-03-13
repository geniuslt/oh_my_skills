---
name: oms-unity-development
description: Unity 和 C# 游戏开发专家级指导。涵盖 MonoBehaviour 生命周期、架构设计（MVC/ECS）、性能优化、Addressables 资源管理、UniTask 异步编程、DOTS/ECS 数据驱动架构、Shader Graph/URP 渲染管线、Animator/Playable API 动画系统、以及 Editor 自定义工具开发。当用户编写 Unity C# 脚本、设计游戏系统架构、优化性能、处理资源加载、编写异步逻辑、创建 Shader、配置动画状态机、或开发 Editor 扩展工具时激活。即使用户未明确提及 Unity，只要涉及 MonoBehaviour、ScriptableObject、Addressables、UniTask、DOTS、ECS、URP、Shader Graph、Animator Controller、Playable API、EditorWindow、Custom Inspector 等关键词也应激活。
globs: ["*.cs", "*.unity", "*.prefab", "*.asset", "*.shader", "*.shadergraph", "*.asmdef", "*.anim", "*.controller", "*.overrideController", "Assets/**/*.cs", "Packages/**/*.cs", "Editor/**/*.cs"]
---

# Skill: unity-development

指导 AI Assistant 在 Unity 项目中生成高质量、高性能、架构清晰的 C# 代码。

## 适用场景

当对话涉及以下任何主题时，自动应用本规范：
- MonoBehaviour 组件编写与生命周期管理
- 游戏系统架构设计（MVC、ECS、Service Locator）
- 性能优化（GC 避免、对象池、批处理）
- Addressables 资源加载与内存管理
- UniTask 异步编程（替代 Coroutine）
- DOTS/ECS 数据驱动架构
- Shader Graph / URP 渲染管线
- 动画系统（Animator Controller / Playable API）
- Editor 自定义工具（Inspector / EditorWindow）

---

## 技术栈与约束

- **框架版本**: Unity 2021+ / C# 9.0+ / URP/HDRP
- **核心原则**:

### 1. 表现与逻辑分离
游戏数据层（Model/Logic）与表现层（View/MonoBehaviour）必须分离。核心业务逻辑不应直接写在 `Update` 或 UI 回调中，而应放在纯 C# 类中，通过事件与表现层通信。这样做的好处是逻辑可以独立单元测试，且不依赖 Unity 引擎运行。

### 2. 避免逐帧高开销调用
在 `Update()` / `FixedUpdate()` 中禁止调用 `GetComponent<T>()`、`GameObject.Find()`、`FindObjectOfType<T>()` 或进行字符串拼接。所有引用必须在 `Awake()` / `Start()` 中缓存。原因：这些方法每帧调用会产生大量 GC 和遍历开销，严重影响帧率。

### 3. 生命周期规范
- `Awake()` — 自身组件寻址与初始化
- `OnEnable()` — 订阅事件
- `Start()` — 跨组件依赖初始化
- `OnDisable()` — 取消事件订阅
- `OnDestroy()` — 释放非托管资源

### 4. 通信解耦
跨模块通信优先使用事件驱动（`Action` / `UnityEvent`）或轻量级消息总线，避免 GameObject 之间硬引用。ScriptableObject 可作为数据共享通道。

### 5. 对象池
频繁生成/销毁的物体（子弹、特效、敌人）必须使用对象池，禁止反复调用 `Instantiate` / `Destroy`。Unity 2021+ 可使用内置 `ObjectPool<T>`。

### 6. GC 优化
- `Update` 中避免 `foreach`（使用 `for` 循环）
- 避免装箱拆箱（`int` 转 `object`）
- 字符串操作使用 `StringBuilder` 或 `string.Create`
- 缓存 `WaitForSeconds` 等 YieldInstruction

---

## 进阶主题速查

以下主题的详细指南请参阅 `references/` 目录。在遇到相关需求时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Addressables 资源管理 | `references/addressables.md` | 涉及资源加载/卸载、AssetBundle、热更新 |
| UniTask 异步编程 | `references/unitask.md` | 涉及异步操作、替代 Coroutine、取消令牌 |
| DOTS/ECS 架构 | `references/dots-ecs.md` | 涉及大规模实体处理、数据驱动设计 |
| Shader Graph / URP | `references/shader-urp.md` | 涉及自定义渲染、材质、后处理效果 |
| 动画系统 | `references/animation.md` | 涉及动画状态机、Playable API、动画混合 |
| Editor 工具 | `references/editor-tools.md` | 涉及自定义 Inspector、EditorWindow、工具开发 |

---

## 执行步骤

### Step 1: 需求分析与架构选型
- 明确组件在游戏架构中的定位
- 判断是否需要 MonoBehaviour（纯数据/计算类用 POCO 或 struct）
- 大规模实体场景（>1000 个同类对象）考虑 DOTS/ECS

### Step 2: 依赖管理与缓存
- 预制体内部组件：`[SerializeField]` 面板赋值或 `Awake()` 中 `GetComponent` 缓存
- 跨模块依赖：事件监听 / Service Locator / ScriptableObject 通道
- 资源加载：Addressables 异步加载，注意引用计数

### Step 3: 代码生成
- 为 public 字段添加 `[Tooltip]` 和 `[Header]` 属性
- 逻辑拆分为单一职责的 private 方法
- 异步操作优先使用 UniTask 而非 Coroutine
- Editor 专用代码放入 `Editor/` 文件夹或用 `#if UNITY_EDITOR` 包裹

---

## 注意事项

- 尽量避免 GC：`Update` 内禁止 `foreach`、装箱拆箱、字符串拼接
- 物理计算放 `FixedUpdate`，使用 `Time.fixedDeltaTime`
- Coroutine 在大量使用时有 GC 开销，优先 UniTask
- ScriptableObject 作为配置数据容器优于 MonoBehaviour 单例
- Assembly Definition (.asmdef) 管理编译域，加速增量编译

---

## Few-Shot 范例

### 正向范例 (Do)
```csharp
using UnityEngine;
using System;

// 逻辑层：与 Unity API 解耦的纯 C# 类，可独立测试
public class PlayerHealthLogic
{
    public float MaxHealth { get; private set; }
    public float CurrentHealth { get; private set; }

    public event Action<float> OnHealthChanged;
    public event Action OnDeath;

    public PlayerHealthLogic(float maxHealth)
    {
        MaxHealth = maxHealth;
        CurrentHealth = maxHealth;
    }

    public void TakeDamage(float damage)
    {
        CurrentHealth = Mathf.Clamp(CurrentHealth - damage, 0, MaxHealth);
        OnHealthChanged?.Invoke(CurrentHealth / MaxHealth);
        if (CurrentHealth <= 0) OnDeath?.Invoke();
    }
}

// 表现层：仅负责收集输入和播放表现
public class PlayerHealthView : MonoBehaviour
{
    [Header("Settings")]
    [SerializeField] private float initialHealth = 100f;

    [Header("References")]
    [SerializeField, Tooltip("血条 UI 引用")]
    private UnityEngine.UI.Image healthBarFill;

    private PlayerHealthLogic _logic;

    private void Awake()
    {
        _logic = new PlayerHealthLogic(initialHealth);
    }

    private void OnEnable()
    {
        _logic.OnHealthChanged += UpdateHealthUI;
        _logic.OnDeath += HandleDeath;
    }

    private void OnDisable()
    {
        _logic.OnHealthChanged -= UpdateHealthUI;
        _logic.OnDeath -= HandleDeath;
    }

    private void UpdateHealthUI(float pct) => healthBarFill.fillAmount = pct;
    private void HandleDeath() => gameObject.SetActive(false);
    public void ApplyDamage(float amount) => _logic.TakeDamage(amount);
}
```

### 反向范例 (Don't)
```csharp
// 数据、逻辑、UI 重度耦合，逐帧调用昂贵操作
public class BadPlayer : MonoBehaviour
{
    public float health = 100f;
    void Update()
    {
        // 每帧 Find + GetComponent — 严重性能问题
        var hpBar = GameObject.Find("HPBar").GetComponent<UnityEngine.UI.Image>();
        hpBar.fillAmount = health / 100f;
        // 每帧字符串拼接 — 产生 GC
        Debug.Log("Health: " + health.ToString());
        if (health <= 0)
        {
            GameObject.Find("GameManager").GetComponent<GameManager>().GameOver();
            Destroy(gameObject); // 未使用对象池
        }
    }
}
```

---

## 参考资料

- [Unity 性能优化官方指南](https://docs.unity3d.com/Manual/BestPracticeUnderstandingPerformanceInUnity.html)
- [C# 编码公约 (Microsoft)](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/coding-style/coding-conventions)
- [Addressables 官方文档](https://docs.unity3d.com/Packages/com.unity.addressables@latest)
- [UniTask GitHub](https://github.com/Cysharp/UniTask)
- [Unity DOTS 官方文档](https://docs.unity3d.com/Packages/com.unity.entities@latest)
