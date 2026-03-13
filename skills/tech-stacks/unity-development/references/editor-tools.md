# Editor 自定义工具开发指南

## 目录
1. [开发规范](#开发规范)
2. [Custom Inspector](#custom-inspector)
3. [EditorWindow](#editorwindow)
4. [Property Drawer](#property-drawer)
5. [ScriptableObject 编辑器](#scriptableobject-编辑器)
6. [常用技巧](#常用技巧)

---

## 开发规范

### 文件组织

```
Assets/
├── Scripts/         # Runtime 代码
│   └── Player.cs
└── Editor/          # Editor 专用代码（不会打进构建包）
    ├── Inspectors/
    │   └── PlayerInspector.cs
    ├── Windows/
    │   └── LevelEditorWindow.cs
    └── Drawers/
        └── RangeWithStepDrawer.cs
```

**关键规则：**
- Editor 代码必须放在 `Editor/` 文件夹下，或使用 Assembly Definition 隔离
- 不要在 Runtime 代码中 `using UnityEditor` — 构建会失败
- 必须用 `#if UNITY_EDITOR` 包裹的场景：Runtime 代码中临时的编辑器辅助功能

### 命名约定

| 类型 | 命名模式 | 示例 |
|------|----------|------|
| Custom Inspector | `{TargetType}Inspector` | `PlayerInspector` |
| EditorWindow | `{Feature}Window` | `LevelEditorWindow` |
| Property Drawer | `{Attribute}Drawer` | `RangeWithStepDrawer` |

---

## Custom Inspector

### 基础模式

```csharp
using UnityEngine;
using UnityEditor;

// 目标 Runtime 类
public class EnemySpawner : MonoBehaviour
{
    public GameObject prefab;
    public int maxCount = 10;
    public float spawnInterval = 2f;
    public bool autoStart = true;
}

// Editor 自定义 Inspector
[CustomEditor(typeof(EnemySpawner))]
public class EnemySpawnerInspector : Editor
{
    private SerializedProperty _prefab;
    private SerializedProperty _maxCount;
    private SerializedProperty _spawnInterval;
    private SerializedProperty _autoStart;

    private void OnEnable()
    {
        // 使用 SerializedProperty 确保 Undo/Redo、多对象编辑、Prefab Override 正常工作
        _prefab = serializedObject.FindProperty("prefab");
        _maxCount = serializedObject.FindProperty("maxCount");
        _spawnInterval = serializedObject.FindProperty("spawnInterval");
        _autoStart = serializedObject.FindProperty("autoStart");
    }

    public override void OnInspectorGUI()
    {
        serializedObject.Update();

        EditorGUILayout.LabelField("Spawner Settings", EditorStyles.boldLabel);
        EditorGUILayout.PropertyField(_prefab);
        EditorGUILayout.PropertyField(_maxCount);

        // 条件显示：仅在 autoStart 开启时显示间隔设置
        EditorGUILayout.PropertyField(_autoStart);
        if (_autoStart.boolValue)
        {
            EditorGUI.indentLevel++;
            EditorGUILayout.PropertyField(_spawnInterval);
            EditorGUI.indentLevel--;
        }

        // 编辑器按钮
        EditorGUILayout.Space();
        if (GUILayout.Button("Spawn Now") && Application.isPlaying)
        {
            ((EnemySpawner)target).SpawnEnemy();
        }

        serializedObject.ApplyModifiedProperties();
    }
}
```

### 重要原则

1. **始终使用 SerializedProperty** — 不要直接访问 target 字段修改值，否则 Undo/Redo 和 Prefab Override 会失效
2. **Update + ApplyModifiedProperties** — 这对调用包裹了所有属性修改
3. **多对象编辑** — 添加 `[CanEditMultipleObjects]` 并使用 SerializedProperty，自动支持多选编辑

---

## EditorWindow

### 基础结构

```csharp
using UnityEngine;
using UnityEditor;

public class LevelEditorWindow : EditorWindow
{
    private string _levelName = "New Level";
    private int _width = 10;
    private int _height = 10;
    private Vector2 _scrollPos;

    [MenuItem("Tools/Level Editor")]
    public static void ShowWindow()
    {
        var window = GetWindow<LevelEditorWindow>("Level Editor");
        window.minSize = new Vector2(300, 400);
    }

    private void OnGUI()
    {
        // 标题
        EditorGUILayout.LabelField("Level Editor", EditorStyles.largeLabel);
        EditorGUILayout.Space(10);

        // 输入区域
        _levelName = EditorGUILayout.TextField("Level Name", _levelName);
        _width = EditorGUILayout.IntSlider("Width", _width, 1, 100);
        _height = EditorGUILayout.IntSlider("Height", _height, 1, 100);

        EditorGUILayout.Space();

        // 按钮
        using (new EditorGUILayout.HorizontalScope())
        {
            if (GUILayout.Button("Generate", GUILayout.Height(30)))
            {
                GenerateLevel();
            }
            if (GUILayout.Button("Clear", GUILayout.Height(30)))
            {
                ClearLevel();
            }
        }

        // 可滚动区域
        EditorGUILayout.Space();
        EditorGUILayout.LabelField("Log", EditorStyles.boldLabel);
        _scrollPos = EditorGUILayout.BeginScrollView(_scrollPos,
            GUILayout.Height(200));
        EditorGUILayout.HelpBox("Ready to generate.", MessageType.Info);
        EditorGUILayout.EndScrollView();
    }

    private void GenerateLevel()
    {
        Undo.RecordObject(this, "Generate Level");
        Debug.Log($"Generating {_levelName}: {_width}x{_height}");
    }

    private void ClearLevel()
    {
        Debug.Log("Level cleared");
    }
}
```

### UI Toolkit 版本（Unity 2021+推荐）

```csharp
using UnityEditor;
using UnityEngine.UIElements;

public class ModernEditorWindow : EditorWindow
{
    [MenuItem("Tools/Modern Editor")]
    public static void ShowWindow()
    {
        GetWindow<ModernEditorWindow>("Modern Editor");
    }

    public void CreateGUI()
    {
        // 加载 UXML 模板（可视化编辑器设计 UI）
        var visualTree = AssetDatabase.LoadAssetAtPath<VisualTreeAsset>(
            "Assets/Editor/ModernEditorWindow.uxml");
        visualTree?.CloneTree(rootVisualElement);

        // 或者纯代码构建
        var label = new Label("Hello UI Toolkit");
        var button = new Button(() => Debug.Log("Clicked!")) { text = "Click Me" };

        rootVisualElement.Add(label);
        rootVisualElement.Add(button);
    }
}
```

---

## Property Drawer

为自定义 Attribute 或 struct 提供编辑器绘制逻辑：

```csharp
// Runtime: 自定义属性
public class MinMaxRangeAttribute : PropertyAttribute
{
    public float Min;
    public float Max;

    public MinMaxRangeAttribute(float min, float max)
    {
        Min = min;
        Max = max;
    }
}

// Runtime: 使用
public class Enemy : MonoBehaviour
{
    [MinMaxRange(0, 100)]
    public Vector2 healthRange = new Vector2(20, 80);
}
```

```csharp
// Editor: Drawer
[CustomPropertyDrawer(typeof(MinMaxRangeAttribute))]
public class MinMaxRangeDrawer : PropertyDrawer
{
    public override void OnGUI(Rect position, SerializedProperty property,
        GUIContent label)
    {
        var range = attribute as MinMaxRangeAttribute;
        if (property.propertyType != SerializedPropertyType.Vector2)
        {
            EditorGUI.LabelField(position, label, new GUIContent("Use with Vector2"));
            return;
        }

        var value = property.vector2Value;
        float min = value.x;
        float max = value.y;

        EditorGUI.BeginProperty(position, label, property);
        position = EditorGUI.PrefixLabel(position, label);

        var minField = new Rect(position.x, position.y, 50, position.height);
        var slider = new Rect(position.x + 55, position.y,
            position.width - 110, position.height);
        var maxField = new Rect(position.xMax - 50, position.y,
            50, position.height);

        min = EditorGUI.FloatField(minField, min);
        EditorGUI.MinMaxSlider(slider, ref min, ref max, range.Min, range.Max);
        max = EditorGUI.FloatField(maxField, max);

        property.vector2Value = new Vector2(min, max);
        EditorGUI.EndProperty();
    }
}
```

---

## ScriptableObject 编辑器

ScriptableObject 是配置数据的最佳载体，配合 Custom Inspector 可以打造强大的数据编辑工具：

```csharp
// Runtime: 数据容器
[CreateAssetMenu(fileName = "WeaponData", menuName = "Game/Weapon Data")]
public class WeaponData : ScriptableObject
{
    public string weaponName;
    public Sprite icon;
    public float damage;
    public float attackSpeed;
    public AnimationClip attackAnimation;

    [TextArea(3, 5)]
    public string description;
}
```

```csharp
// Editor: 带预览的 Inspector
[CustomEditor(typeof(WeaponData))]
public class WeaponDataInspector : Editor
{
    public override void OnInspectorGUI()
    {
        serializedObject.Update();

        var iconProp = serializedObject.FindProperty("icon");
        var icon = (Sprite)iconProp.objectReferenceValue;

        // 图标预览
        if (icon != null)
        {
            GUILayout.BeginHorizontal();
            GUILayout.FlexibleSpace();
            var rect = GUILayoutUtility.GetRect(64, 64);
            EditorGUI.DrawPreviewTexture(rect, icon.texture);
            GUILayout.FlexibleSpace();
            GUILayout.EndHorizontal();
        }

        // 默认绘制所有属性
        DrawDefaultInspector();

        // DPS 预览
        var damage = serializedObject.FindProperty("damage").floatValue;
        var speed = serializedObject.FindProperty("attackSpeed").floatValue;
        if (speed > 0)
        {
            EditorGUILayout.Space();
            EditorGUILayout.HelpBox(
                $"DPS: {damage * speed:F1}", MessageType.Info);
        }

        serializedObject.ApplyModifiedProperties();
    }
}
```

---

## 常用技巧

### 1. Gizmos 可视化调试

```csharp
// 在 Scene 视图中绘制辅助图形
private void OnDrawGizmosSelected()
{
    Gizmos.color = Color.red;
    Gizmos.DrawWireSphere(transform.position, detectionRadius);

    Gizmos.color = Color.yellow;
    Gizmos.DrawRay(transform.position, transform.forward * attackRange);
}
```

### 2. Handles 交互编辑

```csharp
// Editor 脚本中：在 Scene 视图中添加可拖拽的控制柄
[CustomEditor(typeof(PatrolPath))]
public class PatrolPathEditor : Editor
{
    private void OnSceneGUI()
    {
        var path = (PatrolPath)target;
        for (int i = 0; i < path.waypoints.Count; i++)
        {
            EditorGUI.BeginChangeCheck();
            var newPos = Handles.PositionHandle(path.waypoints[i], Quaternion.identity);
            if (EditorGUI.EndChangeCheck())
            {
                Undo.RecordObject(path, "Move Waypoint");
                path.waypoints[i] = newPos;
            }
        }
    }
}
```

### 3. MenuItem 快捷操作

```csharp
// 添加菜单项和快捷键
[MenuItem("Tools/Clear PlayerPrefs %#d")] // Ctrl+Shift+D
private static void ClearPrefs()
{
    PlayerPrefs.DeleteAll();
    Debug.Log("PlayerPrefs cleared");
}

// 验证函数：菜单项灰色不可用的条件
[MenuItem("Tools/Reset Selected", true)]
private static bool ValidateReset()
{
    return Selection.activeGameObject != null;
}

[MenuItem("Tools/Reset Selected")]
private static void ResetSelected()
{
    Undo.RecordObject(Selection.activeGameObject.transform, "Reset Transform");
    Selection.activeGameObject.transform.SetPositionAndRotation(
        Vector3.zero, Quaternion.identity);
}
```
