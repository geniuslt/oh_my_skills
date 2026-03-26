---
name: oms-discovery-blueprint
description: 将前期愿景文档和模糊需求严谨地转化为 Lean PRD（精益产品需求文档）和 TASK_BOARD（项目任务看板）。运用 User Story Mapping（用户故事地图）组织需求，通过 MoSCoW 优先级划分 MVP 边界，并进行 WBS（工作分解结构）拆解为可执行任务。当用户需要编写 PRD、规划产品需求、拆解任务、创建项目计划、整理用户故事、制定排期方案、划分 MVP 范围，或在完成 Conceive 阶段后进入产品规划时激活。
globs: ["docs/planning/*.md", "docs/0_discovery/*.md", "docs/master/TASK_BOARD.md", "architecture.md"]
---

# Skill: oms-discovery-blueprint（敲定产品蓝图）

帮助 Agent（通常是 PM 角色）将早期模糊的需求或前期的愿景文档，严谨地转化为清晰、可执行且带依赖锁的产品需求文档 (PRD) 及初始项目计划任务看板 (WBS)。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: 无特定语言依赖，适用于所有全栈工程。
- **强制要求**:
  1. 规划书必须要有风险点（Risk Assessment）的单独分栏。
  2. 不可一上来就生成代码，必须先用文字+Mermaid（可选）达成共识。
  3. 必须包含 YAML 状态机标记（如 `oms:status: READY_FOR_DEV`）。
  4. 生成给任务的 TASK_BOARD 状态均必须初始化为 `TODO`。

---

## 执行模式

> **本 Skill 是交互式规划流程，绝不允许越俎代庖。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行
> - **严格防越权的红线**：一旦输出 PRD 与 TASK BOARD 完毕，必须立刻停止工作，**绝对禁止**自动继续执行后续的技术架构设计或深入代码开发

---

## 进阶参考速查

以下详细模板和示例请参阅 `references/` 目录。日常执行无需读取，仅在对格式或方法论不确定时参考。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Lean PRD 完整模板与示例 | `references/lean-prd-template.md` | 对 PRD 段落格式不确定时（可选） |
| User Story Mapping 与 WBS 详细指南 | `references/user-story-mapping.md` | 对 Story Map 或依赖模式不确定时（可选） |

---

## 执行步骤

### Step 1: 读取前置探索成果与需求澄清

**角色上下文（可选）**: 如果 `.agents/profiles/pm.md` 存在则读取作为角色上下文，不存在则直接以 PM 视角开始规划。

1. 扫描 `docs/0_discovery/` 目录下是否存在愿景文档。如有，充分阅读并提取核心目标、用户场景和项目约束
2. 使用以下框架向用户确认关键信息：

| 维度 | 核心问题 |
|------|----------|
| **目标** | 要解决什么问题？核心价值是什么？ |
| **用户** | 谁在用？核心使用场景？ |
| **范围** | 第一版必须有什么？明确不做什么？ |
| **约束** | 时间、技术栈、团队、预算限制？ |

**`CHECKPOINT` — 等待用户回复后再继续。**

---

### Step 2: 用户故事与 Story Map

将需求转化为 User Story Map：

1. **构建 Backbone（骨架）**：沿横轴列出用户完成核心任务的 Activity
2. **填充 User Stories**：在每个 Activity 下按优先级从上到下填入故事
3. **划定 MVP 切片**：用水平线切割，确保每个 Activity 至少有一个 Story 在 MVP 内（Walking Skeleton 原则）

用户故事格式（遵循 INVEST 原则 — Independent, Negotiable, Valuable, Estimable, Small, Testable）：
```markdown
### US-{编号}: {简短标题}
**作为** {角色}，**我希望** {功能描述}，**以便** {业务价值}。
**AC:**
- [ ] Given {前置条件}，When {用户操作}，Then {预期结果}
**优先级:** P0/P1/P2 | **估算:** S(<4h)/M(4h-1d)/L(1-2d)/XL(2-3d)
```

使用 **MoSCoW** 方法划分优先级：
- **Must Have (P0)** — 没有它产品不可用 → 必须进入 Sprint
- **Should Have (P1)** — 重要但有替代方案 → 酌情进入
- **Could Have (P2)** — 锦上添花 → 进入 Backlog
- **Won't Have** — 明确排除 → 记录在 Out-of-Scope

---

### Step 3: WBS 拆解与拓扑依赖

将用户故事拆解为具体开发任务：

1. **粒度可控**：单个任务不超过 1 天工作量
2. **明确 Owner**：指派给具体角色（architect/backend/frontend/qa）
3. **建立依赖锁**：前端联调依赖后端接口 → Dependencies 必须设置
4. **产出物明确**：每个任务必须有可验证的交付物

```markdown
| ID | 任务 | Owner | Dependencies | 估算 | 优先级 | 产出物 |
|----|------|-------|--------------|------|--------|--------|
| T-101 | DB Schema 设计 | architect | — | M | P0 | SQL Migration |
| T-102 | CRUD API | backend | T-101 | M | P0 | API + 测试 |
| T-103 | 页面 UI | frontend | — | S | P0 | 页面组件 |
| T-104 | 前端联调 | frontend | T-102, T-103 | S | P0 | 联调代码 |
```

常见依赖模式：串行（A→B）、并行（A∥B）、汇聚（C←A+B）、扇出（A→B+C）

**`CHECKPOINT` — 将 Story Map + WBS + 排期展示给用户，等待确认后再出最终文档。**

---

### Step 4: 输出标准化产物（PRD 与看板）

#### 4.1 输出 Lean PRD

生成 `docs/1_prd/prd_[feature_]{名称}.md`，保持精简聚焦，只关注「为什么做」和「做的价值」。

PRD 必须包含以下 8 个段落：
1. **核心目标 (Objective & Value)** — 问题、价值主张、关键假设
2. **核心受众 (Target Personas)** — 角色背景、核心需求、痛点、成功标志
3. **用户故事地图骨架 (Story Map Backbone)** — Activity 流 + MVP 切片
4. **功能需求 (Functional Requirements)** — 描述、触发条件、输入/输出、关联 US
5. **非功能需求 (Non-Functional Requirements)** — 性能、安全、兼容性指标
6. **成功指标 (KPIs)** — 基线值 → 目标值 → 衡量方式
7. **绝对不做 (Out-of-Scope)** — 明确排除项及原因
8. **风险评估 (Risk Assessment)** — 风险、影响、可能性、缓解措施

#### 4.2 更新 TASK_BOARD

将 Must Have + Should Have 的任务写入 `docs/master/TASK_BOARD.md`：

- **新项目**：创建 TASK_BOARD，在 Backlog 区域写入
- **已有项目**：在底部 Backlog 区域**追加**新增任务行。**绝对禁止覆盖或删除历史任务**

---

### Step 5: 识别所需角色与完结交接 (Hard Stop)

扫描 TASK_BOARD 中各任务的 Owner 列，检查 `.agents/profiles/{role}.md` 是否存在。如缺失角色，列出提示创建。

输出完成后，**必须立即终止执行**，打印竣工词：

```
蓝图规划已落盘定谳。
查阅路径: docs/1_prd/ 与 docs/master/TASK_BOARD.md

[阶段完结锁] 产品规划阶段已彻底结束。
建议: 清理当前上下文或开启新对话，使用 oms-discovery-architecture 进行技术选型和架构设计。
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 电商订单管理系统的产品蓝图规划

```
Step 1 输出:
- 愿景文档: docs/0_discovery/vision_order_mgmt.md 已读取
- 核心问题: 商家依赖 Excel 管理订单，日均 100+ 单时频繁出错
- 目标用户: 中小电商店主，日均 50-500 单

Step 2 User Story Map:
[登录] → [查看订单] → [处理订单] → [发货] → [售后]
  |          |            |           |         |
US-001    US-003      US-005      US-007    US-009
US-002    US-004      US-006      US-008
─── MVP ───────────────────────────────────────────
US-001    US-003,004  US-005,006  US-007

Step 3 WBS:
| T-101 | DB Schema | architect | — | M |
| T-102 | 订单 CRUD API | backend | T-101 | L |
| T-103 | 订单列表页 | frontend | — | M |
| T-104 | 订单列表联调 | frontend | T-102, T-103 | S |
```

### 反向范例 (Don't)

```
错误: 跳过 Step 1 需求澄清，直接开始写 PRD
原因: 未确认用户真实需求，容易产出脱离实际的规划

错误: WBS 中所有任务都标注 Dependencies = 无
原因: 忽略依赖关系会导致 Orchestrator 并发分发互相冲突的任务

错误: PRD 输出完毕后自动开始写代码或设计数据库架构
原因: 违反阶段完结锁，产品规划和技术实现必须在不同上下文中执行
```
