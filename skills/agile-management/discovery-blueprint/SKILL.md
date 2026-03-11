---
name: oms-discovery-blueprint
description: 落实规划需求并生成 TASK_BOARD。基于愿景文档，与 PM 角色合作产出 PRD 与初始看板。
globs: ["README.md", "docs/*", "package.json"]
---

# Skill: oms-discovery-blueprint（敲定蓝图）

与 PM 角色合作，承接愿景文档，产出结构化的 PRD 并填充初始的 TASK_BOARD。当用户运行 `oms-discovery-blueprint` 时触发。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：探测阶段的输出强制约束。

- **框架/库版本**: 无特定语言依赖，适用于所有全栈工程。
- **强制要求**:
  1. 必须包含 YAML 状态机标记（如 `oms:status: READY_FOR_DEV`）。
  2. 生成给任务的 TASK_BOARD 状态均必须初始化为 `TODO`。

---

## 执行步骤

### Step 1: 检查 PM 角色与前置文档

1. 检查 `.agents/profiles/pm.md` 是否存在，不存在则提示使用 `oms-scaffold-add-role` 创建
2. 读取 `docs/0_discovery/` 下的愿景文档作为输入
3. 如果愿景文档不存在，提示先运行 `oms-discovery-conceive`

### Step 2: 启动规划流程

以 PM 角色身份，运用 `project-planning` Skill 的流程执行：

1. **需求细化** — 基于愿景文档，编写用户故事 (User Stories)
2. **优先级排序** — 使用 MoSCoW 方法分类
3. **WBS 拆解** — 将用户故事拆解为可执行任务
4. **里程碑定义** — 规划 Sprint 节点

### Step 3: 生成 PRD

输出到 `docs/1_prd/{功能名}.md`，格式参考 `project-planning` Skill 中的 PRD 模板。**必须包含 YAML 状态机标记（如 `oms:status: READY_FOR_DEV`）**。

### Step 4: 填充 TASK_BOARD

将 WBS 中的任务项写入 `docs/master/TASK_BOARD.md`，状态全部标为 `TODO`。

> **关键规则**：仅生成 TODO 状态的任务行。不自动执行任何任务，执行权归用户控制。

### Step 5: 识别所需角色

扫描 TASK_BOARD 中各任务行的 Owner 列，检查对应的 `.agents/profiles/{role}.md` 是否存在：

- 全部存在 → 直接提示可以开始使用 `oms-orch-dispatch` 进行分发
- 缺失角色 → 列出缺失项，提示：
```
⚠️ 以下角色尚未创建:
- frontend → oms-scaffold-add-role frontend
- backend  → oms-scaffold-add-role backend
```

### Step 6: 触发断点防污染 (Session Sweeping)

在生成完 PRD 和 TASK_BOARD 之后，Agent 必须在控制台打印以下强硬警告，中断连续执行：

> 🛑 **[环境硬管控] 当前规划已完结，上下文缓存已满荷。**
> 为避免随后在深入代码开发时产生“宏观需求幻觉”和内存污染，强烈建议您：
> 1. **立即放弃当前对话池，新建一个干净的 Agent 会话 (Clear Context)**。
> 2. 在新对话中直接使用 `oms-orch-dispatch {分类} {任务ID}` 开始执行阶段！
