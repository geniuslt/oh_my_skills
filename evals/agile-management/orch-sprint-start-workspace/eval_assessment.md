# Eval Assessment: orch-sprint-start

## 1. 改造摘要

T-043 为 orch-sprint-start 新增了 **Step 2.5 Archive Phase to Cold Storage**，引入归档外迁机制：将已完成 Phase 迁移到 `docs/master/archive/phase_{N}.md`，更新 `INDEX.md`，并从 TASK_BOARD 热区删除已迁移内容，最后执行 zero-loss 校验。同时在 Reference Quick Lookup 表中新增了 Archive Migration Templates 和 Archive Contract 两个条目。

## 2. Snapshot Diff 摘要

| 维度 | iteration-1 | iteration-2 |
|------|-------------|-------------|
| 语言 | 中文 | 英文（T-043 翻译） |
| 总行数 | ~160 行 | 205 行 |
| Step 2.5 | 不存在 | 新增 4 个子步骤（CREATE / UPDATE INDEX / DELETE / VERIFY） |
| Reference 表 | 2 行 | 4 行（新增 Archive Migration + Archive Contract） |
| Few-Shot | 无归档外迁示例 | 保持不变（未新增 Step 2.5 示例） |

## 3. Assertions 覆盖分析

| 新增行为 | 对应 Assertion | 覆盖状态 |
|----------|---------------|----------|
| Step 2.5 归档外迁到 archive/ | `archive_to_cold_storage`（eval-1 新增） | 已覆盖 |
| 现有 archive_format_correct | 保留 | 仍有效 |
| 现有 completed_tasks_table | 保留 | 仍有效 |

eval-2/eval-3 的现有 assertions 未新增归档外迁断言，因为这两个场景（carryover / empty-backlog）的 Phase 并非全部 DONE，不触发 Step 2.5。

## 4. 回归风险评估

- **低风险**：Step 2.5 是新增步骤，不修改 Step 1-4 的逻辑，现有 assertions 仍然有效
- **关注点**：Step 2.5 的 zero-loss 校验如果失败，会中断后续步骤，需要在 full eval run 中验证中断行为
- **现有 baseline**：with_skill 100% / without_skill 65%，预期 iteration-2 不低于此水平

## 5. 结论与建议

- iteration-2 snapshot 已更新，新增 `archive_to_cold_storage` assertion 覆盖 Step 2.5
- 现有 3 个 eval 场景仍然有效，无需修改 prompt
- **建议**：在资源允许时执行 iteration-2 full eval run，重点验证 eval-1 的 `archive_to_cold_storage` assertion 通过率
