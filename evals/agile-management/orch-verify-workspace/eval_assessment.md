# Eval Assessment: orch-verify

## 1. 改造摘要

T-044 为 orch-verify 新增了冷热分层感知：Step 1 新增 Note 说明验收操作仅针对热区（TASK_BOARD 当前 Sprint），archive/ 下为冷存储只读文件，不参与当前验收。这是一个边界约束性变更，确保验收操作不越界修改归档文件。

## 2. Snapshot Diff 摘要

| 维度 | iteration-1 | iteration-2 |
|------|-------------|-------------|
| 语言 | 中文 | 英文（T-044 翻译） |
| 总行数 | ~125 行 | 139 行 |
| Step 1 Note | 不存在 | 新增 tiered hot/cold 结构说明 |
| 核心流程 | Step 1-5 | Step 1-5（无变化） |

## 3. Assertions 覆盖分析

| 新增行为 | 对应 Assertion | 覆盖状态 |
|----------|---------------|----------|
| 热区验收边界（eval-1） | `hot_zone_only`（新增） | 已覆盖 |
| 热区验收边界（eval-3） | `hot_zone_only`（新增） | 已覆盖 |
| eval-2 FAIL 场景 | 无需新增（FAIL 判定不涉及冷热边界） | 不适用 |

## 4. 回归风险评估

- **极低风险**：变更仅新增约束性 Note，不修改验收判定逻辑
- **现有 assertions 全部有效**：ac_by_ac_verification、closing_5_check 等核心断言不受影响
- **现有 baseline**：with_skill 100% / without_skill 64%

## 5. 结论与建议

- iteration-2 snapshot 已更新，eval-1 和 eval-3 各新增 `hot_zone_only` assertion
- eval-2（FAIL 场景）验收焦点在代码质量而非归档边界，无需新增断言
- **建议**：iteration-2 full eval run 为低优先级，可合并到下一轮批量 eval 中执行
