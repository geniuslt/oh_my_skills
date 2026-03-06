---
name: init-agent-project
description: 初始化 Agent 协作项目脚手架 — 创建 .agents 目录结构、ROLE_CARD 角色定义、TASK_BOARD 任务看板、日志模板等。适用于搭建新项目、启动多 Agent 协作（前后端、Flutter、iOS、AI 等多角色分工）。
---

# Skill: Init Agent Project（初始化项目脚手架）

初始化一个新项目的完整 Agent 协作脚手架。

## 使用方式

```
当用户要开始一个新项目并计划使用多 Agent 协作时触发
可指定项目名称
```

---

## 执行步骤

### Step 1: 收集项目信息

如果用户未提供，询问：

- **项目名称**（用于目录路径和文档标题）
- **项目简介**（一句话描述）
- **需要哪些角色**（多选，默认全选）：
  - `orchestrator`（必选）
  - `backend` — 后端 API
  - `frontend` — Web 前端
  - `flutter` — Flutter 跨平台
  - `ios` — iOS 原生
  - `brain` — AI/Prompt
  - `miner` — 数据采集
  - `pm` — 产品经理
  - `designer` — UI/UX
  - `qa` — 质量保障
- **技术栈选择**（对选中的角色询问关键参数）

### Step 2: 创建目录结构

在项目根目录下创建：

```
.agents/
  orchestrator/
    ROLE_CARD.md
  intelligence_track/         # brain/miner
    brain/ROLE_CARD.md
    miner/ROLE_CARD.md
  engineering_track/          # 按选择创建
    backend/ROLE_CARD.md
    frontend/ROLE_CARD.md
    flutter/ROLE_CARD.md
    ios/ROLE_CARD.md
    pm/ROLE_CARD.md
    designer/ROLE_CARD.md
    qa/ROLE_CARD.md
  inbox/                      # 任务简报
  logs/
    TEMPLATE.md               # 日志模板

docs/
  master/
    TASK_BOARD.md              # 任务看板 (SSOT)
  specs/
    接口定义.md                # 仅当选了 backend + 前端角色
  prd/                         # 仅当选了 pm
```

### Step 3: 生成各文件内容

**ROLE_CARD** — 参考 `agent-orchestration/references/role-card-templates.md` 中的模板，替换项目占位符

**TASK_BOARD** — 参考 `agent-orchestration/references/task-board-template.md`

**日志模板** — 参考 `agent-orchestration/references/log-template.md`

### Step 4: 自定义角色支持

用户需要标准列表之外的角色时，使用 `role-card-templates.md` 中的通用模板生成。

放置路径规则：
- 工程角色 → `.agents/engineering_track/{role}/ROLE_CARD.md`
- 智能角色 → `.agents/intelligence_track/{role}/ROLE_CARD.md`
- 特殊角色 → `.agents/special/{role}/ROLE_CARD.md`

### Step 5: 完成确认

输出：
- 已创建的目录列表
- 已生成的 ROLE_CARD 列表
- 下一步提示：使用 `agent-orchestration` 的 sprint-start 子命令初始化第一个 Sprint

---

## 注意事项

- 仅创建用户选择的角色对应文件，不创建多余的
- 所有模板内容从 `agent-orchestration/references/` 引用，保持单一数据源
- 如果项目已存在 `.agents/` 目录，警告用户并询问是否覆盖
