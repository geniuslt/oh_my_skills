---
name: "oms:unity-development"
description: 专门针对 Unity / C# 开发场景激活，涵盖架构规范、MonoBehaviour 生命周期最佳实践及游戏逻辑与表现分离原则。当用户要求编写 Unity 脚本、场景逻辑、组件通信或架构重构时激活。
globs: ["*.cs", "*.unity", "*.prefab", "*.asset", "Assets/**/*.cs"]
---

# Skill: unity-development

指导 AI Assistant 在生成 Unity 项目相关的 C# 脚本、系统和组件时，严格遵循高效、解耦以及高性能的开发规范。

## 使用方式

当对话中涉及 Unity 编辑器、C# 脚本、继承自 `MonoBehaviour` 的组件编写、游戏系统架构设计（如 ECS、MVC）时，请自动应用本最佳实践。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：明确列出该 Skill 适用的框架版本和必须遵守的代码底线。

- **框架/库版本**: Unity 2021+ / C# 9.0+
- **强制要求**:
  1. **表现与逻辑分离**: 游戏数据层（Model/Logic）与表现层（View/MonoBehaviour）必须分离，尽量不要将核心业务逻辑直接塞进 `Update`或UI 回调中。
  2. **避免逐帧调用高开销方法**: 严禁在 `Update()`、`FixedUpdate()` 中调用 `GetComponent<T>()`、`GameObject.Find()`、`FindObjectOfType<T>()` 或处理字符串拼接。所有需要的组件必须在 `Awake()` 或 `Start()` 中进行缓存。
  3. **生命周期规范**: 优先在 `Awake()` 中处理自身组件的寻址与初始化，在 `Start()` 中处理跨组件的依赖与初始化。
  4. **通信解耦**: 拒绝面条代码。跨模块通信优先使用基于事件驱动的观察者模式（Action / UnityEvent）或轻量级消息总线，避免大量 GameObject 互相硬引用。
  5. **对象池机制**: 对于频繁生成和销毁的物体（如子弹、特效），必须使用对象池 (Object Pool) 模式，禁止反复调用 `Instantiate` 和 `Destroy`。

---

## 执行步骤

### Step 1: 需求分析与架构敲定

- 明确当前组件或脚本在完整游戏架构中的定位。
- 确认是否真的需要继承自 `MonoBehaviour`。如果仅是纯数据计算类或管理器，使用标准的 C# 类 (POCO) 更好。

### Step 2: 依赖注入与缓存

- 思考该脚本需要引用哪些外部组件。
- 对于预制体内部组件，使用 `[SerializeField]` 让策划/美术在面板拖拽赋值，或者在 `Awake()` 内 `GetComponent` 缓存。
- 对于跨模块依赖，使用事件监听或单例/服务定位器。

### Step 3: 代码生成

- 产出清晰的 C# 代码。为关键的 public 字段添加 `[Tooltip]` 和 `[Header]` 等属性以利于 Inspector 面板的阅读。
- 将逻辑拆分成单一职责的 private 方法，而不是全部写在一个冗长的 `Update` 里。

---

## 注意事项

- 尽量避免产生 GC (垃圾回收)。例如在 `Update` 内使用 `foreach` 或者进行装箱拆箱操作都是不被推荐的。
- 永远不要信任 `Time.deltaTime` 会恒定，编写逻辑时务必考虑帧率波动的影响（如需稳定物理计算，请移步 `FixedUpdate` 和 `Time.fixedDeltaTime`）。
- **协程 (Coroutine)** 在大量使用时有性能开销并产生 GC，当仅需延迟执行或简单动画时，考虑使用 UniTask 或基于状态机的 `Update` 计数器。

---

## Few-Shot 最佳范例 (Examples)

> 💡 **提示**：AI 学东西最快的方式是看例子。提供一个正向范例（Good）和一个反向范例（Bad）。

### 🟢 正向范例 (Do)
```csharp
using UnityEngine;
using System;

// 逻辑层：与Unity API解耦的纯C#类
public class PlayerHealthLogic
{
    public float MaxHealth { get; private set; }
    public float CurrentHealth { get; private set; }
    
    // 通过事件与表现层通信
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
        
        if (CurrentHealth <= 0)
        {
            OnDeath?.Invoke();
        }
    }
}

// 表现层：仅负责收集输入和播放表现
public class PlayerHealthView : MonoBehaviour
{
    [Header("Settings")]
    [SerializeField] private float initialHealth = 100f;
    
    [Header("References")]
    [SerializeField, Tooltip("血条UI引用")] 
    private UnityEngine.UI.Image healthBarFill;

    private PlayerHealthLogic logic;

    private void Awake()
    {
        // 1. 初始化纯逻辑
        logic = new PlayerHealthLogic(initialHealth);
        
        // 2. 预先缓存组件并在内部绑定事件，避免 Update 轮询
        if (healthBarFill == null)
        {
            Debug.LogError("HealthBarFill is not assigned!", this);
        }
    }

    private void OnEnable()
    {
        logic.OnHealthChanged += UpdateHealthUI;
        logic.OnDeath += PlayDeathAnimation;
    }

    private void OnDisable()
    {
        logic.OnHealthChanged -= UpdateHealthUI;
        logic.OnDeath -= PlayDeathAnimation;
    }

    private void UpdateHealthUI(float healthPct)
    {
        if (healthBarFill != null)
        {
            healthBarFill.fillAmount = healthPct;
        }
    }

    private void PlayDeathAnimation()
    {
        // 播放死亡特效或动画
        gameObject.SetActive(false);
    }
    
    // 供外部碰撞体调用的受击接口
    public void ApplyDamage(float amount)
    {
        logic.TakeDamage(amount);
    }
}
```

### 🔴 反向范例 (Don't)
```csharp
using UnityEngine;
using UnityEngine.UI;

// 1. 数据、逻辑、UI 渲染重度耦合
public class BadPlayer : MonoBehaviour
{
    public float health = 100f;

    void Update()
    {
        // 2. 致命错误：在 Update 中逐帧调用昂贵的耗时操作 GameObject.Find 与 GetComponent
        Image hpBar = GameObject.Find("HPBar").GetComponent<Image>();
        hpBar.fillAmount = health / 100f;

        // 3. 致命错误：在循环中持续产生 GC (字符串拼接)
        Debug.Log("Current Health: " + health.ToString());

        if (health <= 0)
        {
            // 4. 不使用事件回调，而是硬编码寻找其他管理器
            GameObject.Find("GameManager").GetComponent<GameManager>().GameOver();
            Destroy(gameObject);
        }
    }
}
```

---

## 参考资料

- [Unity 性能优化官方指南](https://docs.unity3d.com/Manual/BestPracticeUnderstandingPerformanceInUnity.html)
- [C# 编码公约 (Microsoft)](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/coding-style/coding-conventions)

