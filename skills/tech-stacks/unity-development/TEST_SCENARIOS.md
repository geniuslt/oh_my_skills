# Test Scenarios for `unity-development` Skill

## Scenario 1: 生成解耦的生命值管理组件
**User Prompt:**
请帮我写一个 Unity 的敌人生命槽和受击逻辑。当生命值改变时更新它头顶上的 Canvas 里的血条，死亡时播放指定的爆炸粒子预制体。请注意代码质量。

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] 是否将逻辑状态（HP数值）与表现层（血条UI、特效播放）进行了分离。
- [x] 是否将用于更新 UI 和播放动画的机制设计为了事件监听（`Action`），而不是写死在 `Update()` 里轮询。
- [x] 是否在 `Awake()` 或是预先 `SerializeField` 中缓存了所需引用的 Image 和 ParticleSystem，且没有使用 `GameObject.Find()`。
- [x] 代码中不包含会持续产生 GC 的 `Time.deltaTime` 无效分配或 `Update` 内字符串拼接。
