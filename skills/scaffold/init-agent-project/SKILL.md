---
name: init-agent-project
description: 初始化 Agent 协作项目脚手架 — 创建扁平化 profiles 角色池、隔离式 memory 工作区、TASK_BOARD 任务看板。支持按需动态添加角色（add-role）。适用于搭建新项目、启动多 Agent 协作。
---

# Skill: Init Agent Project（初始化项目脚手架）

初始化一个新项目的 Agent 协作脚手架，采用**最小化起步、按需扩军**的策略。

> **设计理念**：项目初始化时只创建 Orchestrator（统筹官）和空白工作区。随着项目从构思、规划到开发逐步推进，通过 `add-role` 按需招募新角色，避免一次性生成大量空心目录造成认知负担。

## 使用方式

```
init-agent-project              # 初始化新项目脚手架
init-agent-project add-role pm  # 按需添加角色
```

---

## 子命令一：Init（项目初始化）

### Step 1: 收集项目信息

如果用户未提供，仅询问以下**最小必要信息**：

- **项目名称**（用于文档标题）
- **项目简介**（一句话描述）

> **原则**：此阶段不询问角色和技术栈。这些会在后续 `conceive`（构思）或 `blueprint`（规划）阶段根据需求自然浮现。

### Step 2: 创建目录结构

在项目根目录下创建以下**最小可用结构**：

```
.agents/
  profiles/                     # [身份池] 存放角色 Profile（扁平化，一个文件一个角色）
    orchestrator.md             # 初始化时唯一自动生成的角色
  memory/                       # [工作区] Agent 运行时的短期记忆
    inbox/                      # Orchestrator 分发给角色的任务简报
    logs/                       # Agent 交付日志与思考快照
    archive/                    # 历史 Sprint 归档区（sprint-start 时使用）

docs/
  master/
    TASK_BOARD.md               # 任务看板 (SSOT) — 项目的长期记忆
```

### Step 3: 生成文件内容

**orchestrator.md** — 参考 `agent-orchestration/references/role-card-templates.md` 中 Orchestrator 模板，替换 `{PROJECT_NAME}` 占位符

**TASK_BOARD.md** — 参考 `agent-orchestration/references/task-board-template.md`，创建空白看板

### Step 4: 完成确认

输出：
- 已创建的目录树
- 下一步建议：

```
✅ 项目脚手架已就绪

📌 建议的下一步操作：
1. 有了想法？ → 使用 agent-orchestration 的 conceive 命令启动头脑风暴
2. 需求已明确？ → 使用 agent-orchestration 的 blueprint 命令规划任务
3. 需要新角色？ → 使用 init-agent-project add-role [角色名] 按需添加
```

---

## 子命令二：Add Role（按需添加角色）

在项目推进的任何阶段，动态向 `.agents/profiles/` 添加新角色。

### 使用方式

```
init-agent-project add-role [角色名]
init-agent-project add-role [角色名] --stack [技术栈]
```

### Step 1: 确认角色信息

识别角色名称，匹配以下预设角色（如命中则使用预设模板）：

| 角色名 | 身份 | 典型阶段 |
|--------|------|----------|
| `researcher` | 市场 / 需求分析师 | 构思阶段 (conceive) |
| `pm` | 产品经理 | 规划阶段 (blueprint) |
| `architect` | 系统架构师 | 技术方案阶段 |
| `backend` | 后端工程师 | 开发阶段 |
| `frontend` | 前端工程师 | 开发阶段 |
| `flutter` | Flutter 工程师 | 开发阶段 |
| `ios` | iOS 工程师 | 开发阶段 |
| `brain` | AI / Prompt 专家 | 开发阶段 |
| `qa` | 质量保障工程师 | 测试阶段 |
| `designer` | UI/UX 设计师 | 设计阶段 |

如果角色名不在预设列表中，使用**通用角色模板**生成，并询问用户补充：
- 该角色的一句话核心职责
- 该角色的权限边界（允许/禁止修改的目录）

### Step 2: 生成 Profile 文件

在 `.agents/profiles/` 下直接创建 `{角色名}.md`：

```
.agents/profiles/{角色名}.md
```

文件内容参考 `agent-orchestration/references/role-card-templates.md` 中对应的角色模板。

> **关键规则**：Profile 文件名即角色标识符。后续 `dispatch` 命令通过文件名来定位角色。

### Step 3: 确认输出

```
✅ 角色 [{角色名}] 已添加

📄 Profile 文件: .agents/profiles/{角色名}.md
📌 使用方式: dispatch {角色名} {任务ID}
```

---

## 注意事项

- 初始化时**仅创建 Orchestrator**，不预生成任何开发角色
- 所有角色 Profile 统一存放在 `.agents/profiles/` 目录下，**不再使用** `engineering_track/`、`intelligence_track/` 等嵌套分类
- 如果项目已存在 `.agents/` 目录，警告用户并询问是否覆盖
- 所有模板内容从 `agent-orchestration/references/` 引用，保持单一数据源
- `add-role` 前检查 `.agents/profiles/` 下是否已存在同名文件，避免覆盖
