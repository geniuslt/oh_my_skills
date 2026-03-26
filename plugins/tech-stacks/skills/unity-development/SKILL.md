---
name: oms-unity-development
description: Expert-level guidance for Unity and C# game development. Covers MonoBehaviour lifecycle, architecture design (MVC/ECS), performance optimization, Addressables asset management, UniTask async programming, DOTS/ECS data-driven architecture, Shader Graph/URP rendering pipeline, Animator/Playable API animation system, and Editor custom tool development. Activates when users write Unity C# scripts, design game system architecture, optimize performance, handle asset loading, write async logic, create Shaders, configure animation state machines, or develop Editor extension tools. Even if the user does not explicitly mention Unity, activate when keywords such as MonoBehaviour, ScriptableObject, Addressables, UniTask, DOTS, ECS, URP, Shader Graph, Animator Controller, Playable API, EditorWindow, Custom Inspector are involved.
globs: ["*.cs", "*.unity", "*.prefab", "*.asset", "*.shader", "*.shadergraph", "*.asmdef", "*.anim", "*.controller", "*.overrideController", "Assets/**/*.cs", "Packages/**/*.cs", "Editor/**/*.cs"]
---

# Skill: unity-development

Guide the AI Assistant to generate high-quality, high-performance, well-architected C# code in Unity projects.

## Applicable Scenarios

Automatically apply this specification when the conversation involves any of the following topics:
- MonoBehaviour component development and lifecycle management
- Game system architecture design (MVC, ECS, Service Locator)
- Performance optimization (GC avoidance, object pooling, batching)
- Addressables asset loading and memory management
- UniTask async programming (replacing Coroutine)
- DOTS/ECS data-driven architecture
- Shader Graph / URP rendering pipeline
- Animation system (Animator Controller / Playable API)
- Editor custom tools (Inspector / EditorWindow)

---

## Tech Stack & Constraints

- **Framework Version**: Unity 2021+ / C# 9.0+ / URP/HDRP
- **Core Principles**:

### 1. Separate Presentation from Logic
The game data layer (Model/Logic) and the presentation layer (View/MonoBehaviour) must be separated. Core business logic should not be written directly in `Update` or UI callbacks, but instead placed in pure C# classes that communicate with the presentation layer through events. The benefit is that logic can be unit tested independently without depending on the Unity engine runtime.

### 2. Avoid Per-Frame Expensive Calls
Calling `GetComponent<T>()`, `GameObject.Find()`, `FindObjectOfType<T>()`, or performing string concatenation in `Update()` / `FixedUpdate()` is prohibited. All references must be cached in `Awake()` / `Start()`. Reason: these methods called every frame generate significant GC pressure and traversal overhead, severely impacting frame rate.

### 3. Lifecycle Conventions
- `Awake()` — Self-component addressing and initialization
- `OnEnable()` — Subscribe to events
- `Start()` — Cross-component dependency initialization
- `OnDisable()` — Unsubscribe from events
- `OnDestroy()` — Release unmanaged resources

### 4. Decoupled Communication
Cross-module communication should prioritize event-driven patterns (`Action` / `UnityEvent`) or lightweight message buses, avoiding hard references between GameObjects. ScriptableObject can serve as a data-sharing channel.

### 5. Object Pooling
Frequently spawned/destroyed objects (bullets, effects, enemies) must use object pooling; repeated calls to `Instantiate` / `Destroy` are prohibited. Unity 2021+ provides the built-in `ObjectPool<T>`.

### 6. GC Optimization
- Avoid `foreach` in `Update` (use `for` loops)
- Avoid boxing/unboxing (`int` to `object`)
- Use `StringBuilder` or `string.Create` for string operations
- Cache `WaitForSeconds` and other YieldInstruction instances

---

## Advanced Topics Quick Reference

For detailed guides on the following topics, refer to the `references/` directory. When encountering related requirements, read the corresponding file for the complete specification.

| Topic | Reference File | When to Read |
|-------|---------------|--------------|
| Addressables Asset Management | `references/addressables.md` | Involving asset loading/unloading, AssetBundle, hot updates |
| UniTask Async Programming | `references/unitask.md` | Involving async operations, Coroutine replacement, cancellation tokens |
| DOTS/ECS Architecture | `references/dots-ecs.md` | Involving large-scale entity processing, data-driven design |
| Shader Graph / URP | `references/shader-urp.md` | Involving custom rendering, materials, post-processing effects |
| Animation System | `references/animation.md` | Involving animation state machines, Playable API, animation blending |
| Editor Tools | `references/editor-tools.md` | Involving custom Inspector, EditorWindow, tool development |

---

## Execution Steps

### Step 1: Requirements Analysis & Architecture Selection
- Clarify the component's role in the game architecture
- Determine whether MonoBehaviour is needed (use POCO or struct for pure data/computation classes)
- Consider DOTS/ECS for large-scale entity scenarios (>1000 objects of the same type)

### Step 2: Dependency Management & Caching
- Components within prefabs: assign via Inspector with `[SerializeField]` or cache with `GetComponent` in `Awake()`
- Cross-module dependencies: event listeners / Service Locator / ScriptableObject channels
- Asset loading: Addressables async loading, pay attention to reference counting

### Step 3: Code Generation
- Add `[Tooltip]` and `[Header]` attributes to public fields
- Split logic into single-responsibility private methods
- Prefer UniTask over Coroutine for async operations
- Place Editor-specific code in the `Editor/` folder or wrap with `#if UNITY_EDITOR`

---

## Notes

- Minimize GC: prohibit `foreach`, boxing/unboxing, and string concatenation inside `Update`
- Place physics calculations in `FixedUpdate`, use `Time.fixedDeltaTime`
- Coroutines have GC overhead when used heavily; prefer UniTask
- ScriptableObject as a configuration data container is preferable to MonoBehaviour singletons
- Use Assembly Definition (.asmdef) to manage compilation domains and speed up incremental compilation

---

## Few-Shot Examples

### Positive Example (Do)
```csharp
using UnityEngine;
using System;

// Logic layer: pure C# class decoupled from Unity API, independently testable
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

// Presentation layer: only responsible for collecting input and playing effects
public class PlayerHealthView : MonoBehaviour
{
    [Header("Settings")]
    [SerializeField] private float initialHealth = 100f;

    [Header("References")]
    [SerializeField, Tooltip("Health bar UI reference")]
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

### Negative Example (Don't)
```csharp
// Data, logic, and UI tightly coupled; expensive operations called every frame
public class BadPlayer : MonoBehaviour
{
    public float health = 100f;
    void Update()
    {
        // Find + GetComponent every frame — severe performance issue
        var hpBar = GameObject.Find("HPBar").GetComponent<UnityEngine.UI.Image>();
        hpBar.fillAmount = health / 100f;
        // String concatenation every frame — generates GC
        Debug.Log("Health: " + health.ToString());
        if (health <= 0)
        {
            GameObject.Find("GameManager").GetComponent<GameManager>().GameOver();
            Destroy(gameObject); // Not using object pool
        }
    }
}
```

---

## References

- [Unity Performance Optimization Official Guide](https://docs.unity3d.com/Manual/BestPracticeUnderstandingPerformanceInUnity.html)
- [C# Coding Conventions (Microsoft)](https://learn.microsoft.com/en-us/dotnet/csharp/fundamentals/coding-style/coding-conventions)
- [Addressables Official Documentation](https://docs.unity3d.com/Packages/com.unity.addressables@latest)
- [UniTask GitHub](https://github.com/Cysharp/UniTask)
- [Unity DOTS Official Documentation](https://docs.unity3d.com/Packages/com.unity.entities@latest)
