# Addressables 资源管理指南

## 目录
1. [核心概念](#核心概念)
2. [加载与卸载流程](#加载与卸载流程)
3. [引用计数与内存管理](#引用计数与内存管理)
4. [最佳实践](#最佳实践)
5. [常见陷阱](#常见陷阱)

---

## 核心概念

Addressables 是 Unity 官方推荐的资源管理系统，替代直接引用和 Resources.Load。它的核心优势：
- 资源按需加载，减少初始包体大小
- 统一的异步加载 API，无论资源在本地还是远端
- 自动化的依赖管理和引用计数
- 支持热更新（远程 AssetBundle）

### 何时使用 Addressables

| 场景 | 推荐方案 |
|------|----------|
| 场景中直接引用的预制体 | `[SerializeField]` 直接引用即可 |
| 按需加载的 UI 面板/关卡 | Addressables |
| 大量同类资源（武器皮肤、角色模型） | Addressables + Label 分组 |
| 需要热更新的资源 | Addressables Remote |
| 少量全局常驻配置 | ScriptableObject 直接引用 |

---

## 加载与卸载流程

### 异步加载资源

```csharp
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;

public class AddressableLoader : MonoBehaviour
{
    [SerializeField] private AssetReferenceGameObject enemyPrefabRef;

    private AsyncOperationHandle<GameObject> _loadHandle;

    // 推荐：使用 AssetReference，在编辑器中可视化配置
    public async void LoadEnemy()
    {
        _loadHandle = enemyPrefabRef.LoadAssetAsync<GameObject>();
        await _loadHandle.Task;

        if (_loadHandle.Status == AsyncOperationStatus.Succeeded)
        {
            Instantiate(_loadHandle.Result, transform.position, Quaternion.identity);
        }
    }

    // 通过字符串地址加载（灵活但缺少编译期检查）
    public async void LoadByAddress(string address)
    {
        var handle = Addressables.LoadAssetAsync<GameObject>(address);
        var prefab = await handle.Task;
        Instantiate(prefab);
        // 注意：handle 需要在不用时释放
    }

    private void OnDestroy()
    {
        // 必须释放 handle，否则内存泄漏
        if (_loadHandle.IsValid())
        {
            Addressables.Release(_loadHandle);
        }
    }
}
```

### 加载场景

```csharp
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;
using UnityEngine.ResourceManagement.ResourceProviders;

public class SceneLoader
{
    private AsyncOperationHandle<SceneInstance> _sceneHandle;

    public async void LoadScene(string sceneAddress)
    {
        _sceneHandle = Addressables.LoadSceneAsync(sceneAddress,
            UnityEngine.SceneManagement.LoadSceneMode.Additive);
        await _sceneHandle.Task;
    }

    public async void UnloadScene()
    {
        if (_sceneHandle.IsValid())
        {
            await Addressables.UnloadSceneAsync(_sceneHandle).Task;
        }
    }
}
```

### 批量加载（Label）

```csharp
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.AddressableAssets;
using UnityEngine.ResourceManagement.AsyncOperations;

public class BatchLoader : MonoBehaviour
{
    private AsyncOperationHandle<IList<GameObject>> _batchHandle;

    public async void LoadAllEnemies()
    {
        // 加载所有标记为 "enemies" Label 的资源
        _batchHandle = Addressables.LoadAssetsAsync<GameObject>(
            "enemies",
            prefab => { /* 每个资源加载完成时的回调 */ });

        IList<GameObject> results = await _batchHandle.Task;
        Debug.Log($"Loaded {results.Count} enemy prefabs");
    }

    private void OnDestroy()
    {
        if (_batchHandle.IsValid())
        {
            Addressables.Release(_batchHandle);
        }
    }
}
```

---

## 引用计数与内存管理

Addressables 使用引用计数管理内存。每次 `LoadAssetAsync` 增加引用计数，每次 `Release` 减少。当引用计数归零时，资源才会真正从内存中卸载。

### 黄金法则

```
每一次 LoadAssetAsync / InstantiateAsync 都必须对应一次 Release / ReleaseInstance
```

### 正确的引用管理模式

```csharp
public class ResourceManager
{
    private readonly Dictionary<string, AsyncOperationHandle> _loadedHandles = new();

    public async UniTask<T> LoadAsset<T>(string address) where T : Object
    {
        if (_loadedHandles.TryGetValue(address, out var existing))
        {
            // 已加载，直接返回（Addressables 内部会增加引用计数）
            return (T)existing.Result;
        }

        var handle = Addressables.LoadAssetAsync<T>(address);
        await handle.Task;
        _loadedHandles[address] = handle;
        return handle.Result;
    }

    public void ReleaseAsset(string address)
    {
        if (_loadedHandles.TryGetValue(address, out var handle))
        {
            Addressables.Release(handle);
            _loadedHandles.Remove(address);
        }
    }

    public void ReleaseAll()
    {
        foreach (var handle in _loadedHandles.Values)
        {
            Addressables.Release(handle);
        }
        _loadedHandles.Clear();
    }
}
```

---

## 最佳实践

1. **优先使用 `AssetReference`** 而非字符串地址 — 编辑器中可拖拽，有编译期检查
2. **按功能分组** — 将同一关卡/场景的资源放在一个 Group，减少加载请求数
3. **合理设置 Label** — 用 Label 组织逻辑分组（如 "level-1"、"enemies"、"ui"）
4. **预加载关键资源** — 在 Loading Screen 阶段预加载下一场景的资源
5. **监控内存** — 使用 `Addressables.GetDownloadSizeAsync()` 预估下载量
6. **Release 时机** — 切换场景时在 `OnDestroy` 中释放，不要在 `OnDisable` 中释放（可能被临时禁用）

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 忘记 Release handle | 内存泄漏，资源永不卸载 | 在 `OnDestroy` 中释放 |
| 在资源加载完成前访问 Result | NullReferenceException | 使用 `await` 或检查 Status |
| 混用 Resources.Load 和 Addressables | 资源重复加载，内存翻倍 | 全项目统一使用一种方案 |
| 频繁加载/卸载同一资源 | 性能抖动 | 使用缓存池管理 |
| AssetBundle 命名冲突 | 构建失败或加载错误 | 使用唯一的 Group 名称 |
