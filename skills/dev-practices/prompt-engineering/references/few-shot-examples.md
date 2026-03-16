# Few-Shot 范例库

本文件为 `oms-prompt-engineering` Skill 的参考资料，提供不同场景下的 Few-Shot 编写模式和示例。

---

## Few-Shot 基本原则

### 何时使用 Few-Shot

| 场景 | 是否需要 | 原因 |
|------|---------|------|
| 输出格式严格（JSON/XML） | 必须 | 示例比描述更准确 |
| 风格/语气要求特殊 | 必须 | 语气难以用文字描述 |
| 分类/标注任务 | 强烈推荐 | 示例定义了类别边界 |
| 简单问答 | 不需要 | 增加 token 消耗无收益 |
| 代码生成 | 推荐 | 减少格式偏差 |

### 编写规则

1. **数量**：简单任务 1 个、中等任务 2 个、复杂任务 3 个（超过 3 个收益递减）
2. **代表性**：覆盖常见情况 + 至少 1 个边界情况
3. **一致性**：所有样例格式完全一致
4. **标签隔离**：使用 XML 标签（`<example>`, `<input>`, `<output>`）包裹
5. **正反配对**：如需强调禁忌，提供反面样例并标注原因

---

## 模式 1: 格式化输出

适用于需要模型按严格 JSON/XML 格式输出的场景。

```xml
<instruction>
分析用户评论的情感倾向，按以下 JSON 格式输出。
</instruction>

<output_schema>
{
  "sentiment": "positive | negative | neutral",
  "confidence": 0.0-1.0,
  "keywords": ["关键词1", "关键词2"],
  "reason": "判断理由（一句话）"
}
</output_schema>

<example>
<input>这家店的咖啡太好喝了，环境也超棒，下次还来！</input>
<output>
{
  "sentiment": "positive",
  "confidence": 0.95,
  "keywords": ["好喝", "超棒", "还来"],
  "reason": "用户对产品和环境均表达了明确的正面评价，并表示会复购"
}
</output>
</example>

<example>
<input>一般般吧，咖啡还行但是服务态度不太好。</input>
<output>
{
  "sentiment": "neutral",
  "confidence": 0.65,
  "keywords": ["一般般", "还行", "不太好"],
  "reason": "用户对产品持中性评价，对服务有轻微不满，整体倾向中性"
}
</output>
</example>
```

---

## 模式 2: 分类标注

适用于文本分类、意图识别等任务。

```xml
<instruction>
判断用户消息的意图类别。只输出类别名，不要解释。
可选类别: 查询订单 | 退换货 | 投诉 | 咨询产品 | 其他
</instruction>

<example>
<input>我上周买的鞋子有点小，能换一双大一号的吗？</input>
<output>退换货</output>
</example>

<example>
<input>你们家那个蓝色的背包还有货吗？</input>
<output>咨询产品</output>
</example>

<example>
<input>我的快递单号是 SF123456，到哪了？</input>
<output>查询订单</output>
</example>
```

---

## 模式 3: 代码生成

适用于生成特定格式代码的场景。

```xml
<instruction>
根据用户描述，生成 TypeScript 类型定义。只输出代码，不要解释。
</instruction>

<example>
<input>用户信息，包含姓名、邮箱、年龄（可选）和角色列表</input>
<output>
interface User {
  name: string;
  email: string;
  age?: number;
  roles: string[];
}
</output>
</example>

<example>
<input>API 响应，包含状态码、消息、数据（泛型）和时间戳</input>
<output>
interface ApiResponse<T> {
  statusCode: number;
  message: string;
  data: T;
  timestamp: string;
}
</output>
</example>
```

---

## 模式 4: 正反对比

适用于需要强调质量标准的场景。

```xml
<instruction>
为给定的函数编写 JSDoc 注释。遵循以下标准。
</instruction>

<good_example>
<input>function calculateDiscount(price: number, rate: number): number</input>
<output>
/**
 * 计算折扣后的价格。
 *
 * @param price - 商品原价（单位：元），必须 > 0
 * @param rate - 折扣率，范围 0-1（如 0.8 表示 8 折）
 * @returns 折扣后的价格，保留 2 位小数
 * @throws {RangeError} 当 price <= 0 或 rate 不在 0-1 范围时
 *
 * @example
 * calculateDiscount(100, 0.8) // 返回 80.00
 */
</output>
</good_example>

<bad_example>
<input>function calculateDiscount(price: number, rate: number): number</input>
<output>
/**
 * 计算折扣
 */
</output>
<reason>缺少参数说明、返回值说明、边界条件和使用示例</reason>
</bad_example>
```

---

## 模式 5: 多步推理（CoT + Few-Shot）

适用于复杂分析任务，结合思维链和 Few-Shot。

```xml
<instruction>
分析给定的代码片段是否存在安全漏洞。请按以下步骤分析：
1. 识别代码中的用户输入来源
2. 追踪数据流向
3. 判断是否存在未经验证的输入直接参与危险操作
4. 给出结论和修复建议
</instruction>

<example>
<input>
const name = req.query.name;
const html = `<h1>Welcome, ${name}!</h1>`;
res.send(html);
</input>
<analysis>
1. 用户输入来源: req.query.name（URL 查询参数）
2. 数据流向: name → 模板字符串 → HTML 响应
3. 风险判断: 用户输入未经转义直接嵌入 HTML，可注入 <script> 标签
4. 结论: 存在 XSS（跨站脚本）漏洞

修复建议:
const name = escapeHtml(req.query.name);
const html = `<h1>Welcome, ${name}!</h1>`;
</analysis>
</example>
```

---

## Few-Shot 常见错误

| 错误 | 后果 | 修正 |
|------|------|------|
| 样例格式不一致 | 模型困惑，输出格式随机 | 确保所有样例严格遵循同一格式 |
| 样例过多（> 5 个） | 浪费 token，收益递减 | 控制在 1-3 个 |
| 样例过于简单 | 模型遇到复杂输入时失败 | 至少包含 1 个中等复杂度样例 |
| 样例包含错误 | 模型学会了错误的模式 | 仔细核查每个样例的正确性 |
| 缺少边界样例 | 模型在边界情况下表现差 | 添加空输入/极端值/异常输入样例 |
