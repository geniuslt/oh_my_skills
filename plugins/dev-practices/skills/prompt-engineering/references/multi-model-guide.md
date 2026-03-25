# 多模型 Prompt 适配指南

本文件为 `oms-prompt-engineering` Skill 的参考资料，帮助针对不同 LLM 调整 Prompt 以获得最佳效果。

---

## 模型特性对照

| 特性 | Claude (Anthropic) | GPT-4 (OpenAI) | Gemini (Google) |
|------|-------------------|----------------|-----------------|
| 结构化标签 | XML 标签效果最佳 | Markdown 效果最佳 | 两者均可 |
| System Prompt | 高度遵循 | 高度遵循 | 中等遵循 |
| CoT 触发 | `Think step-by-step` 或 extended thinking | `Let's think step by step` | `请逐步分析` |
| Few-Shot 效果 | 极好（XML 包裹） | 好 | 好 |
| JSON 输出 | 原生支持，可靠 | JSON Mode 可靠 | 需要强调 |
| 长上下文 | 200K tokens | 128K tokens | 1M+ tokens |
| 指令遵循 | 极强 | 强 | 中等 |

---

## Claude (Anthropic) 最佳实践

### 推荐标签格式

Claude 对 XML 标签的解析特别优秀，推荐使用：

```xml
<role>
你是一位资深的后端架构师。
</role>

<context>
当前项目使用 Node.js + PostgreSQL 架构。
</context>

<task>
请审查以下 API 设计方案。
</task>

<constraints>
- 只关注架构层面的问题，不要纠结代码风格
- 输出格式使用 JSON
</constraints>

<output_format>
{
  "issues": [{"severity": "high|medium|low", "description": "..."}],
  "score": "A|B|C|D"
}
</output_format>

<examples>
<example>
<input>GET /users?page=1</input>
<output>{"issues": [], "score": "A"}</output>
</example>
</examples>
```

### Claude 特殊技巧

1. **预填充回复**：在 assistant 消息开头写 `{` 可以引导 Claude 直接输出 JSON
2. **角色扮演**：Claude 对角色设定响应极好，可以给出非常详细的人设
3. **Extended Thinking**：对于复杂推理任务，启用 extended thinking 模式效果显著
4. **CLAUDE.md**：项目级 Prompt 放在 `CLAUDE.md` 中会被 Claude Code 自动加载

---

## GPT-4 (OpenAI) 最佳实践

### 推荐格式

GPT-4 对 Markdown 格式的解析最好：

```markdown
# System Prompt

## Role
你是一位资深的后端架构师。

## Context
当前项目使用 Node.js + PostgreSQL 架构。

## Task
请审查以下 API 设计方案。

## Constraints
- 只关注架构层面的问题
- 输出格式使用 JSON

## Output Format
```json
{
  "issues": [{"severity": "high|medium|low", "description": "..."}],
  "score": "A|B|C|D"
}
```

## Examples
**Input:** GET /users?page=1
**Output:** {"issues": [], "score": "A"}
```

### GPT-4 特殊技巧

1. **JSON Mode**：在 API 调用中设置 `response_format: { type: "json_object" }` 可确保输出有效 JSON
2. **Function Calling**：对于结构化输出，使用 Function Calling 比 Prompt 约束更可靠
3. **分隔符**：使用 `"""` 或 `---` 分隔不同内容区域
4. **Custom Instructions**：利用 Custom Instructions 设置全局偏好

---

## Gemini (Google) 最佳实践

### 推荐格式

Gemini 接受 Markdown 和 XML，但需要更明确的指令：

```markdown
# 指令

你是一位资深的后端架构师。请严格按照以下步骤审查 API 设计方案。

## 步骤
1. 分析 API 的 RESTful 规范性
2. 检查错误处理是否完整
3. 评估性能隐患

## 输出要求
必须且只能输出以下 JSON 格式，不要包含任何其他文字：
{"issues": [...], "score": "A/B/C/D"}

## 示例
输入: GET /users?page=1
输出: {"issues": [], "score": "A"}

注意: 如果无法确定评分，默认给 C，并在 issues 中说明原因。
```

### Gemini 特殊技巧

1. **多模态**：Gemini 支持图片、视频、音频输入，可以在 Prompt 中要求分析多种媒体
2. **上下文窗口**：Gemini 1.5 Pro 支持 1M+ tokens，可以放入大量参考文档
3. **Grounding**：支持搜索 grounding，可以在 Prompt 中要求基于最新信息回答
4. **重复强调**：Gemini 对约束的遵循有时不够稳定，重要约束需要在末尾重申

---

## 跨模型 Prompt 适配策略

### 最大公约数方案

如果同一个 Prompt 需要在多个模型上运行，使用以下兼容性最高的写法：

```markdown
# [角色名称]

## 你的身份
{角色描述}

## 背景
{上下文信息}

## 任务
{明确的任务目标}

## 步骤
1. {步骤 1}
2. {步骤 2}
3. {步骤 3}

## 约束
- 必须: {正面约束}
- 禁止: {负面约束}

## 输出格式
{格式说明 + JSON Schema}

## 示例
输入: {示例输入}
输出: {示例输出}

## 重要提醒
{重申最关键的约束}
```

### 模型切换检查清单

从模型 A 切换到模型 B 时：

- [ ] 检查标签格式是否需要从 XML 改为 Markdown（或反之）
- [ ] 检查 JSON 输出是否需要启用特殊模式（如 OpenAI JSON Mode）
- [ ] 检查 CoT 触发词是否需要调整
- [ ] 检查上下文长度是否超出目标模型限制
- [ ] 检查 Few-Shot 数量是否需要调整
- [ ] 在目标模型上重新运行评估测试用例
