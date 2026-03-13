---
oms:status: DONE
---

# [Skills Engineer] T-019: 使用 Skill-Creator 升级 `add-role`

> **优先级:** P0
> **前置:** T-017 ✅
> **分发时间:** 2026-03-12

---

## 任务目标

使用 Anthropic 官方 Skill-Creator 的「改进现有 Skill」模式，对 `add-role` Skill 进行系统性升级。当前该 Skill 的核心问题是：预设了 10 个角色但没有结构化模板，实际生成的角色 Profile 完全依赖 AI 自由发挥，输出质量不稳定。需要为每个预设角色提供结构化模板，并通过 Eval 驱动闭环量化验证改进效果。

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 的完整工作流定义
- **必须完整阅读此文件**来了解改进流程

### `.agents/profiles/orchestrator.md` 和 `.agents/profiles/skills-engineer.md`
- 已有的高质量角色 Profile 范例，观察其结构模式：
  - 核心指令（一句话身份定位）
  - 权限边界（允许/禁止的操作和目录）
  - 技能树 / 核心职责
  - 标准作业流 / 质量检查清单
- 新生成的角色 Profile 应对齐此结构

### `docs/1_prd/prd_feature_skill-audit-upgrade.md`
- 本轮升级的 PRD，指出 add-role「完全靠 AI 自由发挥」是核心痛点

## 后端 API / 接口约定

不适用（本任务为 Skill 内容升级，不涉及 API）

## 需要创建 / 修改的文件

### `skills/scaffold/add-role/SKILL.md`（修改）
当前 Skill 路径。需要通过 Skill-Creator 流程改进，重点方向：
1. **为每个预设角色提供结构化模板** — 当前 10 个预设角色（researcher、pm、architect、backend、frontend、flutter、ios、brain、qa、designer）只有名称和一句话描述，没有实际模板。需要为每个角色定义清晰的 Profile 结构（参照 orchestrator.md 和 skills-engineer.md 的 4 段式结构）
2. **优化 Description** — 增加触发关键词覆盖（如「新增角色」「创建角色」「添加团队成员」「配置开发者」等）
3. **增强通用角色模板** — 对非预设角色，提供更具体的引导问题和生成框架
4. **添加 Few-Shot 范例** — 正反面示例
5. **按 Progressive Disclosure 拆分** — 角色模板内容较多时，拆入 `references/` 或 `templates/` 目录

### `skills/scaffold/add-role/references/` 或 `templates/`（可能新建）
- 按需存放各预设角色的详细模板，避免主 SKILL.md 过长（< 300 行）

## 测试要求

按照 Skill-Creator 的标准流程执行：
1. **Eval 测试**：创建测试用例，并行运行 with-skill 和 baseline 对比
2. **断言评估**：设定可量化的 assertions（如：生成的 Profile 包含权限边界段、包含标准作业流段等）
3. **Description Optimization**：生成 20 条 trigger eval 查询（10 正 + 10 负），优化触发描述
4. **迭代改进**：基于 Eval 结果迭代直到达标

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)

- [ ] 走完 Skill-Creator「改进现有 Skill」闭环（Eval → Grading → Feedback → Iteration）
- [ ] 每个预设角色（10 个）都有结构化模板，生成的 Profile 质量稳定可控
- [ ] 通用角色（非预设）有明确的引导框架，不再完全自由发挥
- [ ] Eval 定量 assertions pass_rate ≥ 85%
- [ ] Description Optimization 触发率 ≥ 90%（20 条 eval query 中正确触发/拒绝 ≥ 18 条）
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **必须先完整阅读 `~/.claude/skills/skill-creator/SKILL.md`** 来了解改进流程
2. Skill-Creator 流程中的交互式步骤（Eval Viewer、用户反馈），如无法在子 Agent 环境执行，请将内容改进先落地，在日志中标注阻塞点
3. **不要修改** 现有的 `.agents/profiles/orchestrator.md` 和 `.agents/profiles/skills-engineer.md`
4. **不要修改** 其他 Skill 的文件
5. 注意 SKILL.md 行数建议 < 300 行，角色模板内容过多时使用 `references/` 拆分
