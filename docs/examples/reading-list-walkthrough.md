# 一人项目端到端示例：个人阅读清单

## 概述
本示例围绕一个独立开发者常见的「个人阅读清单」需求展开：记录想读、在读、已读的书，并留下简短笔记。它的目标不是教你写完整产品，而是让首次访问者在约 30 分钟内看懂这套 Skill 体系如何把「点子 -> 需求 -> 项目管理 -> 开发 -> 测试 -> 上线」串成一条可复用的主链路。建议阅读顺序是先看 `README.md` 的 `Quick Start`，再从 `Example` 入口进入本页，最后按需回看单个 Skill。

## 阶段 1: 构思发想
- 使用的 Skill 与路径：`skills/agile-management/discovery-conceive/SKILL.md`
- 阶段输入：一句话想法，例如「我想做一个帮自己管理阅读清单的小工具」
- 关键产出摘要 / 结构示意：
  ```text
  PR/FAQ 草图
  - 问题是什么
  - 谁会用
  - 关键 Job 是什么
  - 目前有哪些假设和风险
  ```
- 阶段输出 / 下一步：得到一份结构化愿景文档，作为下一阶段产品蓝图的输入

## 阶段 2: 产品蓝图
- 使用的 Skill 与路径：`skills/agile-management/discovery-blueprint/SKILL.md`
- 阶段输入：阶段 1 产出的愿景文档
- 关键产出摘要 / 结构示意：
  ```text
  Lean PRD
  - 用户故事地图
  - MoSCoW 优先级
  - MVP 范围
  - TASK_BOARD 初稿
  ```
- 阶段输出 / 下一步：把模糊愿景收敛成可执行的需求和任务顺序

## 阶段 3: 技术架构
- 使用的 Skill 与路径：`skills/agile-management/discovery-architecture/SKILL.md`
- 阶段输入：阶段 2 产出的 Lean PRD
- 关键产出摘要 / 结构示意：
  ```text
  架构草图
  - 数据模型示意
  - 模块拓扑
  - 核心接口契约
  - 目录职责边界
  ```
- 阶段输出 / 下一步：拿到足够清晰的架构轮廓，便于后续分发任务与约束实现边界

## 阶段 4: 任务分发
- 使用的 Skill 与路径：`skills/agile-management/orch-dispatch/SKILL.md`
- 阶段输入：排好优先级的 TASK_BOARD 任务
- 关键产出摘要 / 结构示意：
  ```text
  Inbox 简报
  - 任务目标
  - 验收标准
  - 测试要求
  - 交接约束
  ```
- 阶段输出 / 下一步：把任务拆成可执行工单，交给对应执行角色

## 阶段 5: 编码开发
- 使用的 Skill 与路径：
  - `skills/tech-stacks/flutter-development/SKILL.md`
  - `skills/tech-stacks/ios-development/SKILL.md`
  - `skills/tech-stacks/miniprogram-development/SKILL.md`
  - `skills/tech-stacks/unity-development/SKILL.md`
  - `skills/dev-practices/coding-standards/SKILL.md`
  - `skills/dev-practices/git-workflow/SKILL.md`
- 阶段输入：Inbox 简报中的具体开发任务
- 关键产出摘要 / 结构示意：
  ```text
  开发包
  - 选定一个技术栈 Skill 作为实现锚点
  - 用 coding-standards 保持命名、结构和错误处理一致
  - 用 git-workflow 固化分支、Commit 和 PR 叙事
  - 产出可追溯的小步代码变更
  ```
- 阶段输出 / 下一步：得到符合约束的代码提交，为验收阶段提供可检查对象

## 阶段 6: 任务验收
- 使用的 Skill 与路径：`skills/agile-management/orch-verify/SKILL.md`
- 阶段输入：代码提交、Inbox 验收标准、相关测试结果
- 关键产出摘要 / 结构示意：
  ```text
  验收记录
  - PASS / FAIL / BLOCKED 判定
  - 证据与问题清单
  - TASK_BOARD 状态回写
  ```
- 阶段输出 / 下一步：确认交付是否通过；若未通过，则把问题显式带回开发阶段

## 阶段 7: 阶段迭代
- 使用的 Skill 与路径：`skills/agile-management/orch-sprint-start/SKILL.md`
- 阶段输入：当前 Sprint 的 TASK_BOARD 状态
- 关键产出摘要 / 结构示意：
  ```text
  Sprint 收尾包
  - 已完成任务归档
  - 未完成任务结转
  - 新 Sprint 的起始上下文
  ```
- 阶段输出 / 下一步：完成一轮闭环，进入下一次迭代或新的任务分发

## 回顾
这条 walkthrough 覆盖了 12 个 Skill 入口：`discovery-conceive`、`discovery-blueprint`、`discovery-architecture`、`orch-dispatch`、4 个可选技术栈 Skill、`coding-standards`、`git-workflow`、`orch-verify`、`orch-sprint-start`。它的价值在于把一人项目最容易断裂的环节串起来，让读者知道每个阶段该交给谁、输入什么、产出什么、下一步去哪里。读完后，如果你想深入某个环节，下一步最自然的动作就是打开对应的 `SKILL.md`，而不是先跳去看完整实现。
