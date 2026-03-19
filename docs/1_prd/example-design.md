# 「一人项目」端到端示例方案

> **状态:** Draft
> **负责人:** PM
> **日期:** 2026-03-19
> **关联 PRD:** `docs/1_prd/prd_feature_open-source-launch.md` — FR-003
> **下游任务:** T-029（Skills Engineer 落地示例文档）

---

## 1. 示例故事线选型

### 选定主题：个人阅读清单 App（Reading List）

一位独立开发者想做一个「阅读清单」小工具：记录想读的书、标记阅读状态、写简短读书笔记。功能极简，但足以完整覆盖「点子 → 需求 → 项目管理 → 开发 → 测试 → 上线」主链路。

### 选型理由

| 维度 | 说明 |
|------|------|
| **贴近真实** | 几乎每个开发者都有"我想读的书"清单需求，场景零认知门槛 |
| **复杂度适中** | 有 CRUD、有状态流转（想读 → 在读 → 已读）、有简单数据持久化，足以展示全阶段 Skill 的价值，又不至于让读者陷入业务细节 |
| **技术栈中立** | 示例只展示方法论流程，不绑定具体框架实现，读者可代入 Flutter / SwiftUI / Web 等任意技术栈 |
| **30 分钟可理解** | 一名首访用户可以在 30 分钟内通读示例全貌，理解每个阶段的输入、输出和对应 Skill |
| **不构成多仓库矩阵** | 只需一个示例项目即可展示完整链路，符合 PRD「绝对不做复杂的多仓库示例矩阵」的约束 |

### 备选方案（未采用）

| 候选 | 未采用原因 |
|------|-----------|
| Todo App | 过于常见且过于简单，难以展示「构思 → 验收」多阶段的差异化价值 |
| 个人博客 | 涉及 CMS、部署、SEO 等大量旁枝概念，30 分钟内难以理解全貌 |
| CLI 工具 | 缺少 UI 层，不适合展示端到端的用户体验流程 |

---

## 2. 阶段映射

以下将「阅读清单」故事线的每个阶段映射到仓库中已有的 Skill，形成完整的「点子 → 上线」链路。

### 阶段总览

```
构思发想 → 产品蓝图 → 技术架构 → 任务分发 → 编码开发 → 任务验收 → 阶段迭代
   │           │           │           │           │           │           │
   ▼           ▼           ▼           ▼           ▼           ▼           ▼
discovery   discovery   discovery    orch       tech-stack  orch        orch
-conceive   -blueprint  -architecture -dispatch  + coding   -verify     -sprint
                                                 + git                  -start
```

### 阶段 1: 构思发想 — `discovery-conceive`

- **Skill 路径:** `skills/agile-management/discovery-conceive/SKILL.md`
- **示例中的作用:** 开发者把「我想做阅读清单」这个模糊想法，通过 JTBD 访谈框架和逆向工作法，转化为一份结构化的 PR/FAQ 愿景文档。
- **阶段输入:** 一句话想法 — "我想做一个帮自己管理阅读清单的小工具"
- **阶段输出:** PR/FAQ 愿景文档，明确核心 Job、目标用户、关键假设

### 阶段 2: 产品蓝图 — `discovery-blueprint`

- **Skill 路径:** `skills/agile-management/discovery-blueprint/SKILL.md`
- **示例中的作用:** 将愿景文档严格转化为 Lean PRD 和 TASK_BOARD。运用 User Story Mapping 组织需求，通过 MoSCoW 划分 MVP 边界，WBS 拆解为可执行任务。
- **阶段输入:** 阶段 1 产出的 PR/FAQ 愿景文档
- **阶段输出:** Lean PRD（含用户故事地图、MoSCoW 排序）+ TASK_BOARD 初稿

### 阶段 3: 技术架构 — `discovery-architecture`

- **Skill 路径:** `skills/agile-management/discovery-architecture/SKILL.md`
- **示例中的作用:** 承接 PRD，产出适合读者所选技术栈的架构设计。包括数据模型（Book 实体的字段定义）、模块分层和核心接口契约。
- **阶段输入:** 阶段 2 产出的 Lean PRD
- **阶段输出:** 架构方案文档（数据模型、模块拓扑、接口定义）

### 阶段 4: 任务分发 — `orch-dispatch`

- **Skill 路径:** `skills/agile-management/orch-dispatch/SKILL.md`
- **示例中的作用:** 作为 Orchestrator，将 TASK_BOARD 中的任务标准化地分发到执行角色，创建带有测试要求和验收标准的 Inbox 简报。
- **阶段输入:** TASK_BOARD 中已排优先级的任务列表
- **阶段输出:** 结构化的 Inbox 简报（含 AC 和测试要求），开发者明确知道下一步做什么

### 阶段 5: 编码开发 — 技术栈 Skill + `coding-standards` + `git-workflow`

本阶段涉及 3 个 Skill 的协同：

#### 5a. 技术栈 Skill（按读者选择）

- **可选 Skill 路径:**
  - `skills/tech-stacks/flutter-development/SKILL.md`（如果用 Flutter）
  - `skills/tech-stacks/ios-development/SKILL.md`（如果用 SwiftUI）
  - `skills/tech-stacks/miniprogram-development/SKILL.md`（如果做小程序）
  - `skills/tech-stacks/unity-development/SKILL.md`（如果用 Unity，非典型但可行）
- **示例中的作用:** 提供对应技术栈的编码规范、架构模式和最佳实践指导

#### 5b. 编码规范 — `coding-standards`

- **Skill 路径:** `skills/dev-practices/coding-standards/SKILL.md`
- **示例中的作用:** 在编码过程中提供代码审查、命名规范、代码异味识别等质量保障

#### 5c. Git 工作流 — `git-workflow`

- **Skill 路径:** `skills/dev-practices/git-workflow/SKILL.md`
- **示例中的作用:** 规范化 Commit Message、分支管理和 PR 提交流程

- **阶段输入:** Inbox 简报中指定的具体任务
- **阶段输出:** 符合规范的代码提交（含 Conventional Commits 格式的提交历史）

### 阶段 6: 任务验收 — `orch-verify`

- **Skill 路径:** `skills/agile-management/orch-verify/SKILL.md`
- **示例中的作用:** 对照 Inbox 简报中的验收标准逐条核查代码和文档修改，判定 PASS/FAIL/BLOCKED，同步更新 TASK_BOARD。
- **阶段输入:** 开发者完成的代码提交 + Inbox 中的验收标准
- **阶段输出:** 验收判定（PASS/FAIL/BLOCKED）+ 更新后的 TASK_BOARD

### 阶段 7: 阶段迭代 — `orch-sprint-start`

- **Skill 路径:** `skills/agile-management/orch-sprint-start/SKILL.md`
- **示例中的作用:** 收尾当前 Sprint，归档已完成任务，结转未完成任务，开启新迭代。展示一人项目如何保持节奏感和持续交付。
- **阶段输入:** 当前 Sprint 的 TASK_BOARD 状态
- **阶段输出:** 归档日志 + 新 Sprint 的 TASK_BOARD

### Skill 覆盖统计

| 类别 | 涉及 Skill 数量 | Skill 列表 |
|------|:---:|---|
| Agile Management | 5 | discovery-conceive, discovery-blueprint, discovery-architecture, orch-dispatch, orch-verify |
| Dev Practices | 2 | coding-standards, git-workflow |
| Tech Stacks | 1+（按读者选择） | flutter-development / ios-development / miniprogram-development / unity-development |
| Agile Management (迭代) | 1 | orch-sprint-start |
| **合计** | **≥9** | 覆盖仓库 17 个核心 Skill 中的至少 9 个 |

> 辅助 Skill（`prompt-engineering`、`session-handoff`、`add-role`、`init-agent-project`、`orch-status`）不在主链路上，但示例可在注释中提及它们的使用场景，供读者按需探索。

---

## 3. 示例范围边界

### Must（必须展示）

- 完整覆盖「点子 → 需求 → 项目管理 → 开发 → 测试 → 上线」7 个阶段的主链路
- 每个阶段说明：输入什么、用哪个 Skill、输出什么、下一步是什么
- 展示至少 1 轮完整的 Sprint 循环（分发 → 编码 → 验收 → 迭代）
- 展示 TASK_BOARD 作为唯一任务真相源的流转方式
- 让首访用户在 30 分钟内理解全貌

### Won't（不展示）

- **不提供完整的可运行代码** — 示例聚焦方法论和流程，不是代码教程
- **不绑定单一技术栈** — 阶段 5 的技术栈 Skill 以"读者自选"形式呈现
- **不构建多仓库示例矩阵** — 只用一个故事线展示完整链路（对齐 PRD §4 Won't）
- **不涉及 CI/CD、部署上线的实操细节** — "上线"阶段以方法论层面收束
- **不虚构仓库中不存在的 Skill** — 所有引用的 Skill 必须是仓库中已有的

### Could（后续可扩展）

- 为示例补充真实的中间产物文件（如示例 PR/FAQ、示例 PRD 节选），让体验更沉浸
- 增加可视化流程图、阶段截图或动图，辅助理解
- 在示例中嵌入 Community Skills（如 `vue-element-plus`、`supabase-patterns`），展示社区生态扩展能力
- 增加「多人协作」变体示例，展示 Skill 体系在小团队场景下的适配

---

## 4. 首访路径对齐

### 示例在 README 中的入口位置

示例入口挂载在 README 的 `## Example` 区域。当前 `## Example` 已预留占位文案和挂点（由 T-027 交付），T-029 落地时需将占位替换为正式的示例摘要和跳转链接。

```
README.md
├── 首屏定位 + 许可 + 入口链接 ← 含 [Example](#example) 锚点
├── ## 这里适合谁
├── ## 首访路径
├── ## Quick Start
├── ## Example ← 示例正式入口
│   └── 摘要 + 链接 → docs/examples/reading-list-walkthrough.md (由 T-029 落地)
├── ## Support
├── ...
└── ## Skill 索引
```

### 与 Quick Start 的关系

| 维度 | Quick Start | 端到端示例 |
|------|-------------|-----------|
| **目的** | 验证安装是否成功 | 理解方法论如何串联 |
| **耗时** | 5 分钟 | 30 分钟 |
| **前置** | 无 | 建议先完成 Quick Start |
| **入口** | `## Quick Start` | `## Example` |

### 用户阅读顺序建议

1. 看首屏定位和许可 → 判断是否适合自己
2. 走 Quick Start → 完成安装，确认工具链可用
3. **进入 Example** → 跟着「阅读清单」故事线理解全流程
4. 按 Skill 索引 → 深入探索单个 Skill 的详细用法

### 与 PRD FR-003 的一致性

本方案直接承接 PRD FR-003 的要求：

> 提供至少一个完整示例，展示如何基于现有 Skill 跑通「点子 → 需求 → 项目管理 → 开发 → 测试 → 上线」全流程。

- ✅ 故事线覆盖 7 个阶段，对应主链路的每个环节
- ✅ 每个阶段映射到仓库现有 Skill，无虚构
- ✅ 以"个人阅读清单"作为贴近个人开发者的真实场景

---

## 5. T-029 Handoff 约束

以下为下游 Skills Engineer 落地示例文档时必须遵守的边界和结构要求。

### 交付物

| 文件 | 说明 |
|------|------|
| `docs/examples/reading-list-walkthrough.md` | 示例主文档，按 7 个阶段顺序展开完整的 walkthrough |
| README `## Example` 区域更新 | 将占位文案替换为示例摘要 + 跳转链接 |

### 文档结构要求

`reading-list-walkthrough.md` 必须包含以下结构：

```markdown
# 一人项目端到端示例：个人阅读清单

## 概述
一段话说明本示例的目的、故事线和预计阅读时间（30 分钟）。

## 阶段 1: 构思发想
- 使用的 Skill 及路径
- 输入：一句话想法
- 示范：该阶段的关键产出摘要（不需要完整文档，但需要让读者理解产出结构）
- 输出：→ 进入下一阶段

## 阶段 2: 产品蓝图
（同上结构）

## 阶段 3 ~ 阶段 7
（同上结构）

## 回顾
总结示例覆盖的 Skill、一人项目方法论的核心价值、以及读者的下一步建议。
```

### 内容边界

- **必须做：** 每个阶段的产出以「摘要 + 结构示意」形式呈现，让读者理解产出的形状和要素
- **必须做：** 每个阶段引用的 Skill 路径必须与仓库实际目录完全一致
- **必须做：** README `## Example` 更新后与首访路径保持一致
- **不要做：** 不要编写完整的 PRD、架构文档或真实代码 — 那不是本示例的职责
- **不要做：** 不要修改 `skills/`、`docs/2_architecture/`、`docs/specs/` 或 `.agents/` 目录

### 对齐自检清单

T-029 交付前需自行检查：

- [ ] 7 个阶段结构完整，无遗漏
- [ ] 所有 Skill 路径与仓库 `skills/` 目录实际结构一致
- [ ] README `## Example` 区域已更新且指向正确文件
- [ ] 文档可在 30 分钟内通读
- [ ] 未虚构仓库中不存在的 Skill 或功能

---

## 6. 验收标准

### 本方案自身的验收标准（T-028）

| # | 标准 | 检查方式 |
|:---:|------|----------|
| AC-1 | 文档包含示例故事线选型、阶段映射、范围边界、首访路径对齐、T-029 Handoff 约束和验收标准共 6 个章节 | 文档结构自检 |
| AC-2 | 故事线选型有明确理由，且适合个人开发者在 30 分钟内理解全貌 | 选型理由表 + 备选方案对比 |
| AC-3 | 阶段映射覆盖仓库现有至少 6 个核心 Skill，且每个阶段说明了该 Skill 的具体作用 | Skill 覆盖统计（≥9 个） |
| AC-4 | 所有引用的 Skill 路径与仓库实际目录结构完全一致 | 交叉引用检查 |
| AC-5 | 范围边界与 PRD FR-003 和 §4 范围分层的 Must/Won't 口径一致 | 对照 PRD 检查 |
| AC-6 | T-029 Handoff 约束清晰可操作，下游可直接据此开始落地 | 交付物清单 + 文档结构要求 + 内容边界 + 自检清单 |
| AC-7 | Git 提交遵循 Conventional Commits 格式 | 提交记录检查 |

### 下游落地的验收标准（T-029 参考）

| # | 标准 |
|:---:|------|
| D-1 | `docs/examples/reading-list-walkthrough.md` 包含 7 个阶段 + 概述 + 回顾，结构完整 |
| D-2 | 每个阶段有 Skill 路径、输入、关键产出摘要、输出，四要素齐全 |
| D-3 | README `## Example` 区域已替换占位，含摘要 + 跳转链接 |
| D-4 | 所有 Skill 引用路径与仓库实际目录一致 |
| D-5 | 全文可在 30 分钟内通读完毕 |
