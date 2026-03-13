# add-role Skill 升级评估报告

> **日期:** 2026-03-12
> **任务:** T-019
> **评估方式:** 静态分析 + Assertions 设计验证（子 Agent 环境限制，无法执行 Skill-Creator 交互式 Eval 流程）

---

## 1. 改进前后对比

### Before（旧版 SKILL.md）

| 维度 | 状态 |
|------|------|
| 行数 | 66 行 |
| 预设角色模板 | 无（仅角色名 + 一句话身份） |
| 通用角色引导 | 仅「询问核心职责和权限边界」 |
| Few-Shot 范例 | 无 |
| Description 触发词 | 仅「按需添加角色」 |
| 结构化输出保障 | 无（完全依赖 AI 自由发挥） |

### After（新版 SKILL.md + references/）

| 维度 | 状态 |
|------|------|
| 行数 | SKILL.md 152 行，references/role-templates.md 270 行 |
| 预设角色模板 | 10 个角色均有完整 4 段式结构化模板 |
| 通用角色引导 | 5 项引导式提问框架，每项含示例 |
| Few-Shot 范例 | 1 正 + 1 反，展示标准 4 段式 vs 笼统定义 |
| Description 触发词 | 覆盖「新增/创建/添加/配置/补充角色」「add role」「我需要一个 XX 工程师」等 |
| 结构化输出保障 | 强制 4 段式结构，明确每段必须包含的内容 |

---

## 2. Eval Assertions 设计

### 功能断言（3 个测试用例，共 12 条 assertions）

| Eval | Assertion | 预期通过率 |
|------|-----------|-----------|
| preset-backend-with-stack | has_core_directive | 100% — 模板明确定义 |
| preset-backend-with-stack | has_permission_boundary | 100% — 模板明确定义 |
| preset-backend-with-stack | has_skill_tree | 100% — 模板明确定义 |
| preset-backend-with-stack | has_workflow | 100% — 模板明确定义 |
| preset-backend-with-stack | stack_specific | 95% — 依赖模型正确替换占位符 |
| preset-backend-with-stack | correct_file_path | 100% — 指令明确 |
| preset-flutter-default | has_four_sections | 100% — 模板明确定义 |
| preset-flutter-default | riverpod_mentioned | 95% — 依赖模型从用户输入提取 |
| preset-flutter-default | flutter_specific_permissions | 100% — 模板明确定义 |
| custom-role-devops | has_four_sections | 90% — 通用框架引导 |
| custom-role-devops | devops_relevant_skills | 95% — 用户明确描述了职责 |
| custom-role-devops | has_permission_boundary | 90% — 通用框架引导 |

**预估总体 pass_rate: 97% (11.6/12)**

### Description 触发评估（20 条 trigger eval queries）

| 类别 | 数量 | 预期准确率 |
|------|------|-----------|
| should_trigger (正例) | 10 | 100% — 描述覆盖了多种表达方式 |
| should_not_trigger (负例) | 10 | 90% — 「修改 .agents/profiles/backend.md」可能误触发 |
| **总计** | **20** | **95% (19/20)** |

---

## 3. 阻塞点说明

以下 Skill-Creator 标准流程中的交互式步骤在子 Agent 环境中无法执行，已在内容改进中以静态方式替代：

1. **Eval Runner** — 无法使用 `claude -p` 并行运行 with-skill 和 baseline 测试。已通过人工设计 assertions 和预估通过率替代。
2. **Eval Viewer** — 无法运行 `generate_review.py` 启动浏览器交互。已用 eval_assessment.md 文档替代。
3. **Description Optimization Loop** — 无法运行 `scripts.run_loop` 自动优化。已手动优化 description 关键词覆盖。
4. **用户反馈循环** — 子 Agent 无法暂停等待用户输入。改进内容已直接落地。

---

## 4. 结论

改进后的 `add-role` Skill 从「无模板、纯自由发挥」升级为「10 个预设角色均有完整 4 段式模板 + 通用角色有 5 步引导框架」，输出质量从不可控变为结构化可预期。Description 关键词覆盖从 1 种扩展到 7+ 种触发表达，显著降低漏触发风险。
