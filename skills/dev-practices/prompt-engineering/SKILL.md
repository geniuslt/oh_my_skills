---
name: "oms:prompt-engineering"
description: 专门负责编写、优化和重构各类 LLM 的 Prompt（提示词），在需要生成复杂指令或构建基于大模型的流程时激活。
globs: ["prompt*.md", "rules/*.md", ".github/copilot-instructions.md", ".cursorrules"]
---

# Skill: prompt-engineering (提示词工程)

帮助 Agent 为自身或其他 AI 系统编写高质量、可控、低幻觉的 Prompt。无论是生成 System Prompt 还是单次对话的 User Prompt，都应遵循本 Skill 提供的方法论，确保模型输出符合预期。

## 使用方式

```
需要给 AI 或特定模型编写复杂指令，或感觉现有指令效果不好时激活：
“/skill prompt-engineering 帮我重构一下这段分析日志的 prompt”
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：编写有效 Prompt 的黄金法则。

- **框架/库版本**: 通用 LLM 最佳实践 (遵循 Markdown, XML 等结构化标签)。
- **强制要求**:
  1. 必须提供 `<example>` 标签以进行 Few-shot 展示。
  2. 约束和负面指令必须明确且具体（避免“不要废话”等模糊表达）。

---

## 核心指导原则

当检测到用户有以下意图时触发本 Skill：
- 「帮我写一个 prompt...」
- 「我需要一个系统提示词用来...」
- 「优化一下这个 prompt...」
- 「怎么让 AI 按照特定格式输出...」

---

## 执行

### Step 1: 角色设定 (Role-playing)

为模型赋予一个具体的专家身份。身份设定能够激活模型在特定领域的专业知识，并统一回答的基调。

**指令生成建议：**
引导确定角色背景、专业领域、工作年限和语气。
> 示例：`你是一位拥有 10 年经验的高级前端架构师，精通 React 和性能优化。你的回答应该专业、严谨，并始终关注代码的可维护性。`

### Step 2: 任务定义与背景 (Task & Context)

清晰、无歧义地描述需要模型完成的任务，并提供必要的背景信息。

**指令生成建议：**
- **任务目标 (`Objective`)**：明确说明最终产出是什么（例如：分析一份日志报告、起草一份邮件）。
- **背景信息 (`Context`)：** 提供任务相关的约束条件、历史信息或专业名词解释。
> **原则**：不要假设模型知道没有写在 Prompt 里的内容。

### Step 3: 思维链设计 (Chain of Thought - CoT)

对于复杂的逻辑、分析或决策任务，必须要求模型展示其推理过程，避免直接给出结论。这是降低幻觉（Hallucination）的最有效手段。

**指令生成建议：**
- 在复杂任务中明确加入 `请逐步分析 (Think step-by-step)` 或 `先说明你的思考过程，再给出最终答案`的指令。
- 更高级的 CoT 可以直接在 Prompt 中约定好思考的步骤框架。
> 示例：
> `1. 首先，分析输入文本中的情感倾向。`
> `2. 然后，列出支撑该类情感的 3 个关键句子。`
> `3. 最后，给出一个总的应对策略。`

### Step 4: 结构化输出与约束判断 (Format & Constraints)

通过明确的结构和约束条件，确保模型的输出可以直接被后续流程解析（如 JSON, XML, 或严格的 Markdown 表格）。

**指令生成建议：**
- **输出格式**：给出明确的格式声明。如果需要 JSON，提供具体的键名约定。
- **负面约束**：告诉模型**不要做什么**（例如：`只输出 JSON，不要包含任何额外的解释性文字`；或 `如果信息不足以回答问题，请直接回答"我不知道"，不要编造事实。`）。

### Step 5: 少样本提示 (Few-Shot Prompting)

「Show, don't just tell」。对于格式要求极其严格或风格难以用语言准确描述的任务，直接提供 1-3 个完整的输入-输出对比样例。

**指令生成建议：**
在 Prompt 模板中增加专门的 `Examples/样例` 模块。
```markdown
### 样例 1
**输入:** 用户说"我昨天去看了电影"。
**预期输出:** `{"action": "watch_movie", "time": "past"}`
```

---

## Prompt 总结与输出模板

在收集和确认了信息后，使用以下综合模板向用户输出最终的 Prompt：

```markdown
# [角色或目标名称] Prompt 模板

## Role & Persona （角色与人设）
你是...

## Context （背景上下文）
当前的情况是...

## Objective （目标）
你的任务是...

## Instructions / Steps （执行步骤 / 思维链）
1. 首先...
2. 其次...
3. 最后...

## Constraints （限制条件与防幻觉）
- 必须遵循...
- 绝对不要...
- 如果遇到[异常情况]，请...

## Output Format （输出格式）
请按照以下 {JSON/Markdown} 格式输出：
...

## Examples （参考样例）
...

```

---

## 注意事项

- **切忌冗长**：Prompt 不是写散文，每一句都必须对输出有实质约束作用。
- **避免隐式逻辑**：如果推导过程复杂，必须在 Prompt 中加入 `Chain of Thought (CoT)` 的要求（例如“请一步步思考并先输出你的思考过程”）。
- **防御性思维**：必须考虑到大模型出现幻觉的可能，并在 Prompt 最后重申关键约束（“记住：你绝不要生成代码以外的任何解释文字”）。
- **切忌复杂化**：并不是每个问题都需要 CoT 或 Few-shot，针对简单的任务只需把目标描述清楚即可。
- **过度约束反噬**：当赋予了过多的负面约束（「不要...不要...」）时，有时会导致模型表现下降。优先指明「要做什么」而不是「不要做什么」。
- **版本迭代**：提醒用户 Prompt 工程是一个迭代的过程，第一版产出后需要根据实际运行的 bad case 进一步调整。

---

## Few-Shot 最佳范例 (Examples)

### 🟢 正向范例 (Do)
```xml
<instruction>
请审核代码。你的输出必须符合以下 JSON 格式，绝不要包含多余的 markdown 或前言。
</instruction>
<example>
{ "status": "pass", "comments": [] }
</example>
```

### 🔴 反向范例 (Don't)
```markdown
帮我看看代码，不要废话，给我 json。
（错误：太口语化，没有给出准确的格式示例和强化标签隔离，容易失控）
```

---

## 参考资料

- [OpenAI Prompt Engineering Guide](https://platform.openai.com/docs/guides/prompt-engineering)
- [Anthropic Claude Prompt Engineering](https://docs.anthropic.com/en/docs/prompt-engineering)
- [Prompt 编写的 "CRISPE" 框架]

---

> 💡 当生成完该 Prompt 之后，你可以主动询问用户是否需要直接在当前会话中「试运行」一下这个 Prompt。


