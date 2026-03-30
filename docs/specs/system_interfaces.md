---
oms:status: Draft
---

# `oh_my_skills` 系统契约规范

> **状态:** Draft
> **负责人:** Architect
> **日期:** 2026-03-18
> **关联架构:** `docs/2_architecture/architecture.md`

---

## 1. Install Pipeline 契约

### `[Install Pipeline]`

**输入**
- `rules/`
- `skills/`
- `templates/`
- 用户本机 `HOME` 目录中的目标工具路径

**输出**
- `bin/<tool>/` 适配产物
- 用户全局工具目录中的合并结果
- 控制台安装摘要

**职责边界**
- 负责把仓库源资产转换为可安装、可复现的工具分发结果
- 负责保持 Windows 与 Unix-like 脚本的语义一致
- 负责增量合并，不重复覆盖用户已存在的非仓库资产

**失败 / 状态信号**
- `PASS`：安装完成，且生成产物与目标目录一致
- `WARN`：存在可继续的兼容性提示，但不阻断安装
- `FAIL`：输入缺失、产物生成失败或发生越权覆盖
- `BLOCKED`：目标环境不可写、路径不可达或存在权限限制

**约束**
- 必须支持重复执行
- 必须维持增量合并语义
- 不得覆盖用户本机外部官方 Skill，尤其是 Anthropic 官方 `skill-creator`
- Windows 与 Unix-like 脚本应保持语义一致

## 2. Level 0 Validation 契约

### `[Level 0 Validation]`

**别名**
- `Static Validation`

**输入**
- `skills/` 下的 Skill 目录
- `SKILL.md`
- `TEST_SCENARIOS.md`

**输出**
- PASS / WARN / ERROR 统计
- 控制台逐 Skill 检查结果
- 退出码（`0 = 通过`, `1 = 失败`）

**职责边界**
- 负责最便宜的结构完整性检查
- 负责识别缺失 `SKILL.md`、frontmatter、执行步骤与 `TEST_SCENARIOS.md`
- 不负责判断 Skill 内容效果是否变好

**失败 / 状态信号**
- `PASS`：每个被扫描的 Skill 至少满足最小结构要求
- `WARN`：存在可修复的非致命结构提示
- `ERROR`：缺少必需文件、frontmatter 或关键章节
- `FAIL`：退出码非 `0`，表示 Level 0 未通过

**检查范围**
- `SKILL.md` 是否存在
- YAML frontmatter 是否存在且含 `name` / `description`
- 是否存在执行步骤章节
- 是否存在 `TEST_SCENARIOS.md`

## 3. Level 1 Validation 契约

### `[Level 1 Validation]`

**别名**
- `Install / Repository Smoke`

**输入**
- `install.ps1`
- `install.sh`
- `test.ps1`
- `test.sh`
- 仓库根目录中的脚本、配置与生成路径

**输出**
- 安装 smoke 结果
- 仓库级验证结果
- 平台差异说明
- 失败工件与最小修复线索

**职责边界**
- 负责验证安装链路与仓库级脚本是否可以正常跑通
- 负责确认 `install` 与 `test` 的基本可执行性
- 不负责评价 Skill 的内容质量

**失败 / 状态信号**
- `PASS`：脚本可执行，且干净环境 smoke 通过
- `WARN`：存在非阻断差异，但不影响核心流程
- `FAIL`：安装脚本、验证脚本或仓库级 smoke 任一失败
- `BLOCKED`：平台依赖缺失、外部目录不可写或执行环境不满足前置条件

**边界**
- 只验证仓库自身脚本与安装结果，不裁决发布门禁
- 只确认安装复现与仓库级验证信号，不定义最终发布策略

## 4. Level 2 Validation 契约

### `[Level 2 Validation]`

### `[Skill Quality Eval]`

**输入**
- 目标 Skill 目录
- `evals/evals.json`
- `TEST_SCENARIOS.md`
- baseline（`without_skill` 或 `old_skill snapshot`）
- assertions
- trigger eval 查询

**输出**
- `with_skill` / baseline 的运行结果
- `timing.json`
- `grading.json`
- `benchmark.json`
- `benchmark.md`
- `feedback.json`
- `eval_assessment.md`
- trigger eval 结果

**职责边界**
- 负责 Skill 内容质量验证
- 负责评估 assertions、trigger 准确率、benchmark 与人工反馈
- 不负责安装脚本 smoke 验证
- 不负责开源社区健康文件检查

**失败 / 状态信号**
- `PASS`：对照 baseline 后，核心评估指标达到预期
- `WARN`：部分指标波动但尚未影响判定结论
- `FAIL`：评估结果低于阈值或关键场景未覆盖
- `BLOCKED`：缺少 baseline、eval 配置或必要测试场景

**目录约定**

```text
<skill-root>/
- SKILL.md
- TEST_SCENARIOS.md
- evals/
  - evals.json
  - trigger_eval.json

<skill-root>-workspace/
- skill-snapshot/
- iteration-1/
- iteration-2/
- benchmark.json / benchmark.md
- feedback.json
- eval_assessment.md
```

## 5. Release Gate Shell 契约

### `[Release Gate Shell]`

**输入**
- 社区健康文件状态
- README / docs 状态
- install smoke 结果
- Level 0 Validation 结果
- Level 1 Validation 结果
- Level 2 Validation 结果
- CI 状态

**输出**
- `READY_FOR_T-023c`
- `INCOMPLETE`
- `BLOCKED`
- blockers 列表
- warnings 列表
- 证据包索引

**职责边界**
- 负责汇聚发布前的证据与信号
- 负责把不同验证层的结果整理成可交接的门禁输入
- 不负责在本任务内最终裁决 `Gate A-E`

**失败 / 状态信号**
- `READY_FOR_T-023c`：证据已整理完整，可交由 `T-023c` 定义最终门禁
- `INCOMPLETE`：缺少任一关键输入，不能进入门禁定稿
- `BLOCKED`：存在必须修复的阻断项
- `WARN`：存在非阻断风险，需要在后续门禁策略中显式考虑

**边界**
- 只定义发布总验收的接口壳层，不定稿 `Gate A-E`
- 不把变更类型验证策略写死到本任务内，交由 `T-023c` 承接

## 6. Final Release Gate 契约

### `[Gate A: Open Source Health]`

**目标**
- 确认仓库具备公开开源的合法性与协作底座。

**输入证据**
- `LICENSE`
- `SECURITY.md`
- `CODE_OF_CONDUCT.md`
- `CONTRIBUTING.md`
- Issue / PR 模板状态

**通过条件**
- 四个社区健康文件均存在且可从仓库根目录或一级入口到达。
- Issue / PR 模板具备最小可用状态，且可从仓库一级入口发现。

**阻断条件**
- 任一必需社区健康文件缺失。
- Issue / PR 模板缺失或完全不可发现。
- 仓库无法向外部用户明确说明安全或贡献入口。

**warning 处理**
- `README` 中的入口说明不完整但文件已齐全，可记录为 `WARN`，不单独阻断 `Gate A`。

### `[Gate B: First-Visit Flow]`

**目标**
- 确认陌生访客能在首访路径中快速理解项目、安装入口与示例入口。

**输入证据**
- `README.md`
- `docs/` 导航状态
- 首访路径说明
- 示例入口可见性

**通过条件**
- README 首屏包含一句话定位、目标用户、合法性说明、Quick Start、示例入口与支持入口。
- 首访路径能闭环覆盖「理解 -> 安装 -> 找到示例」。

**阻断条件**
- README 无法在首屏建立项目定位。
- 关键入口不可见或互相断裂。

**warning 处理**
- 文案可优化但路径可达时，按 `WARN` 记录，不直接阻断。

### `[Gate C: Install & Verify]`

**目标**
- 确认安装链路与仓库级验证链路在干净环境中可重复执行。

**输入证据**
- `install.ps1`
- `install.sh`
- `test.ps1`
- `test.sh`
- `Level 0 Validation` 结果
- `Level 1 Validation` 结果

**通过条件**
- `install.ps1` 和 `install.sh` 在目标平台 smoke 通过。
- `Level 0 Validation` 与 `Level 1 Validation` 均达到 `PASS`。

**阻断条件**
- 任一安装脚本失败。
- 任一仓库级 smoke 失败。
- 平台差异导致核心路径不可复现。

**warning 处理**
- 非核心差异不影响安装主链路时，可记录 `WARN`，但必须在后续任务中显式修复或验证。

### `[Gate D: Skill Quality]`

**目标**
- 确认本次改动涉及的 Skill 在内容质量上达到可发布基线。

**输入证据**
- `Level 2 Validation` 结果
- `TEST_SCENARIOS.md`
- `evals/evals.json`
- `benchmark.*`
- `feedback.json`
- `eval_assessment.md`

**通过条件**
- 涉及的 Skill 都具备有效 `TEST_SCENARIOS.md`。
- 关键 Skill 的 eval / benchmark / feedback 证据达到预期门槛。

**阻断条件**
- 缺少 eval 证据或 baseline。
- 核心场景未覆盖或评分低于阈值。

**warning 处理**
- 个别 trigger 波动但总体指标可接受时，可记录 `WARN`，不直接判定失败。

### `[Gate E: Publish Confidence]`

**目标**
- 汇总所有发布前证据，判断仓库是否具备对外发布信心。

**输入证据**
- `Gate A` ~ `Gate D` 的结果
- `CI` 状态
- blockers / warnings 列表

**通过条件**
- 所有上游 Gate 均无阻断项。
- blockers = `0`。
- 证据包足以支撑后续 `T-023d` 落地执行。

**阻断条件**
- 任一上游 Gate 为 `BLOCKED`。
- 仍存在未解释的关键风险或证据缺口。

**warning 处理**
- 允许存在非阻断 warning，但必须显式进入后续执行任务的待办或验证清单。

## 7. Gate Decision Output Contract

### `[Decision Output Contract]`

**输出状态**
- `READY`：所有门禁通过，仓库可进入下一阶段发布执行。
- `NOT_READY`：存在可修复缺口，但当前不满足对外发布条件。
- `BLOCKED`：存在必须先行修复的阻断项。

**判定归因规则**
- `READY` 仅在 `Gate A` ~ `Gate E` 全部无阻断且 blockers = `0` 时输出。
- `NOT_READY` 用于存在 warning 或待补证据但仍可继续推进的情形。
- `BLOCKED` 用于任一核心 Gate 无法通过或关键证据缺失的情形。

**证据包归档**
- 所有 blocker、warning 与 gate 结果应汇总为可交接的证据包索引，供 `T-023d`、`T-025`、`T-026`、`T-027`、`T-030`、`T-036` 直接消费。

## 8. 变更类型到验证策略映射

> 说明：本节定义最终门禁下的验证映射，供 `T-023d` 继续细化为 QA、CI 与 docs 落地任务。

| 变更类型 | 最小必跑验证 | 可选增强验证 | 升级为 `release_candidate` 的条件 |
|------|------|------|------|
| `docs_only` | `Gate A`、`Gate B`，如涉及 Skill 文档则加 `Gate D` 的最小证据 | 追加 README walkthrough 与链接可达性检查 | README / docs 首访闭环成立，且无阻断 warning |
| `install_pipeline` | `Gate C`、`Gate E`，并要求 `Level 0` + `Level 1` 通过 | 跨平台重复安装与路径边界回归 | 干净环境安装与验证稳定通过，无 blocker |
| `skill_content` | `Gate C`、`Gate D`、`Gate E`，并要求 `Level 0` + `Level 2` 通过 | trigger eval、benchmark 对比、人工复核 | 核心 Skill 质量证据满足预期，且不引入新阻断项 |
| `release_candidate` | `Gate A` ~ `Gate E` 全量执行 | 追加 CI、walkthrough 与发布前人工复核 | 所有 Gate 通过，blockers = `0`，warnings 可追踪可接受 |

## 9. 下游 handoff

### `T-023d` 的输入边界
- 将 `Gate A-E` 与决策状态映射到 QA smoke、CI、docs 的执行任务。
- 把 `READY / NOT_READY / BLOCKED` 结果转成可执行的工作清单与依赖说明。

### `T-025` 的输入边界
- 依据 `Gate A` 的社区健康文件要求落地 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`。

### `T-026` 的输入边界
- 依据 `Gate A` 和 `Gate B` 的入口要求补齐 `CONTRIBUTING.md`、Issue 模板、PR 模板。

### `T-027` 的输入边界
- 依据 `Gate B` 的首访闭环要求重构 README 叙事与入口结构。

### `T-030` 的输入边界
- 依据 `Gate C` 的安装与验证要求设计安装复现、Quick Start 验证与 smoke checklist。

### `T-036` 的输入边界
- 依据 `Gate E` 的总验收口径定义发布前验收标准与 smoke checklist。

## 10. 执行映射与顺序

### `Gate → Task` 映射

| Gate / 输出 | 直接承接任务 | 责任角色 | 主要产物 |
|------|------|------|------|
| `Gate A` | `T-025`, `T-026` | Skills Engineer | 社区健康文件、贡献入口与模板 |
| `Gate B` | `T-027` | Skills Engineer | README 首访闭环与核心叙事 |
| `Gate C` | `T-030`, `T-031`, `T-032` | QA / Skills Engineer | 安装验证矩阵、执行报告、修复项 |
| `Gate D` | `T-029`, `T-031` | Skills Engineer / QA | 示例内容、eval 证据、问题清单 |
| `Gate E` | `T-036`, `T-023d` 后续落地输出 | QA / Architect | 发布前验收清单、最终 smoke checklist |
| `READY` | `T-023d` 后续分发依据 | Architect / Orchestrator | 可执行工作清单与依赖解绑定 |
| `NOT_READY` | `T-030`, `T-031`, `T-032` | QA / Skills Engineer | 待补证据列表与修复链路 |
| `BLOCKED` | `T-025`, `T-026`, `T-027` 及其上游回流 | PM / Skills Engineer / QA | 阻塞说明与返修要求 |

### 证据归属

- `PM` 负责产品基线、首访叙事与范围边界证据，主要供 `Gate B`、`Gate E` 消费。
- `Skills Engineer` 负责社区健康文件、README、示例和 Skill 内容证据，主要供 `Gate A`、`Gate B`、`Gate D` 消费。
- `QA` 负责安装复现、smoke、验收清单与问题报告证据，主要供 `Gate C`、`Gate E` 消费。
- `Architect` 负责把门禁结果、决策状态和证据包索引转成任务映射，供 `T-023d` 及后续任务使用。

### 执行顺序

| 类型 | 链路 | 说明 |
|------|------|------|
| 并行组 1 | `T-025` + `T-026` | 都由 `Gate A` 驱动，且可共享社区健康文件与模板规范的前置判断。 |
| 并行组 2 | `T-027` + `T-029` | 都由 `Gate B` / `Gate D` 驱动，但产物分属 README 与示例内容，可并行推进。 |
| 串行链路 1 | `T-023d` → `T-030` → `T-031` → `T-032` | 先把门禁映射成 QA 方案，再执行验证，再修复阻塞。 |
| 串行链路 2 | `T-023d` → `T-036` | 先固化发布前验收口径，再形成 smoke checklist。 |

### 任务消费边界

- `T-025` 消费 `Gate A` 的社区健康文件要求，输出根目录合法性底座。
- `T-026` 消费 `Gate A` 与 `Gate B` 的入口要求，输出 `CONTRIBUTING.md` 和 issue / PR 模板。
- `T-027` 消费 `Gate B` 的首访闭环要求，输出 README 首屏叙事和导航。
- `T-030` 消费 `Gate C` 的安装与验证要求，输出测试矩阵与验证清单。
- `T-031` 消费 `T-030` 的验证方案与 `T-025` / `T-026` / `T-027` / `T-029` 的执行证据，输出验证报告与问题清单。
- `T-032` 消费 `T-031` 的阻塞项，输出文档和脚本修复。
- `T-036` 消费 `Gate E` 的总验收口径与前序证据，输出最终 smoke checklist。

---

## 11. 文档分层归档契约

> **日期:** 2026-03-27
> **关联架构:** `docs/2_architecture/architecture.md` § 9
> **关联 PRD:** `docs/1_prd/prd_feature_doc-tiered-architecture.md`

### 11.1 `[ArchivePhase]` — Phase 归档外迁

**触发条件**
- `orch-sprint-start` 执行 Sprint 轮转
- TASK_BOARD 中存在标记为 `✅ DONE` 的 Phase 段落

**操作序列 (严格按序执行)**

```
Step 2.5.1 CREATE archive/phase_{N}.md
  - 输入: TASK_BOARD 中该 Phase 的完整段落
         （从 "## ~~Phase {N}" 到下一个 "---" 分隔符前）
  - 输入: Completed Tasks 表中属于该 Phase 的行
  - 输入: Handoff History 中属于该 Phase 时间范围的日期段落
  - 输出: 按归档模板结构化的独立文件
  - 约束: 文件创建后立即可独立阅读

Step 2.5.2 UPDATE archive/INDEX.md
  - 操作: 在表格末尾追加一行
  - 格式: | Phase {N} | {主题} | {时间范围} | {完成数}/{总数} | [phase_{N}.md](phase_{N}.md) |
  - 约束: 如果 INDEX.md 不存在则创建（含表头）

Step 2.5.3 DELETE from TASK_BOARD.md
  - 删除: 该 Phase 的完整段落（标题 + 归档摘要 + 关键决策 + 任务列表）
  - 删除: Completed Tasks 表中属于该 Phase 的行
  - 删除: Handoff History 中已迁移的日期段落
  - 更新: "归档摘要" 区域为一行汇总引用

Step 2.5.4 VERIFY 零丢失
  - 校验: 归档文件中的任务 ID 集合 = 从 TASK_BOARD 中移除的任务 ID 集合
  - 校验: 归档文件中的 Handoff 日期段落数 = 从 TASK_BOARD 中移除的日期段落数
```

**失败 / 状态信号**
- `PASS`: 归档文件创建成功，索引已更新，零丢失校验通过
- `FAIL`: 归档文件内容不完整，或零丢失校验发现缺失
- `BLOCKED`: 目标目录不可写或 TASK_BOARD 格式无法解析

### 11.2 `[HandoffHistorySplit]` — Handoff History 切割

**切割单位:** 日期段落（以 `### YYYY-MM-DD` 为边界）

**归属判定规则**
- 每个 Phase 有明确的时间范围（启动日期 ~ 归档日期）
- 日期段落归属于其日期所在时间范围的 Phase
- 跨 Phase 边界的日期段落（如 Sprint 切换记录）：同时写入两个归档文件，从 TASK_BOARD 删除

**热区保留规则**
- 当前 Sprint 启动日期之后的日期段落 → 保留在 TASK_BOARD 热区
- 所有更早的日期段落 → 移入对应归档文件

### 11.3 `[ArchiveSummaryBlock]` — 归档摘要区域

**格式**
```markdown
## 归档摘要

> Phase 1~{N} 已归档封存（共 {X} 个任务），详见 [归档索引](archive/INDEX.md)。
```

**更新规则**
- 每次归档后更新 Phase 范围和任务总数
- 始终保持为一行 blockquote
- 链接指向 `archive/INDEX.md`

### 11.4 `[ArchiveFileTemplate]` — 归档文件模板

```markdown
# Phase {N} 归档 — {Phase 主题}

> **状态:** ARCHIVED
> **时间范围:** {开始日期} ~ {结束日期}
> **完成任务:** {X}/{Y} 个
> **归档日期:** {归档执行日期}

---

## Sprint 目标与策略

> **目标:** {原 Sprint 目标}
> **策略:** {原 Sprint 策略}

---

## 关键决策

| 日期 | 决策 | 原因 |
|------|------|------|

---

## 任务列表

| ID | Task | Owner | Status | Priority | Dependencies | AC |
|----|------|-------|--------|----------|--------------|-----|

---

## Handoff History

### {日期}
- {该 Phase 期间的 Handoff 记录}
```

### 11.5 `[ArchiveIndexTemplate]` — 归档索引模板

```markdown
# 归档索引 — Task Board Archive

> 每个已归档 Phase 占一行。详细内容点击链接查阅。

| Phase | 主题 | 时间范围 | 任务完成 | 链接 |
|-------|------|---------|---------|------|
```

### 11.6 `[HotZoneTaskBoardTemplate]` — 热区 TASK_BOARD 模板

```markdown
# Task Board - {项目名} 任务看板

> **用途:** 集中管理所有任务，唯一真相源 (SSOT)
> **维护者:** Orchestrator
> **最后更新:** {日期}
> **历史归档:** [docs/master/archive/INDEX.md](archive/INDEX.md)

---

## 归档摘要

> Phase 1~{N} 已归档封存（共 {X} 个任务），详见 [归档索引](archive/INDEX.md)。

---

## {当前 Sprint 标题}

> {Sprint 元信息}

### Sprint {M} 任务列表

| ID | Task | Owner | Status | Priority | Dependencies | AC |
|----|------|-------|--------|----------|--------------|-----|

---

## Backlog（未来考虑）

{Backlog 内容}

---

## Handoff History

{仅当前 Sprint 的记录}
```

### 11.7 `[StatusReportAdaptation]` — orch-status 适配

**新增行为**
- 报告头部增加: `历史归档: Phase 1~{N}，共 {X} 个任务，详见 archive/INDEX.md`
- 历史对比请求: 读取 INDEX.md → 加载目标 phase_{N}.md → 标注数据来源

**不变行为**
- Board Grooming 仅作用于热区
- 归档文件只读，不可通过 orch-status 修改

### 11.8 首次迁移契约 (T-042)

**输入:** 当前 TASK_BOARD.md (324 行)

**操作:**
1. 创建 `docs/master/archive/` 目录
2. 按 Phase 1~5 分别执行 11.1 的 `[ArchivePhase]` 操作
3. 将 Completed Tasks 表各行按任务 ID 归属分配到对应 Phase 归档文件
4. 创建 INDEX.md，包含 5 行索引
5. 重构 TASK_BOARD.md 为热区模板格式

**输出:**
- 5 个归档文件 (`phase_1.md` ~ `phase_5.md`)
- `INDEX.md` (含 5 行索引)
- 瘦身后的 `TASK_BOARD.md` (~80-100 行)

**验证:**
- 所有任务 ID (T-001 ~ T-046, B-005, B-006) 在归档文件或热区中均可找到
- 所有 Handoff History 日期段落在归档文件中均可找到
- 热区 Backlog 内容与迁移前完全一致
