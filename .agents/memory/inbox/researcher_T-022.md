---
oms:status: DONE
---

# [Researcher] T-022: 调研优质 GitHub 开源项目准备度与发布基线

> **优先级:** P1
> **前置:** 无
> **分发时间:** 2026-03-18
> **当前状态:** 已完成，待验收

---

## 任务目标

本任务用于回答一个非常具体的问题：`oh_my_skills` 在什么条件下才算具备「适合公开开源」的最低发布基线。  
调研重点不是泛泛而谈「开源很好」，而是要站在普通使用者和潜在贡献者的视角，提炼优质 GitHub 开源项目在定位表达、上手体验、文档完整性、社区机制和可信度上的共性要求。  
最终产出需要帮助主理人区分「开源前必须完成的准备项」和「开源后可持续迭代的增强项」，并明确当前仓库距离该基线还差什么。

## 已有代码（勿修改，只读参考）

### `README.md`
- 当前项目对外的核心介绍页，需评估其定位表达、价值传达和上手闭环是否足够支撑开源首访体验。

### `.agents/profiles/researcher.md`
- 当前角色边界和标准作业流，执行时需严格遵循。

### `docs/0_discovery/vision_feature_skill-audit-upgrade.md`
- 可参考当前项目如何表达阶段性目标与愿景。

### `docs/best-practices/agent-rules-research.md`
- 仓库中已有的研究型文档样式，可借鉴其调研写法和对比方式。

### `docs/master/TASK_BOARD.md`
- 用于理解当前项目所处阶段，以及后续可能衔接的实施任务。

## 后端 API / 接口约定

不适用。

## 需要创建 / 修改的文件

### `docs/research/open-source-readiness-benchmark.md`（新建）
- 输出优质 GitHub 开源项目的对标研究报告。
- 至少包含以下章节：
  - 调研目标与样本选择标准
  - 对标项目清单与选择理由
  - 对标维度矩阵
  - 优质开源项目的共性基线
  - `oh_my_skills` 当前状态差距分析
  - 开源前必须项 / 建议项 / 后续增强项

### `docs/research/open-source-launch-checklist.md`（新建）
- 产出一份面向主理人的发布前检查清单。
- 需要按优先级拆分为 `P0 必须完成`、`P1 建议首批补齐`、`P2 开源后演进` 三层。

## 测试要求

- 文档结构完整性自检：两份文档的必备章节齐全，标题层级清晰。
- 证据可追溯性检查：每个关键结论都能追溯到对应的 GitHub 仓库、官方文档或项目规范页面。
- 结论可执行性检查：每条「必须项」都能被转化为后续任务，而不是抽象口号。

## 遵循规范 (Guidelines)

开始前请优先阅读并遵循以下内容：

- `skills/agile-management/discovery-conceive/SKILL.md`
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/researcher.md`

## 验收标准 (AC)

- [ ] 至少调研 `6` 个优质 GitHub 开源项目，其中至少 `3` 个与 AI Agent、开发者工具或工作流工具高度相关
- [ ] 报告至少覆盖 `8` 个对标维度，至少包含：定位表达、README 结构、安装体验、Quick Start、示例、License、贡献流程、社区机制
- [ ] 明确输出一份 `oh_my_skills` 的差距分析，按 `P0 / P1 / P2` 标注优先级
- [ ] 明确区分「开源前必须项」与「开源后可迭代项」，避免把所有改进都误判为发布阻塞项
- [ ] 发布前检查清单可直接用于后续任务拆解，且每项都具备可验证的完成标准

## 注意事项

1. 优先使用项目官方仓库页面、官方文档、贡献指南和发布说明作为一手来源，避免只看二手总结。
2. 调研重点是「可复用的开源发布基线」，不是对所有热门项目做泛泛介绍。
3. 结论必须回到 `oh_my_skills` 当前定位：帮助个人开发者基于 `Skill` 跑通「一人项目」全流程。
4. **不要修改** `skills/`、`scripts/`、`bin/` 或其他实现代码目录。
5. 若发现当前仓库存在明显的开源阻塞项，可在报告中单列 `Release Blockers` 章节。
