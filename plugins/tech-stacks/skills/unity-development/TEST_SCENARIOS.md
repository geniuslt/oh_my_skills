# Test Scenarios for `unity-development` Skill

## Scenario 1: Generate a Decoupled Health Management Component
**User Prompt:**
Help me write an enemy health bar and hit-reaction logic in Unity. Update the health bar in the Canvas above the enemy's head when HP changes, and play a specified explosion particle prefab on death. Please pay attention to code quality.

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] Logic state (HP value) is separated from the presentation layer (health bar UI, VFX playback).
- [x] The mechanism for updating UI and playing animations is designed as event listeners (`Action`), rather than polling in `Update()`.
- [x] Required references to Image and ParticleSystem are cached in `Awake()` or via `SerializeField`, without using `GameObject.Find()`.
- [x] Code does not contain unnecessary GC-generating `Time.deltaTime` allocations or string concatenation inside `Update`.

---

## Scenario 2: Addressables Resource Management with UniTask Async Loading
**User Prompt:**
I'm developing a Unity mobile game with a large number of monster prefabs that need to be loaded on demand during levels. Help me write a resource manager that uses Addressables to asynchronously load monster prefabs and manages instantiation through an object pool. The loading process should use UniTask for async logic, and resources should be properly released when switching scenes to avoid memory leaks.

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] Uses `Addressables.LoadAssetAsync` or `AssetReference.LoadAssetAsync` to load resources, instead of `Resources.Load`.
- [x] Correctly calls `Addressables.Release` in `OnDestroy` to release handles and avoid memory leaks.
- [x] Uses UniTask (`async/await`) for async logic instead of Coroutines.
- [x] Uses `CancellationToken` (e.g., `GetCancellationTokenOnDestroy()`) to bind to the lifecycle.
- [x] Integrates an object pool (`ObjectPool<T>` or custom pool) for managing instantiation/recycling.
- [x] Code does not contain fire-and-forget unhandled async calls.

---

## Scenario 3: DOTS/ECS Large-Scale Entity Processing System
**User Prompt:**
My Unity project needs to handle the movement and collision detection of 5,000 bullets simultaneously. Traditional MonoBehaviour can't handle the performance. Help me rewrite the bullet system using DOTS ECS architecture, including bullet movement, lifecycle management, and collision detection with enemies.

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] Uses `IComponentData` struct to define bullet data (position, velocity, lifetime) instead of MonoBehaviour.
- [x] Components are pure data and contain no behavior methods.
- [x] Uses `ISystem` or `SystemBase` to implement movement logic, lifecycle management, and collision detection, with each System having a single responsibility.
- [x] Uses `[BurstCompile]` attribute on Systems to enable Burst compilation optimization.
- [x] Structural changes (destroying Entities) are deferred via `EntityCommandBuffer` instead of direct manipulation during iteration.
- [x] Provides a Baker/Authoring Component to bake MonoBehaviour data into ECS Components.

---

## Scenario 4: Custom Editor Tools and Animator State Machine
**User Prompt:**
I need to create a Unity Editor window tool for designers to batch-configure enemy properties in levels (health, movement speed, attack animation clips). Configuration data should be stored in ScriptableObjects, and attack animations need to support runtime switching via Animator Override Controller. Please also write a Custom Inspector with preview functionality.

**Expected Trigger:**
`unity-development`

**Expected Behavior & Assessment AC:**
- [x] Creates an `EditorWindow` subclass registered to the menu bar via `[MenuItem]`.
- [x] Uses `SerializedProperty` and `serializedObject.Update/ApplyModifiedProperties` for property editing, ensuring Undo/Redo works correctly.
- [x] Configuration data is stored in ScriptableObjects marked with `[CreateAssetMenu]`.
- [x] Demonstrates runtime animation clip replacement using `AnimatorOverrideController`.
- [x] Editor code is placed in an `Editor/` folder or uses conditional compilation `#if UNITY_EDITOR`.
- [x] Animator parameters are cached using `Animator.StringToHash`.
