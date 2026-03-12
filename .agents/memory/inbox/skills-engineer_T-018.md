---
oms:status: DONE
---

# [Skills Engineer] T-018: 使用 Skill-Creator 升级 `discovery-architecture`

> **优先级:** P0
> **前置:** T-017 ✅
> **分发时间:** 2026-03-12

---

## 任务目标

使用 Anthropic 官方 Skill-Creator 的「改进现有 Skill」模式，对 `discovery-architecture` Skill 进行系统性升级。当前该 Skill 内容偏笼统，缺乏对不同技术栈场景（Web 后端、游戏客户端、移动端 App）的针对性深度指导。需要通过 Skill-Creator 的 Eval 驱动闭环流程来量化验证改进效果。

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 的完整工作流定义，包含 Eval 测试、断言评估、Grader/Comparator/Analyzer 子 Agent、Description Optimization 等完整闭环
- **必须完整阅读此文件**来了解改进流程

### `docs/1_prd/prd_feature_skill-audit-upgrade.md`
- 本轮升级的 PRD，定义了成功指标：pass_rate ≥ 85%、Description Optimization 触发率 ≥ 90%

### `.agents/profiles/skills-engineer.md`
- 你的角色 Profile

## 后端 API / 接口约定

不适用（本任务为 Skill 内容升级，不涉及 API）

## 需要创建 / 修改的文件

### `skills/agile-management/discovery-architecture/SKILL.md`（修改）
当前 Skill 路径。需要通过 Skill-Creator 流程改进内容，重点方向包括但不限于：
- 强化各技术栈场景的架构设计指导深度（Web 后端的 DB Schema + API 契约、Unity 的子系统模块划分、移动端的状态管理架构）
- 改进 CHECKPOINT 机制的指导清晰度
- 优化 `description` 字段以提高触发准确率
- 确保 Step 间的逻辑衔接紧密且无歧义

## 测试要求

按照 Skill-Creator 的标准流程执行：
1. **Eval 测试**：创建测试用例，并行运行 with-skill 和 baseline 对比
2. **断言评估**：设定可量化的 assertions，Grader 评估 pass_rate
3. **Description Optimization**：生成 20 条 trigger eval 查询（10 正 + 10 负），优化触发描述
4. **迭代改进**：基于 Eval 结果和用户反馈，迭代直到达标

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)

- [ ] 走完 Skill-Creator「改进现有 Skill」闭环（Eval → Grading → Feedback → Iteration）
- [ ] 内容对齐架构设计最佳实践，覆盖 Web 后端、游戏客户端、移动端 App 等多场景
- [ ] Eval 定量 assertions pass_rate ≥ 85%
- [ ] Description Optimization 触发率 ≥ 90%（20 条 eval query 中正确触发/拒绝 ≥ 18 条）
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **必须先完整阅读 `~/.claude/skills/skill-creator/SKILL.md`** 来了解 Skill-Creator 的改进工作流，严格按其定义的流程执行
2. Skill-Creator 流程中的 Eval Viewer 和用户反馈环节是**交互式的** — 如果无法启动 Eval Viewer 或收集用户反馈，请在报告中标注阻塞点，将已完成的内容改进先落地
3. **不要修改** 其他 Skill 的文件
4. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
5. 改进时注意保持 Skill 的核心设计理念不变：交互式多 CHECKPOINT 架构设计流程，严禁越权编写业务代码
