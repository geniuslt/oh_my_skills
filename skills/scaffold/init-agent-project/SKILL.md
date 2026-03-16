---
name: oms-init-agent-project
description: 在全新空目录或只有基础模板的目录中初始化标准项目脚手架。在用户需要创建新项目、初始化工程结构、搭建开发环境、生成项目模板时使用此 Skill。当用户提到「新建项目」「初始化项目」「创建工程」「init project」「搭建脚手架」「项目起步」「bootstrap」「create app」「从零开始」或任何在空目录中启动新项目的意图时，必须使用此 Skill。支持 Next.js、Nuxt、Angular、SvelteKit、Vite、Nest.js、FastAPI、Flutter 等主流框架。
globs: ["package.json", "Cargo.toml", "go.mod", "pom.xml", "pubspec.yaml", "pyproject.toml"]
---

# Skill: oms-init-agent-project（初始化项目脚手架）

初始化一个新项目的 Agent 协作脚手架，采用**最小化起步、按需扩军**的策略。

> **设计理念**：项目初始化时只创建 Orchestrator（统筹官）和空白工作区。随着项目推进，通过 `oms-scaffold-add-role` 按需招募新角色，避免一次性生成大量空心目录造成认知负担。

---

## 使用方式

```bash
oms-init-agent-project [框架] [项目名]
oms-init-agent-project [框架] [项目名] --pm [包管理器]
```

---

## Technical Stack & Constraints（技术栈与约束）

- **支持框架**: Next.js、Nuxt、Angular、SvelteKit、Vite、Nest.js、FastAPI、Flutter 等
- **强制要求**:
  1. 必须使用**非交互式**脚手架命令（带 `--yes`、`--defaults` 等参数），禁止触发交互式问询阻塞 Agent
  2. 搭建完成后必须补充生成 `.gitignore` 和 README 骨架
  3. 包管理器未指定时，必须先询问用户偏好（npm / yarn / pnpm / pip / poetry 等）

---

## 执行步骤

### Step 1: 收集项目信息

如果用户未提供，仅询问以下**最小必要信息**：

- **项目名称**（用于文档标题和目录名）
- **项目简介**（一句话描述）
- **包管理器**（如未指定则询问）

> **原则**：此阶段不询问角色和技术栈细节。这些会在后续 `oms-discovery-conceive`（构思）或 `oms-discovery-blueprint`（规划）阶段自然浮现。

### Step 2: 执行框架脚手架命令

根据用户指定的框架，从 `references/scaffold-templates.md` 查找对应的非交互式命令模板执行。

**命中预设框架时**：直接使用模板命令，替换 `{PROJECT_NAME}` 和 `{PACKAGE_MANAGER}` 占位符。

**框架不在预设列表时**：搜索该框架官方文档的 CLI 初始化命令，确保带上跳过交互的参数。

### Step 3: 创建 Agent 协作目录

在项目根目录下创建以下**最小可用结构**（参照 `references/directory-structures.md`）：

```
.agents/
  profiles/
    orchestrator.md             # 初始化时唯一自动生成的角色
  memory/
    inbox/
    logs/
    archive/

docs/
  master/
    TASK_BOARD.md               # 任务看板 (SSOT)
```

### Step 4: 生成文件内容

- **orchestrator.md** — 参考 `agent-orchestration/references/role-card-templates.md` 中 Orchestrator 模板
- **TASK_BOARD.md** — 参考 `agent-orchestration/references/task-board-template.md`，创建空白看板

### Step 5: 完成确认

输出已创建的目录树和下一步建议：

```
项目脚手架已就绪

建议的下一步操作：
1. 有了想法？ → 使用 oms-discovery-conceive 启动头脑风暴
2. 需求已明确？ → 使用 oms-discovery-blueprint 规划任务
3. 需要新角色？ → 使用 oms-scaffold-add-role [角色名] 按需添加
```

---

## 注意事项

- **切勿阻塞等待**：遇到需要用户确认的操作环节（如 npm init 的问卷），必须寻找提供默认值的 CLI 参数绕道
- 初始化时**仅创建 Orchestrator**，不预生成任何开发角色
- 所有角色 Profile 统一存放在 `.agents/profiles/` 目录下，不使用嵌套分类
- 如果项目已存在 `.agents/` 目录，警告用户并询问是否覆盖
- 所有模板内容从 `references/` 引用，保持单一数据源

---

## Few-Shot 范例

### 正向范例 (Do)

**输入**: `oms-init-agent-project next.js my-saas-app --pm pnpm`

**执行过程**:

```bash
# 1. 使用非交互式命令创建 Next.js 项目
npx create-next-app@latest my-saas-app --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-pnpm

# 2. 创建 Agent 协作目录
mkdir -p my-saas-app/.agents/profiles
mkdir -p my-saas-app/.agents/memory/{inbox,logs,archive}
mkdir -p my-saas-app/docs/master

# 3. 生成 orchestrator.md 和 TASK_BOARD.md
```

**输出**:

```
项目脚手架已就绪

my-saas-app/
├── .agents/
│   ├── profiles/
│   │   └── orchestrator.md
│   └── memory/
│       ├── inbox/
│       ├── logs/
│       └── archive/
├── docs/master/
│   └── TASK_BOARD.md
├── src/
│   └── app/
├── package.json
├── tsconfig.json
└── ...

建议的下一步操作：
1. 有了想法？ → 使用 oms-discovery-conceive 启动头脑风暴
2. 需求已明确？ → 使用 oms-discovery-blueprint 规划任务
3. 需要新角色？ → 使用 oms-scaffold-add-role [角色名] 按需添加
```

### 反向范例 (Don't)

**输入**: `oms-init-agent-project react my-app`

**错误执行**:

```bash
npx create-react-app my-app
```

**问题**:
1. `create-react-app` 已被 React 官方废弃，不应使用
2. 可能触发交互式问询阻塞 Agent
3. 缺少 TypeScript、ESLint 等现代开发必备配置
4. 没有创建 `.agents/` 协作目录和 `TASK_BOARD.md`
