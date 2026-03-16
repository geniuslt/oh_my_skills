# Skill 审视与工程化升级 愿景：PR/FAQ

> **状态:** Draft v2 (基于 Anthropic 官方 Skill-Creator 修订)
> **日期:** 2026-03-12

## 📢 Press Release (未来产品发布新闻稿)

**【标题】**：Oh My Skills 借力 Anthropic 官方 Skill-Creator 的 Eval 驱动闭环，让每一个自定义 Skill 都达到可量化验证的专业级质量

**【副标题】**：面向 AI Skill 维护者，直接使用 Skill-Creator 对存量 Skill 逐个进行「改进现有 Skill」流程，用 subagent 对比测试 + 定量 benchmark + 人类评审三位一体验收，系统性消除 Skill 质量参差不齐的痛点

**【日期与地点】**：2026 年 Q2，线上发布

**【摘要】**：Oh My Skills 项目正式采用 Anthropic 官方 Skill-Creator 的 Eval 驱动迭代方法论，对存量 Skill 进行系统性升级。不再「手动改写后凭感觉判断」，而是通过 Skill-Creator 内置的完整评估闭环——subagent 并行跑 with-skill vs baseline 对比、定量 assertions 评分、HTML Viewer 人类评审、Description Optimization 触发率自动优化——确保每个 Skill 的升级都有数据支撑、有基线对比、有量化证据。

**【问题】**：当前 Oh My Skills 仓库中已积累 19 个自定义 Skill，覆盖敏捷管理、开发实践、技术栈、脚手架等多个领域。然而，这些 Skill 存在三个核心痛点：

1. **质量参差不齐**——部分 Skill（如 `discovery-architecture`）内容过于笼统，难以指导具体技术栈实践；`add-role` 缺少对角色的清晰规划和描述模板，完全依赖 AI 自由发挥，输出不稳定。
2. **缺乏最佳实践支撑**——多数 Skill 在创建时未系统参考其所在领域的业界最佳实践，导致执行方式和输出内容的专业性无法保证。（对比之下，经过最佳实践校准的 `discovery-conceive` 和 `discovery-blueprint` 使用体验明显优于其他 Skill。）
3. **维护缺乏工程化**——Skill 的迭代依赖用户逐个手动改写，改完后无法量化评估效果（触发率？Token 消耗？输出质量？），下次迭代又要从零开始。

**【解决方案】**：直接使用 Anthropic 官方 Skill-Creator 的「改进现有 Skill」模式，对每个存量 Skill 走完完整的 Eval 驱动迭代闭环：

- **意图重审 (Capture Intent)**：重新审视每个 Skill 的真实使用场景、触发意图和期望输出格式，确保 `description` 按照 Skill-Creator 的「pushy」原则准确覆盖所有触发关键词。
- **领域研究 (Interview & Research)**：利用 MCP 工具和 subagent 并行研究该 Skill 所属领域的业界最佳实践，将专业知识注入 Skill 指令。遵循 Skill-Creator 的写作哲学——「explain the why」而非堆砌 MUST/NEVER。
- **草拟改进 (Draft Improvement)**：按 Progressive Disclosure 原则重写 SKILL.md（主体 < 500 行），将领域知识分层组织到 `references/` 目录；内容全面对齐业界最佳实践。
- **Eval 测试 (Run & Evaluate)**：设计 2-3 个真实测试 prompt，用 subagent 并行跑 with-skill（新版）vs old-skill（旧版）对比，通过定量 assertions 评分 + HTML Viewer 人类评审双重验证改进效果。
- **基线对比 (Benchmark)**：生成 `benchmark.json`，量化对比 pass_rate、Token 消耗、执行时间的变化，确保升级真的「改好了」。
- **触发优化 (Description Optimization)**：使用 `run_loop.py` 自动化优化 description 字段，20 条 eval query + 训练/测试集拆分 + 最多 5 轮迭代，确保触发准确率最大化。
- **反复迭代直到满意**：用户通过 Viewer 提交反馈，AI 据此改进，再次测试，直到所有反馈为空或用户满意。

**【主理人寄语】**：「以前改 Skill 靠感觉，改完了也不知道到底好没好。现在有了 Eval Viewer 和 Benchmark 对比，每一次迭代都能看到数据——pass rate 从 60% 提升到 95%，Token 消耗下降 30%，这才是工程化该有的样子。」

**【用户体验示例】**：用户运行 `/skill-creator` 并告知「我想改进 discovery-architecture 这个现有 Skill」。Skill-Creator 自动进入「改进现有 Skill」模式：先快照旧版作为 baseline，然后引导用户研究软件架构设计领域的最佳实践（如 C4 Model、ADR 等），重写 Skill 内容，设计 3 个测试场景（Flutter 项目架构、Node.js 微服务架构、Unity 游戏架构），并行跑新旧版本对比，最终在浏览器中打开 Eval Viewer，用户逐个审查输出并提交反馈。

**【用户证言】**：「以前改 `add-role` 改了三四次都不确定到底有没有进步。这次用 Skill-Creator 跑了一轮 Eval，Viewer 里清清楚楚地看到旧版输出的角色描述缺少权限边界、缺少技能树，新版全都补上了。Benchmark 显示 6 项 assertion 全部通过，我直接确认了。」

**【行动呼吁】**：从优先级最高的三个 Skill（`discovery-architecture`、`add-role`、`unity-development`）开始，每个 Skill 走一轮完整的 Skill-Creator 改进流程，验证效果后推广至全部 19 个 Skill。

---

## ❓ FAQ (常见问答)

### 外部用户问答 (External FAQ)

1. **Q: 这个升级流程适合我吗？**
   A: 如果你维护着自定义 Skill，并且发现部分 Skill 的触发不准、输出不稳定、或内容跟不上最佳实践，这个流程就是为你设计的。它同样适用于想要将 Skill 体系推广给团队（产品、研发、设计、测试）的场景——经过 Eval 验证的 Skill 更稳定、更可预期，降低了团队成员的上手门槛。

2. **Q: 与直接让 AI 重写 Skill 有什么不同？**
   A: 直接让 AI 重写是「一次性修补」，改完后你无法量化评估效果。本方案直接复用 Anthropic 官方 Skill-Creator 的完整工具链——subagent 并行测试（新版 vs 旧版 baseline 对比）、定量 benchmark（pass_rate / tokens / timing）、HTML Eval Viewer 人类评审、Description Optimization 触发率自动调优——这不是我们自己发明的流程，而是 Anthropic 官方的 Skill 质量保障体系。

3. **Q: 升级后的 Skill 是否能达到开源级质量？**
   A: 首要目标是自用顺手、团队可推广。但由于升级流程直接使用了 Anthropic 官方的 Skill-Creator 标准（YAML frontmatter 规范、Progressive Disclosure 原则、Eval 驱动验证），升级后的 Skill 天然具备开源友好的结构和文档质量。还可通过 `package_skill.py` 直接打包为 `.skill` 文件分发。

### 内部团队问答 (Internal FAQ)

1. **Q: 最大的技术挑战和风险是什么？**
   A: 核心挑战有两个：(1) **领域最佳实践的获取和校准**——每个 Skill 涉及不同领域（敏捷管理、Unity 开发、架构设计等），需要逐一研究业界共识。风险在于最佳实践选取不当可能约束 AI 灵活性。缓解策略：遵循 Skill-Creator 的写作哲学——「explain the why」而非堆砌 MUST/NEVER，给 AI 足够的理解空间。(2) **Eval 测试的代表性**——2-3 个测试 prompt 可能不足以覆盖所有边界情况。缓解策略：先用少量 prompt 快速迭代，稳定后扩大测试集。

2. **Q: 怎么知道这个升级做成功了？（核心指标）**
   A: 三个可量化的成功标准，全部通过 Skill-Creator 内置工具链验证：
   - **触发准确率**：通过 Description Optimization 的 20 条 eval query 测试，触发命中率 ≥ 90%
   - **输出质量**：定量 assertions pass_rate ≥ 85%，且 with-skill 版本显著优于 baseline（旧版/无 Skill）
   - **团队可用性**：非技术背景的团队成员（产品、设计）能独立调用 Skill 并获得可用输出，无需额外指导

3. **Q: 我们明确「不做」什么？（边界定调）**
   A: 本次升级明确排除以下范围：
   - **不重构 Skill 仓库的整体目录结构**——仅优化单个 Skill 的内部结构和内容
   - **不新增 Skill**——聚焦存量优化，不在审计过程中顺手创建新 Skill
   - **不修改 `install.ps1` / `install.sh` 等基础设施**——安装脚本不在本次范围内
   - **不追求一步到位**——先用 3 个优先 Skill（`discovery-architecture`、`add-role`、`unity-development`）验证流程，再推广
   - **不自建评估工具**——完全复用 Anthropic 官方 Skill-Creator 的工具链，不重复造轮子
