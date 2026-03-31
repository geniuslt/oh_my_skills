# Task Board - oh_my_skills 任务看板

> **用途:** 集中管理所有 Skill 开发任务，唯一真相源 (SSOT)
> **维护者:** Orchestrator
> **最后更新:** 2026-03-30
> **历史归档:** [docs/master/archive/INDEX.md](archive/INDEX.md)

---

## 归档摘要

> Phase 1~5 已归档封存（共 54 个任务），详见 [归档索引](archive/INDEX.md)。

---

## No Active Sprint

> **状态:** 当前无活跃 Sprint
> **说明:** Phase 5 已归档封存。下一阶段是否启动，待主理人确认新的迭代目标后再决定。

---

## Backlog（未来考虑）

| ID | Task | Priority | Notes |
|----|------|----------|-------|
| B-005 | 实现 Skill 依赖声明 | P3 | SKILL.md 支持声明前置 Skill |
| B-006 | 实现 Skill 版本机制 | P3 | 支持语义化版本号 |

### Phase 4 结转 Backlog

| ID | Task | Owner | Status | Priority | Dependencies | Notes |
|----|------|-------|--------|----------|--------------|-------|
| T-011 | 新增 Skill: `api-design` | Skills Engineer | TODO | P1 | T-010 | 从 Phase 4 结转，待开源发布主线收敛后恢复 |
| T-012 | 新增 Skill: `database-design` | Skills Engineer | TODO | P1 | T-010 | 从 Phase 4 结转，待开源发布主线收敛后恢复 |
| T-013 | 新增 Skill: `testing-strategy` | Skills Engineer | TODO | P2 | T-010 | 从 Phase 4 结转，待开源发布主线收敛后恢复 |
| T-014 | 新增 Skill: `docker-deployment` | Skills Engineer | TODO | P2 | T-010 | 从 Phase 4 结转，待开源发布主线收敛后恢复 |

### Phase 5 结转 Backlog

| ID | Task | Owner | Status | Priority | Dependencies | Notes |
|----|------|-------|--------|----------|--------------|-------|
| T-040 | 在 Windows + PowerShell 环境补验安装与验证链路 | QA | DEFERRED | P0 | T-031, T-032, T-036 | 从 Phase 5 结转，待具备 PowerShell 的 Windows 环境后恢复执行 |

### 文档分层架构 MVP (Doc Tiered Architecture)

> **来源:** `docs/1_prd/prd_feature_doc-tiered-architecture.md`
> **愿景:** `docs/0_discovery/vision_feature_doc-tiered-architecture.md`

| ID | Task | Owner | Status | Priority | Dependencies | Notes |
|----|------|-------|--------|----------|--------------|-------|
| T-041 | 设计归档目录结构与 TASK_BOARD 热区格式 | Architect | DONE | P0 | — | 已完成：架构设计落盘于 `architecture.md` § 9，契约落盘于 `system_interfaces.md` § 11 |
| T-042 | 执行现有 TASK_BOARD 首次迁移 | Skills Engineer | DONE | P0 | T-041 | Phase 1-5 内容迁移至归档文件 + 生成 INDEX.md + TASK_BOARD 瘦身至 ~100 行 |
| T-043 | 改造 `orch-sprint-start` 增加归档逻辑 | Skills Engineer | DONE | P0 | T-041, T-042 | Sprint 轮转时自动归档已完成 Phase + 更新索引 |
| T-044 | 适配 `orch-dispatch` / `orch-verify` / `orch-status` 读写路径 | Skills Engineer | DONE | P1 | T-043 | 3 个 Orch Skill 小幅更新，适配分层读写 |
| T-045 | 验证归档完整性与热区 token 量 | QA | DONE | P0 | T-042, T-043 | 逐行比对零丢失 + 热区 ≤100 行 + token ↓50%+ |
| T-046 | Skill-Creator Eval 收尾 | Skills Engineer | DONE | P1 | T-043, T-044, T-045 | 改造后 Skill 的 Eval 驱动闭环验证 |

---

## Handoff History

### 2026-03-27
- **[Orchestrator → Skills Engineer]** T-042 已分发：执行现有 TASK_BOARD 首次迁移，将 Phase 1-5 历史内容迁移至 `archive/` 归档文件，生成 INDEX.md，TASK_BOARD 瘦身至 ~100 行
- **[Skills Engineer → Orchestrator]** T-042 已完成：5 个归档文件 (`phase_1.md` ~ `phase_5.md`) + `INDEX.md` 已创建，TASK_BOARD 瘦身为热区格式

### 2026-03-30
- **[Orchestrator → Skills Engineer]** T-043 已分发：改造 `orch-sprint-start` 增加 Step 2.5 归档外迁逻辑，使 Sprint 轮转时自动归档已完成 Phase 至 `archive/` 并更新索引
- **[Skills Engineer → Orchestrator]** T-043 已完成：SKILL.md 新增 Step 2.5（4 个子步骤对齐 § 11.1），references 新增归档外迁模板和校验项，4 个分发目标已同步
- **[Orchestrator → QA]** T-045 已分发：验证归档完整性与热区 token 量，逐行比对零丢失、热区 ≤100 行、token ↓50%+，产出验证报告
- **[QA → Orchestrator]** T-045 已完成（PASS）：56/56 ID 零丢失、10/10 日期段落完整、热区 70 行、token ↓67.7%，2 个 Minor 偏差无 Critical
- **[Orchestrator → Skills Engineer]** T-044 已分发：适配 3 个 Orch Skill 读写路径，orch-status 主改造（§ 11.7），orch-dispatch/orch-verify 增加分层上下文说明
- **[Skills Engineer → Orchestrator]** T-044 已完成：orch-status 增加归档摘要读取+报告归档头部行+历史对比按需加载，orch-dispatch/orch-verify 各增加 1 行冷热分层说明，4 个分发目标已同步
- **[Orchestrator → Skills Engineer]** T-046 已分发：为 4 个改造后 Orch Skill 执行 Eval 收尾，创建 iteration-2 snapshot、更新 assertions、产出 eval_assessment
- **[Skills Engineer → Orchestrator]** T-046 已完成：4 个 iteration-2 skill-snapshot 已创建，6 个新 assertions 覆盖归档感知行为，4 个 eval_assessment.md + 总结报告已产出
