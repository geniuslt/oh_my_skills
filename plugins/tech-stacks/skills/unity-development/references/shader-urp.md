# Shader Graph / URP 渲染管线指南

## 目录
1. [URP 基础与管线选择](#urp-基础与管线选择)
2. [Shader Graph 编写原则](#shader-graph-编写原则)
3. [性能友好的 Shader 编写](#性能友好的-shader-编写)
4. [常用 Shader 模式](#常用-shader-模式)
5. [代码 Shader 与 Shader Graph 选型](#代码-shader-与-shader-graph-选型)

---

## URP 基础与管线选择

| 管线 | 适用场景 | 特点 |
|------|----------|------|
| URP (Universal) | 移动端、VR、中低端 PC | 性能优先，单 Pass 前向渲染 |
| HDRP (High Definition) | 高端 PC、主机 | 画质优先，延迟渲染 |
| Built-in | 旧项目维护 | 不推荐新项目使用 |

URP 核心优势：
- SRP Batcher 自动合批，减少 Draw Call
- 可编程的 Render Feature，灵活扩展后处理
- Shader Graph 可视化编辑

---

## Shader Graph 编写原则

### 节点使用规范

1. **避免过长的节点链** — 超过 15 个节点的计算链应拆分为 Sub Graph
2. **使用 Keyword** — 通过 Boolean/Enum Keyword 控制功能变体，而非创建多个 Shader
3. **Preview 驱动** — 每添加几个节点就预览效果，避免最后调试困难
4. **命名规范** — Property 名称使用 `_CamelCase`（如 `_BaseColor`、`_EmissionIntensity`）

### Sub Graph 复用

将常用的计算逻辑封装为 Sub Graph，例如：
- UV 变换（平移、旋转、缩放）
- 法线混合
- 菲涅尔边缘光
- 溶解效果噪声

### 材质属性最佳实践

```
// C# 中设置材质属性时使用 ID 缓存，避免每帧字符串查找
private static readonly int BaseColorProp = Shader.PropertyToID("_BaseColor");
private static readonly int EmissionProp = Shader.PropertyToID("_EmissionColor");

material.SetColor(BaseColorProp, newColor);
material.SetColor(EmissionProp, emissionColor);
```

---

## 性能友好的 Shader 编写

### 移动端关键指标

| 指标 | 目标值 | 说明 |
|------|--------|------|
| 片元着色器指令数 | < 50 | Frame Debugger 查看 |
| 纹理采样数 | < 4 | 越少越好 |
| 数学精度 | half 优先 | 移动端 half 比 float 快 2 倍 |
| Overdraw | 最小化 | 半透明物体严格控制数量和面积 |

### 性能优化清单

1. **使用 half 精度** — 颜色、UV、法线用 `half`，位置用 `float`
2. **避免分支** — GPU 并行架构下 `if/else` 代价高，用 `lerp` / `step` 替代
3. **减少纹理采样** — 多通道打包到一张纹理（R=金属度, G=粗糙度, B=AO, A=高度）
4. **禁用不需要的特性** — 不用法线贴图就关掉 Normal Map
5. **LOD 变体** — 远距离使用简化 Shader（去掉细节纹理、法线贴图）

### HLSL 代码 Shader 性能要点

```hlsl
// 好：使用 half 精度，减少寄存器压力
half4 frag(Varyings input) : SV_Target
{
    half4 baseColor = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv);
    half3 normal = UnpackNormal(SAMPLE_TEXTURE2D(_BumpMap, sampler_BumpMap, input.uv));
    half metallic = SAMPLE_TEXTURE2D(_MetallicMap, sampler_MetallicMap, input.uv).r;

    // 用 step/lerp 替代 if
    half rim = 1.0h - saturate(dot(normal, input.viewDir));
    half rimMask = step(0.5h, rim);

    return baseColor * lerp(1.0h, _RimColor, rimMask);
}
```

```hlsl
// 坏：使用 float 精度，分支判断
float4 frag(Varyings input) : SV_Target
{
    float4 baseColor = SAMPLE_TEXTURE2D(_BaseMap, sampler_BaseMap, input.uv);
    float rim = 1.0 - dot(normalize(input.normal), normalize(input.viewDir));

    // 避免：GPU 上的分支很昂贵
    if (rim > 0.5)
        return baseColor * _RimColor;
    else
        return baseColor;
}
```

---

## 常用 Shader 模式

### 溶解效果

```
核心节点链（Shader Graph）：
Noise (Simple/Gradient) → Step (threshold = _DissolveAmount) → Alpha Clip
可选：在溶解边缘叠加 Emission 颜色产生燃烧效果
```

### 描边效果（Outline）

两种常见方案：
1. **法线外扩** — 第二个 Pass 沿法线方向膨胀顶点，渲染纯色。简单但在硬边缘断裂
2. **后处理描边** — Render Feature 中对深度/法线进行 Sobel 边缘检测。全局统一但有性能开销

### 水面效果

```
关键要素：
- 顶点动画：Gerstner 波叠加
- 深度渐变：采样 _CameraDepthTexture 计算水深
- 折射：屏幕空间 UV 偏移
- 泡沫：深度阈值 + 噪声
```

---

## 代码 Shader 与 Shader Graph 选型

| 选择 Shader Graph | 选择代码 Shader |
|-------------------|-----------------|
| 快速原型和迭代 | 需要极致性能控制 |
| 美术人员主导 | 多 Pass 渲染（描边、毛发） |
| 标准 PBR 变体 | 自定义光照模型 |
| 简单后处理效果 | Compute Shader |
| URP/HDRP 内置节点满足需求 | 需要访问底层渲染 API |

两者可以混合使用：Shader Graph 生成的 .shadergraph 最终也编译为 HLSL，可以在 Custom Function Node 中嵌入手写 HLSL 代码。
