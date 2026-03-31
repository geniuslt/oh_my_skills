# T-046 Eval Assessment Summary

> **Date:** 2026-03-30
> **Scope:** orch-sprint-start, orch-dispatch, orch-verify, orch-status
> **Related Tasks:** T-043 (sprint-start Step 2.5), T-044 (dispatch/verify/status tiered paths)

---

## 1. 各 Skill 改造范围速览

| Skill | 改造来源 | 核心变更 | 影响程度 |
|-------|---------|---------|---------|
| orch-sprint-start | T-043 | 新增 Step 2.5 归档外迁（4 个子步骤） | 中 |
| orch-dispatch | T-044 | Step 1 新增冷热分层 Note | 低 |
| orch-verify | T-044 | Step 1 新增热区边界 Note | 低 |
| orch-status | T-044 | Step 1/3/4/5 多处归档感知增强 | 中 |

## 2. Assertions 更新摘要

| Skill | 新增 Assertion | 覆盖的 Eval |
|-------|---------------|------------|
| orch-sprint-start | `archive_to_cold_storage` | eval-1 |
| orch-dispatch | `tiered_context_awareness` | eval-1, eval-2 |
| orch-verify | `hot_zone_only` | eval-1, eval-3 |
| orch-status | `archive_summary_in_report` | eval-1 |

共新增 **6 个 assertions**（跨 4 个 evals.json），全部 JSON 格式校验通过。

## 3. Iteration-1 Baseline 数据回顾

| Skill | with_skill Pass Rate | without_skill Pass Rate | Delta |
|-------|---------------------|------------------------|-------|
| orch-sprint-start | 100% (20/20) | 65% (13/20) | +35% |
| orch-dispatch | 100% (20/20) | 62.5% (11/20) | +37.5% |
| orch-verify | 100% (22/22) | 64% (14/22) | +36.3% |
| orch-status | 100% (19/19) | 63% (12/19) | +36.7% |

4 个 Skill 在 iteration-1 均达到 with_skill 100% 的基线水平。

## 4. 回归风险总评

| 风险等级 | 说明 |
|---------|------|
| **orch-sprint-start** — 低 | Step 2.5 是新增步骤，不影响 Step 1-4 逻辑 |
| **orch-dispatch** — 极低 | 仅新增指导性 Note |
| **orch-verify** — 极低 | 仅新增约束性 Note |
| **orch-status** — 低 | 多处增量变更，但不修改核心统计逻辑 |

所有现有 eval 场景仍然有效，iteration-1 baseline assertions 不受影响。

## 5. 后续建议

1. **orch-status eval-4 新增**（P2）：建议新增一个「历史对比」场景，prompt 包含跨 Phase 对比需求，以验证 Step 4 规则 6 的 archive 按需加载行为
2. **Iteration-2 Full Eval Run 优先级**：
   - orch-sprint-start — 中优先级（Step 2.5 需验证）
   - orch-status — 中优先级（改造范围最大）
   - orch-dispatch / orch-verify — 低优先级（可合并到批量 eval）
3. **预期结果**：iteration-2 with_skill pass rate 应维持 100%，新增 assertions 不应导致回归
