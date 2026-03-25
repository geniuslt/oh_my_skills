---
name: oms-prompt-engineering
description: 专门负责编写、优化和重构各类 LLM 的 Prompt（提示词），在需要生成复杂指令或构建基于大模型的流程时激活。负责 System Prompt 设计、Few-Shot 编排、CoT 思维链引导、多模型适配。当用户需要编写 Prompt、优化提示词、重构指令、设计 System Prompt、构建 Agent 提示词、让 AI 按特定格式输出、提升 LLM 输出质量，或提到 prompt、提示词、system prompt、few-shot、chain of thought、思维链、指令工程时激活。
globs: ["prompt*.md", "rules/*.md", ".github/copilot-instructions.md", ".cursorrules", "CLAUDE.md", ".claude/**/*.md"]
---

# Skill: oms-prompt-engineering（提示词工程）

帮助 Agent 为自身或其他 AI 系统编写高质量、可控、低幻觉的 Prompt。无论是生成 System Prompt 还是单次对话的 User Prompt，都应遵循本 Skill 提供的方法论，确保模型输出符合预期。

> **核心原则**：Show, don't just tell — 一个好的示例胜过十段描述。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: 通用 LLM 最佳实践（Markdown, XML 结构化标签）
- **强制要求**:
  1. 必须提供 `<example>` 或 Few-Shot 示例来展示预期输出格式。
  2. 约束和负面指令必须明确且具体（避免「不要废话」等模糊表达）。
  3. 复杂任务必须包含 Chain of Thought 引导。

---

## 进阶参考速查

以下详细范例库和指南请参阅 `references/` 目录。在执行对应步骤时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Few-Shot 范例库 | `references/few-shot-examples.md` | Step 5 编写 Few-Shot 示例时 |
| Prompt 评估框架 | `references/evaluation-framework.md` | 评估和迭代 Prompt 质量时 |
| 多模型适配指南 | `references/multi-model-guide.md` | 为不同 LLM 调整 Prompt 时 |

---

## 执行步骤

### Step 1: 角色设定 (Role-playing)

为模型赋予一个具体的专家身份。身份设定能激活模型在特定领域的专业知识，并统一回答的基调。

**指令生成建议**：引导确定角色背景、专业领域、工作年限和语气。

```
示例: 你是一位拥有 10 年经验的高级前端架构师，精通 React 和性能优化。
你的回答应该专业、严谨，并始终关注代码的可维护性。
```

### Step 2: 任务定义与背景 (Task & Context)

清晰、无歧义地描述需要模型完成的任务，并提供必要的背景信息。

- **任务目标 (Objective)**: 明确说明最终产出是什么
- **背景信息 (Context)**: 提供任务相关的约束条件、历史信息或专业名词解释

> **原则**：不要假设模型知道没有写在 Prompt 里的内容。

### Step 3: 思维链设计 (Chain of Thought)

对于复杂的逻辑、分析或决策任务，要求模型展示推理过程，避免直接给出结论。

**指令模式**：
- 简单 CoT：`请逐步分析 (Think step-by-step)`
- 结构化 CoT：直接约定思考步骤框架

```
1. 首先，分析输入文本中的情感倾向。
2. 然后，列出支撑该情感的 3 个关键句子。
3. 最后，给出一个总的应对策略。
```

### Step 4: 结构化输出与约束 (Format & Constraints)

通过明确的结构和约束条件，确保模型输出可被后续流程解析。

- **输出格式**：给出明确的格式声明（JSON / XML / Markdown 表格）
- **正面约束**：优先指明「要做什么」
- **负面约束**：明确「不要做什么」，但避免过多（过度约束会导致模型表现下降）

### Step 5: 少样本提示 (Few-Shot Prompting)

对于格式要求严格或风格难以用语言准确描述的任务，提供 1-3 个完整的输入-输出对比样例。

**编写 Few-Shot 的要点**：
1. 样例数量：简单任务 1 个，复杂任务 2-3 个
2. 样例要有代表性，覆盖常见和边界情况
3. 包含正面样例和反面样例（标注为何是反面）

更多 Few-Shot 编写模式请参阅 `references/few-shot-examples.md`。

---

## Prompt 输出模板

在收集和确认信息后，使用以下综合模板输出最终 Prompt：

```markdown
# [角色或目标名称] Prompt 模板

## Role & Persona（角色与人设）
你是...

## Context（背景上下文）
当前的情况是...

## Objective（目标）
你的任务是...

## Instructions / Steps（执行步骤 / 思维链）
1. 首先...
2. 其次...
3. 最后...

## Constraints（限制条件与防幻觉）
- 必须遵循...
- 绝对不要...
- 如果遇到[异常情况]，请...

## Output Format（输出格式）
请按照以下 {JSON/Markdown} 格式输出：
...

## Examples（参考样例）
...
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 为代码审查 Agent 编写 System Prompt

```xml
<instruction>
你是一位高级代码审查专家。请审核以下代码，按严重程度分级输出问题。
你的输出必须严格符合以下 JSON 格式，绝不包含多余的 Markdown 或前言。
</instruction>

<output_format>
{
  "issues": [
    {"severity": "error|warning|info", "line": 数字, "rule": "规则名", "message": "描述", "fix": "修复建议"}
  ],
  "summary": {"errors": 数字, "warnings": 数字, "score": "A/B/C/D"}
}
</output_format>

<example>
输入: function add(a, b) { return a + b; }
输出: {"issues": [], "summary": {"errors": 0, "warnings": 0, "score": "A"}}
</example>
```

**评析**: 角色明确、输出格式用 XML 标签隔离、提供了完整的 JSON Schema 和示例。

### 反向范例 (Don't)

```
帮我看看代码，不要废话，给我 json。
```

**评析**: 太口语化，没有给出准确的格式示例和强化标签隔离，模型不知道 JSON 要包含哪些字段，输出容易失控。

---

## 注意事项

- **切忌冗长**：Prompt 不是散文，每一句都必须对输出有实质约束作用。
- **防御性思维**：考虑模型出现幻觉的可能，在 Prompt 末尾重申关键约束。
- **过度约束反噬**：负面约束过多时模型可能表现下降，优先用正面指令。
- **版本迭代**：提醒用户 Prompt 工程是迭代过程，需根据 bad case 持续调整。
- **切忌复杂化**：简单任务不需要 CoT 或 Few-Shot，把目标描述清楚即可。

---

## 参考资料

- [Anthropic Claude Prompt Engineering](https://docs.anthropic.com/en/docs/prompt-engineering)
- [OpenAI Prompt Engineering Guide](https://platform.openai.com/docs/guides/prompt-engineering)
