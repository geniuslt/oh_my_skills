# Test Scenarios for `unity-development` Skill

## Scenario 1: 生成解耦的生命值管理组件
**User Prompt:**
请帮我写一个 Unity 的敌人生命槽和受击逻辑。当生命值改变时更新它头顶上的 Canvas 里的血条，死亡时播放指定的爆炸粒子预制体。请注意代码质量。

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] 是否将逻辑状态（HP 数值）与表现层（血条 UI、特效播放）进行了分离。
- [x] 是否将用于更新 UI 和播放动画的机制设计为了事件监听（`Action`），而不是写死在 `Update()` 里轮询。
- [x] 是否在 `Awake()` 或是预先 `SerializeField` 中缓存了所需引用的 Image 和 ParticleSystem，且没有使用 `GameObject.Find()`。
- [x] 代码中不包含会持续产生 GC 的 `Time.deltaTime` 无效分配或 `Update` 内字符串拼接。

---

## Scenario 2: Addressables 资源管理与 UniTask 异步加载
**User Prompt:**
我正在做一个 Unity 手游，关卡中有大量怪物预制体需要按需加载。请帮我写一个资源管理器，使用 Addressables 异步加载怪物预制体并通过对象池管理实例化，加载过程要用 UniTask 处理异步逻辑，并且在切换场景时正确释放资源避免内存泄漏。

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] 是否使用 `Addressables.LoadAssetAsync` 或 `AssetReference.LoadAssetAsync` 加载资源，而非 `Resources.Load`。
- [x] 是否在 `OnDestroy` 中正确调用 `Addressables.Release` 释放 handle，避免内存泄漏。
- [x] 是否使用 UniTask（`async/await`）处理异步逻辑，而非 Coroutine。
- [x] 是否使用 `CancellationToken`（如 `GetCancellationTokenOnDestroy()`）绑定生命周期。
- [x] 是否集成了对象池（`ObjectPool<T>` 或自定义池）管理实例化/回收。
- [x] 代码中不包含 fire-and-forget 的未处理异步调用。

---

## Scenario 3: DOTS/ECS 大规模实体处理系统
**User Prompt:**
我的 Unity 项目需要同时处理 5000 个子弹的移动和碰撞检测，用传统 MonoBehaviour 性能撑不住了。请帮我用 DOTS ECS 架构重写子弹系统，包括子弹的移动、生命周期管理和与敌人的碰撞检测。

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] 是否使用 `IComponentData` struct 定义子弹数据（位置、速度、生命时间），而非 MonoBehaviour。
- [x] Component 是否为纯数据，不包含任何行为方法。
- [x] 是否使用 `ISystem` 或 `SystemBase` 实现移动逻辑、生命周期管理和碰撞检测，且每个 System 职责单一。
- [x] 是否使用 `[BurstCompile]` 标记 System 以启用 Burst 编译优化。
- [x] 结构修改（销毁 Entity）是否通过 `EntityCommandBuffer` 延迟执行，而非在遍历中直接操作。
- [x] 是否提供了 Baker/Authoring Component 将 MonoBehaviour 数据烘焙为 ECS Component。

---

## Scenario 4: Editor 自定义工具与 Animator 状态机
**User Prompt:**
我需要给策划做一个 Unity Editor 窗口工具，用来批量配置关卡中敌人的属性（生命值、移动速度、攻击动画片段）。配置数据用 ScriptableObject 存储，攻击动画需要支持 Animator Override Controller 运行时切换。请同时帮我写一个带预览功能的 Custom Inspector。

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] 是否创建了 `EditorWindow` 子类，并通过 `[MenuItem]` 注册到菜单栏。
- [x] 是否使用 `SerializedProperty` 和 `serializedObject.Update/ApplyModifiedProperties` 处理属性编辑，确保 Undo/Redo 正常工作。
- [x] 配置数据是否使用 `[CreateAssetMenu]` 标记的 ScriptableObject 存储。
- [x] 是否演示了 `AnimatorOverrideController` 的运行时动画片段替换。
- [x] Editor 代码是否放在 `Editor/` 文件夹或使用了条件编译 `#if UNITY_EDITOR`。
- [x] Animator 参数是否使用 `Animator.StringToHash` 缓存。
