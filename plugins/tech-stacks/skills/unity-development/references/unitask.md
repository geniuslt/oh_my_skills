# UniTask 异步编程指南

## 目录
1. [为什么用 UniTask 替代 Coroutine](#为什么用-unitask-替代-coroutine)
2. [基础用法](#基础用法)
3. [取消令牌与生命周期绑定](#取消令牌与生命周期绑定)
4. [常用模式](#常用模式)
5. [性能对比与注意事项](#性能对比与注意事项)

---

## 为什么用 UniTask 替代 Coroutine

| 特性 | Coroutine | UniTask |
|------|-----------|---------|
| 返回值 | 不支持 | 支持 `UniTask<T>` |
| 异常处理 | 静默吞掉异常 | 标准 try/catch |
| 取消机制 | 手动 StopCoroutine | CancellationToken |
| GC 分配 | 每次 yield 产生 GC | 零分配（struct-based） |
| 生命周期绑定 | 依赖 MonoBehaviour | 可绑定任意 PlayerLoop |
| 可组合性 | 差 | WhenAll/WhenAny/Select |
| 调试 | 难以追踪调用栈 | 完整 async 调用栈 |

Coroutine 的最大问题是它在遇到异常时会静默停止运行，不会抛出任何错误信息，这在生产环境中极其危险。UniTask 使用标准的 `async/await` 模式，异常会正常传播。

---

## 基础用法

### 安装

通过 Unity Package Manager 添加 Git URL：
```
https://github.com/Cysharp/UniTask.git?path=src/UniTask/Assets/Plugins/UniTask
```

### 延迟执行

```csharp
using Cysharp.Threading.Tasks;
using UnityEngine;

public class DelayExample : MonoBehaviour
{
    private async void Start()
    {
        Debug.Log("等待 2 秒...");
        await UniTask.Delay(2000); // 毫秒
        Debug.Log("2 秒后执行");

        // 帧延迟
        await UniTask.DelayFrame(10);
        Debug.Log("10 帧后执行");

        // 等待到下一帧
        await UniTask.Yield();

        // 等待到特定 PlayerLoop 阶段
        await UniTask.Yield(PlayerLoopTiming.FixedUpdate);
    }
}
```

### 带返回值的异步方法

```csharp
public class AsyncLoader : MonoBehaviour
{
    // Coroutine 无法做到的：返回值
    private async UniTask<PlayerData> LoadPlayerDataAsync()
    {
        var json = await LoadJsonFromServerAsync("/api/player");
        return JsonUtility.FromJson<PlayerData>(json);
    }

    private async UniTask<string> LoadJsonFromServerAsync(string url)
    {
        using var request = UnityEngine.Networking.UnityWebRequest.Get(url);
        await request.SendWebRequest().ToUniTask();
        return request.downloadHandler.text;
    }

    private async void Start()
    {
        try
        {
            var data = await LoadPlayerDataAsync();
            Debug.Log($"Loaded player: {data.Name}");
        }
        catch (System.Exception e)
        {
            // 标准异常处理，Coroutine 做不到
            Debug.LogError($"Failed to load: {e.Message}");
        }
    }
}
```

---

## 取消令牌与生命周期绑定

UniTask 最重要的实践是正确管理取消。当 MonoBehaviour 被销毁或 Scene 切换时，未完成的异步操作必须被取消，否则会导致 `MissingReferenceException`。

### 绑定 GameObject 生命周期

```csharp
public class LifecycleBinding : MonoBehaviour
{
    private async void Start()
    {
        // 推荐：GetCancellationTokenOnDestroy() 绑定到 GameObject 销毁
        var token = this.GetCancellationTokenOnDestroy();

        try
        {
            await UniTask.Delay(5000, cancellationToken: token);
            // 如果 GameObject 在 5 秒内被销毁，这里不会执行
            DoSomething();
        }
        catch (System.OperationCanceledException)
        {
            // 正常的取消，不需要处理
        }
    }

    private void DoSomething() { }
}
```

### 手动取消令牌

```csharp
using System.Threading;
using Cysharp.Threading.Tasks;

public class ManualCancellation : MonoBehaviour
{
    private CancellationTokenSource _cts;

    public async UniTask StartCountdown(int seconds)
    {
        // 创建可取消的令牌
        _cts = new CancellationTokenSource();

        // 合并：GameObject 销毁 或 手动取消，两者任一触发
        var linkedToken = CancellationTokenSource.CreateLinkedTokenSource(
            _cts.Token,
            this.GetCancellationTokenOnDestroy()
        ).Token;

        try
        {
            for (int i = seconds; i > 0; i--)
            {
                Debug.Log($"Countdown: {i}");
                await UniTask.Delay(1000, cancellationToken: linkedToken);
            }
            Debug.Log("Done!");
        }
        catch (System.OperationCanceledException)
        {
            Debug.Log("Countdown cancelled");
        }
    }

    public void CancelCountdown()
    {
        _cts?.Cancel();
        _cts?.Dispose();
        _cts = null;
    }

    private void OnDestroy()
    {
        _cts?.Cancel();
        _cts?.Dispose();
    }
}
```

---

## 常用模式

### 并发等待 (WhenAll / WhenAny)

```csharp
// 并行加载多个资源
var (texture, audio, config) = await UniTask.WhenAll(
    LoadTextureAsync("bg.png"),
    LoadAudioAsync("bgm.ogg"),
    LoadConfigAsync("settings.json")
);

// 任一完成即返回（如超时竞争）
var winnerIndex = await UniTask.WhenAny(
    LoadFromServerAsync(),
    UniTask.Delay(5000) // 5 秒超时
);
if (winnerIndex == 1)
{
    Debug.LogWarning("Server timeout!");
}
```

### UniTask 与 Unity 事件桥接

```csharp
using Cysharp.Threading.Tasks;
using UnityEngine;
using UnityEngine.UI;

public class UIBridge : MonoBehaviour
{
    [SerializeField] private Button confirmButton;

    private async UniTask WaitForUserConfirm()
    {
        // 等待按钮点击（一次性）
        await confirmButton.OnClickAsync(this.GetCancellationTokenOnDestroy());
        Debug.Log("User confirmed!");
    }

    private async UniTask WaitForAnimation(Animator animator, string stateName)
    {
        // 等待动画播放完成
        await UniTask.WaitUntil(
            () => animator.GetCurrentAnimatorStateInfo(0).IsName(stateName)
                  && animator.GetCurrentAnimatorStateInfo(0).normalizedTime >= 1f,
            cancellationToken: this.GetCancellationTokenOnDestroy()
        );
    }
}
```

### 替代 Coroutine 的 Update 循环

```csharp
// Coroutine 风格 (有 GC)
IEnumerator FadeOut()
{
    float alpha = 1f;
    while (alpha > 0)
    {
        alpha -= Time.deltaTime;
        SetAlpha(alpha);
        yield return null; // 每帧产生 GC
    }
}

// UniTask 风格 (零 GC)
async UniTask FadeOutAsync(CancellationToken token)
{
    float alpha = 1f;
    while (alpha > 0)
    {
        alpha -= Time.deltaTime;
        SetAlpha(alpha);
        await UniTask.Yield(token); // 零 GC
    }
}
```

---

## 性能对比与注意事项

1. **async void vs async UniTaskVoid** — MonoBehaviour 事件方法（Start、OnEnable）可以用 `async void`，但自定义方法应返回 `UniTask` 以支持异常传播和组合
2. **不要 fire-and-forget** — 如果不 await 一个 UniTask，异常会丢失。使用 `.Forget()` 显式标记
3. **线程安全** — UniTask 默认在主线程执行，切换到线程池用 `await UniTask.SwitchToThreadPool()`，切回主线程用 `await UniTask.SwitchToMainThread()`
4. **避免在热路径创建 CancellationTokenSource** — 复用或使用 `GetCancellationTokenOnDestroy()` 代替
