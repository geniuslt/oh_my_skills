# Agent Skills & Rules: 业界最佳实践调研报告

**调研时间**: 2026-03-10
**调研对象**: Cursor (`.cursorrules` / `.mdc`), GitHub Copilot (`.github/copilot-instructions.md`), Claude Code (`CLAUDE.md`), Google Gemini (Antigravity), 并兼顾一般大模型 Prompt Engineering 黄金法则。

---

## 一、 业界主流方案及核心哲学

### 1. Cursor (.cursor/rules/*.mdc)
Cursor 已经从早期的单一 `.cursorrules` 文件全面转向了基于目录和 Glob 匹配的多文件规则系统（`.mdc` 格式）。
**核心最佳实践：**
- **颗粒度拆分 (Composable Rules)**：抛弃几千行的大长文配置，将规则切分为高类聚的小文件（如前端专属规则、测试专属规则），通过文件头部 YAML 的 `globs` 字段决定何时激活。
- **提供锚点 (Concrete Examples)**：抽象的 "写干净的代码" 毫无意义，需要使用 `@filename.ts` 语法或内联代码块，给 AI 提供具体的、直接来自 codebase 的正向范例（Few-Shot prompting）。
- **Markdown 结构化与 Metadata**：使用 YAML frontmatter 定义 `description`, `globs`, `alwaysApply` 等调度元数据。规则体内部严守 Markdown 层次，利用无序列表提升大模型的解析命中率。

### 2. GitHub Copilot (.github/copilot-instructions.md)
Copilot 的设计更倾向于对项目全局架构的对齐。
**核心最佳实践：**
- **技术栈硬控 (Tech Stack)**：明确当前项目所使用的所有框架精细版本（例如：`Next.js 15 (App Router), TypeScript 5.7 (strict mode), Tailwind v4`），这能极大减少 AI 使用过时 API 产生的幻觉。
- **架构与规矩先行 (Conventions)**：明确项目命名规约（如 file names 用 kebab-case）、异常处理闭环等。
- **子指令支持**：支持在 `.github/instructions/` 下存放更偏向特定领域的指导，这与 Cursor 新的 `.mdc` 设计不谋而合。

### 3. Claude (Claude Code / CLAUDE.md)
Claude Code 极其强调长上下文的有效利用以及工作记忆的管理。
**核心最佳实践：**
- **CLAUDE.md 项目记忆体**：在仓库根目录建立 `CLAUDE.md`，专门存放给 Claude 了解当前项目的架构说明、脚本命名约定及核心决策（Decision Rules）。
- **XML 标签隔离 (Delimiters)**：Claude 对 XML 结构异常敏感。最佳实践是使用 `<instructions>`, `<context>`, `<examples>` 标签将目标与上下文清晰阻断，防止指令被上下文淹没。
- **"Show, Don't Tell" 原则**：与其告诉模型"不要使用 Markdown"，不如展示一个纯文本回答的正向例子（Few-shot prompting 包裹在 `<examples>` 内）。

### 4. Google Gemini (Antigravity / Gemini Code Assist)
Gemini 系模型（特别是 1.5 Pro+ 及 Antigravity Agent）主打超长上下文和代理（Agentic）工作流体验。
**核心最佳实践：**
- **大基座免切碎 (Workspace-Wide Context)**：因为支持动辄 1M-2M 的原生上下文，与其像 Cursor 那样把规则切得极碎，不如建立如 `GEMINI.md` 这样的中央规则枢纽，连同整个 Repo 作为 Background Token 垫入，让大模型自行检索。
- **使用 PTCF 结构模型**：Persona (角色) -> Task (目标) -> Context (上下文) -> Format (输出格式) 是最推荐的 Prompt 组织形式。
- **高自由度 Temperature 设定**：尽量不强行压制模型的 Temperature（推荐保留默认 1.0），而通过尾部的强化约束（"Negative Constraints" 作为最后一行）防止其偏题。

### 5. 一般性 AI Coding Agent 黄金法则
- **清晰直接，动作导向 (Actionable)**：避免使用否定句（如 "不要使用 X"），因为 LLM 有时会忽略否定词。应采用正面指令（"必须使用 Y 替代 X"）。
- **角色设定与上下文感知**：给 Agent 设定具体的身份和期望的性格特质，限定它只能操作特定的边界范围。
- **约束输出格式 (Structured Output)**：在要求产出分析或报告时，提供具体的 Markdown/XML 输出约束或模板，从而杜绝废话和随机格式。

---

## 二、 对 `oh_my_skills` 现有体系的审视与改进建议

当前 `oh_my_skills` 的核心设计理念是：通过 `rules/` (全局) 与 `skills/` (按需激活) 组合形成上下文。这一架构**非常符合业界从单体的大 Prompt 变为模块化注入的趋势**。

### 需优化的薄弱环节：

#### 1. 触发精准度不足 (The "Description" Problem)
**现状**：部分 Skill 的 description 是面向人读的散文。
**改进**：Skill 的 `description` 在生成的适配配置中（如给 Cursor 的 mdc）其实就是触发条件。必须强制在 description 甚至专设的 `globs` / `triggers` 字段中写明 AI 能通过用户语义匹配到的强关键字组合。

#### 2. Skill 内部结构缺乏 "负面约束 / 防御性编程" (Guardrails)
**现状**：我们在 `SKILL.template.md` 里有 "注意事项"，但缺乏强制约束格式。
**改进**：在模板中增加明确的 **Tech Stack**（如果是工程类 Skill）以及 **Constraints (绝不/始终)** 章节。同时贯彻 "提供正向范式" 理念，鼓励在 Skill 内嵌入正向代码片段。

#### 3. Rules 文件的表达方式
**现状**：目前的 `rules/language.md` 等文件表达方式偏自然语言，结构性不够。
**改进**：对现存的 `rules/` 进行 Markdown 结构重构。全部改为"指令式"（Imperative），使用短列表。例如，将 "你应当总是用中文回复" 强化为 `1. **Language**: Use exclusively Chinese (zh-CN) for standard communication.`

---

## 三、 行动计划建议 (Action Items for next steps)

1. **改造 `templates/SKILL.template.md`**
   - 增加可选的 YAML 字段（诸如 `globs` 或 `context`，以便未来适配 Cursor MDC 等）。
   - 引入 "Tech Stack" 和 "Good/Bad Examples(Few-Shot)" 预留区域。
2. **Review/重写 `rules/quality.md`, `rules/thinking.md` 等全局规则**
   - 将现有规则重构成强指令式、短列表格式。
   - 增加 Tech Stack 声明模板位置。
   - 去除含糊不清的否定词。

## 结论
`oh_my_skills` 底层的两层路由（Rules + Skills）理念完全经得起业界标准考验。下一步的优化重点在于：**将散文式的 Instruction 彻底转变为基于 Few-Shot 和结构化约束的 Prompt Engineering 标准模板。**
