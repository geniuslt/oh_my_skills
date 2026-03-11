---
name: "oms:project-discovery"
description: 在项目初期了解需求、分析技术栈、生成总体架构设计或规划文档前激活。
globs: ["README.md", "docs/*", "package.json"]
---

# Skill: Project Discovery（项目探索与规划）

当需要了解一个完全陌生的代码库，或准备撰写第一版架构方案、规划书时，可激活本技能：
```
“/skill project-discovery 分析当前仓库并生成一份技术栈探测报告”
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：探测阶段的输出强制约束。

- **框架/库版本**: 无特定语言依赖，适用于所有全栈工程。
- **强制要求**:
  1. 必须使用树状结构输出目录分析。
  2. 探测出的未明或缺失关键文件（如 `.env.example`）必须高亮预警。

---

## 执行步骤

专注于项目全生命周期的**前期阶段（Ideation & Planning）**。本 Skill 包含 2 个子命令，负责将用户的模糊想法转化为可供工程团队执行的需求蓝图。

---

## 子命令一览

| 命令 | 用途 | 核心角色 | 交付物 |
|------|------|----------|--------|
| `oms:conceive` | 头脑风暴与需求探索 | Researcher | 愿景文档 |
| `oms:blueprint` | 规划需求并生成 TASK_BOARD | PM | PRD, TASK_BOARD |

---

## 一、oms:Conceive（构思发想）

与 Researcher 角色进行头脑风暴，将模糊的想法转化为有依据的愿景文档。当用户说“我有个想法”或使用 `oms:conceive` 命令时触发。

### 执行步骤

#### Step 1: 检查 Researcher 角色

1. 检查 `.agents/profiles/researcher.md` 是否存在
2. 如果不存在，提示用户运行 `oms:add-role researcher` 创建
3. 读取 Researcher 的 Profile 文件作为角色上下文

#### Step 2: 启动探索对话

以 Researcher 角色身份与用户进行深度对话，引导覆盖以下维度：

| 维度 | 引导问题 |
|------|----------|
| **痛点** | 你想解决什么问题？现有方案的不足是什么？ |
| **愿景** | 如果这个产品做成了，理想状态是什么样的？ |
| **用户** | 谁会用这个产品？他们的核心场景是什么？ |
| **竞品** | 市面上有类似的产品吗？你的差异化在哪里？ |
| **边界** | 明确不做什么？有什么硬性约束（时间、预算、技术）？ |

#### Step 3: 输出愿景文档

将对话结果整理为结构化文档，存放于 `docs/0_discovery/`：

```markdown
# 愿景文档: {项目名称}

> **状态:** Draft / Confirmed
> **日期:** {日期}

## 项目愿景
{一段话描述核心价值主张}

## 目标用户
{用户画像与核心场景}

## 核心问题与现有方案
{痛点分析}

## 竞品分析
{竞品对比，如有}

## 初步功能设想
- {功能 1}
- {功能 2}

## 明确不做
- {排除项}

## 约束条件
- 时间: {约束}
- 技术: {约束}
- 预算: {约束}
```

#### Step 4: 确认与流转

输出完成后，提示用户：
```
✅ 愿景文档已生成: docs/0_discovery/vision_{项目名}.md

📌 下一步: 使用 oms:blueprint 命令，将愿景转化为可执行的产品计划
```

---

## 二、oms:Blueprint（敲定蓝图）

与 PM 角色合作，承接愿景文档，产出结构化的 PRD 并填充初始的 TASK_BOARD。当用户运行 `oms:blueprint` 时触发。

### 执行步骤

#### Step 1: 检查 PM 角色与前置文档

1. 检查 `.agents/profiles/pm.md` 是否存在，不存在则提示创建
2. 读取 `docs/0_discovery/` 下的愿景文档作为输入
3. 如果愿景文档不存在，提示先运行 `oms:conceive`

#### Step 2: 启动规划流程

以 PM 角色身份，运用 `project-planning` Skill 的流程执行：

1. **需求细化** — 基于愿景文档，编写用户故事 (User Stories)
2. **优先级排序** — 使用 MoSCoW 方法分类
3. **WBS 拆解** — 将用户故事拆解为可执行任务
4. **里程碑定义** — 规划 Sprint 节点

#### Step 3: 生成 PRD

输出到 `docs/1_prd/{功能名}.md`，格式参考 `project-planning` Skill 中的 PRD 模板。**必须包含 YAML 状态机标记（如 `oms:status: READY_FOR_DEV`）**。

#### Step 4: 填充 TASK_BOARD

将 WBS 中的任务项写入 `docs/master/TASK_BOARD.md`，状态全部标为 `TODO`。

> **关键规则**：仅生成 TODO 状态的任务行。不自动执行任何任务，执行权归用户控制。

#### Step 5: 识别所需角色

扫描 TASK_BOARD 中各任务行的 Owner 列，检查对应的 `.agents/profiles/{role}.md` 是否存在：

- 全部存在 → 直接提示可以开始使用 `project-orchestration` skill 的 `oms:dispatch`
- 缺失角色 → 列出缺失项，提示：
```
⚠️ 以下角色尚未创建:
- frontend → oms:add-role frontend
- backend  → oms:add-role backend
```

## 注意事项

- 不要被表面文件欺骗（比如根目录下有 `requirements.txt` 但实际上也有 `package.json`，需综合判断是全栈还是独立后端）
- 若项目极其庞大，无需穷举所有文件，关注入口和配置
- 输出报告需结构清晰，面向后续开发决策

---

## Few-Shot 最佳范例 (Examples)

### 🟢 正向范例 (Do)
```markdown
# 架构探测报告
- **核心栈**: Next.js 14 (App Router) + TypeScript
- **状态管理**: 探测到 `zustand` 依赖。
- **缺失告警**: ⚠️ 未发现 `.env.example`，需要开发人员补充环境变量声明。
```

### 🔴 反向范例 (Don't)
```markdown
# 发现的文件
- package.json
- src/index.ts
（错误：只是罗列文件，没有进行“探测”和“洞察”判断）
```

#### Step 6: 触发断点防污染 (Session Sweeping)

在生成完 PRD 和 TASK_BOARD 之后，Agent 必须在控制台打印以下强硬警告，中断连续执行：

> 🛑 **[环境硬管控] 当前规划已完结，上下文缓存已满荷。**
> 为避免随后在深入代码开发时产生“宏观需求幻觉”和内存污染，强烈建议您：
> 1. **立即放弃当前对话池，新建一个干净的 Agent 会话 (Clear Context)**。
> 2. 在新对话中直接使用 `oms:dispatch {分类} {任务ID}` 开始执行阶段！


