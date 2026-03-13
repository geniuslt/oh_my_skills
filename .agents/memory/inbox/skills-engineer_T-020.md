---
oms:status: DONE
---

# [Skills Engineer] T-020: 使用 Skill-Creator 升级 `unity-development`

> **优先级:** P1
> **前置:** T-017 ✅
> **分发时间:** 2026-03-13

---

## 任务目标

使用 Anthropic 官方 Skill-Creator 的「改进现有 Skill」模式，对 `unity-development` Skill 进行系统性升级。当前该 Skill 已有基础的架构规范和 MVC 分离要求，但缺乏对 Unity 进阶实践的深度覆盖。需要扩展 Addressables、UniTask、DOTS/ECS、Shader Graph、动画系统等进阶主题，并通过 Eval 驱动闭环量化验证改进效果。

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 完整工作流
- **必须完整阅读此文件**来了解改进流程

### `docs/1_prd/prd_feature_skill-audit-upgrade.md`
- 本轮升级 PRD，定义成功指标

### `skills/tech-stacks/unity-development/TEST_SCENARIOS.md`
- 已有 1 个测试场景（生命值管理组件），可在此基础上扩展

## 后端 API / 接口约定

不适用（本任务为 Skill 内容升级，不涉及 API）

## 需要创建 / 修改的文件

### `skills/tech-stacks/unity-development/SKILL.md`（修改）
当前 Skill 路径。重点改进方向：

1. **扩展进阶实践覆盖** — 当前只覆盖基础的 MonoBehaviour 生命周期和 MVC 分离，需要增加：
   - **Addressables 资源管理** — 加载/卸载流程、引用计数、内存管理
   - **UniTask 异步编程** — 替代 Coroutine 的场景、取消令牌、生命周期绑定
   - **DOTS/ECS 基础** — 何时使用 ECS vs MonoBehaviour、System/Component 分离原则
   - **Shader Graph / URP** — 性能友好的 Shader 编写原则
   - **动画系统** — Animator Controller vs Playable API 的选型指导
   - **Editor 工具** — Custom Inspector / EditorWindow 编写规范

2. **优化 Description** — 增加进阶关键词触发覆盖（Addressables、UniTask、DOTS、ECS、Shader、动画等）

3. **增强 Few-Shot 范例** — 补充进阶场景的正反面示例

4. **按 Progressive Disclosure 拆分** — 进阶内容拆入 `references/` 目录，SKILL.md 保持 < 300 行

### `skills/tech-stacks/unity-development/references/`（可能新建）
- 按主题拆分的详细参考指南（如 `addressables.md`、`unitask.md`、`dots-ecs.md` 等）

## 测试要求

按照 Skill-Creator 标准流程执行：
1. **Eval 测试**：在已有 1 个测试场景基础上扩展到 ≥ 3 个（覆盖基础 + 进阶场景）
2. **断言评估**：设定可量化的 assertions
3. **Description Optimization**：生成 20 条 trigger eval 查询（10 正 + 10 负），优化触发描述
4. **迭代改进**：基于 Eval 结果迭代直到达标

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)

- [ ] 走完 Skill-Creator「改进现有 Skill」闭环（Eval → Grading → Feedback → Iteration）
- [ ] 覆盖 Addressables、UniTask、DOTS/ECS 等进阶实践
- [ ] Eval 定量 assertions pass_rate ≥ 85%
- [ ] Description Optimization 触发率 ≥ 90%（20 条 eval query 中正确触发/拒绝 ≥ 18 条）
- [ ] SKILL.md < 300 行，进阶内容通过 references/ 拆分
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **必须先完整阅读 `~/.claude/skills/skill-creator/SKILL.md`** 来了解改进流程
2. Skill-Creator 的交互式步骤如无法执行，请将内容改进先落地，在日志中标注阻塞点
3. **不要修改** 其他 Skill 的文件
4. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
5. 保持现有的核心设计理念不变（表现与逻辑分离、性能优先），在此基础上扩展深度
