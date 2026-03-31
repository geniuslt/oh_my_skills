# Eval Assessment: orch-status

## 1. 改造摘要

T-044 为 orch-status 引入了三项归档感知增强：
1. **Step 1** 新增 Archive Summary 子步骤 — 读取 TASK_BOARD 顶部归档摘要块
2. **Step 3** 报告模板新增 `**Archive:**` 行 — 展示已归档 Phase 范围和任务总数
3. **Step 4** 新增规则 6 — 历史对比需按需加载 `archive/INDEX.md` 和 `archive/phase_{N}.md`
4. **Step 5** 新增 Board Grooming 约束 — 仅操作热区，archive/ 只读

## 2. Snapshot Diff 摘要

| 维度 | iteration-1 | iteration-2 |
|------|-------------|-------------|
| 语言 | 中文 | 英文（T-044 翻译） |
| 总行数 | ~180 行 | 210 行 |
| Step 1 Archive Summary | 不存在 | 新增子步骤 |
| Step 3 Report Archive 行 | 不存在 | 新增模板字段 |
| Step 4 规则 6 | 不存在 | 新增历史对比加载规则 |
| Step 5 热区约束 | 不存在 | 新增只读约束说明 |

## 3. Assertions 覆盖分析

| 新增行为 | 对应 Assertion | 覆盖状态 |
|----------|---------------|----------|
| 报告包含归档摘要行（eval-1） | `archive_summary_in_report`（新增） | 已覆盖 |
| Step 1 读取 Archive Summary | 被 `reads_full_taskboard` 隐含覆盖 | 已覆盖 |
| Step 4 规则 6 历史对比 | 现有 eval 场景未触发历史对比请求 | 未直接覆盖 |
| Step 5 热区约束 | 现有 `no_task_deletion` 部分覆盖 | 部分覆盖 |

**覆盖缺口**：Step 4 规则 6（历史对比按需加载）无对应 eval 场景。建议后续新增 eval-4 场景，prompt 中包含「和上一期对比下」以触发归档加载行为。

## 4. 回归风险评估

- **低风险**：新增行为为增量添加，不修改现有统计和报告生成逻辑
- **关注点**：如果 TASK_BOARD 没有 Archive Summary 块，Step 1 应优雅跳过（SKILL.md 已注明 skip）
- **现有 baseline**：with_skill 100% / without_skill 63%

## 5. 结论与建议

- iteration-2 snapshot 已更新，eval-1 新增 `archive_summary_in_report` assertion
- **建议**：后续新增 eval-4 场景覆盖历史对比加载行为（Step 4 规则 6）
- **建议**：iteration-2 full eval run 为中优先级，因 orch-status 改造范围最大
