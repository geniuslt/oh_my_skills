# Inbox 简报模板库

本文件为 `oms-orch-dispatch` Skill 的参考资料，包含不同任务类型的 Inbox 简报模板。分发任务时根据任务类型选择对应模板。

---

## 1. 代码开发类任务模板

适用于需要编写或修改代码的任务（如 API 开发、页面开发、组件开发）。

```markdown
---
oms:status: IN_PROGRESS
---

# [{角色名}] {任务ID}: {任务名称}

> **优先级:** {P0/P1/P2}
> **前置:** {前置任务ID} ✅ / 无
> **分发时间:** {今天日期}

---

## 任务目标
{用 2-4 句话描述要实现什么，包含业务背景}

## 已有代码（勿修改，只读参考）
### {文件路径}
- {简要说明当前状态和关键接口}

## 后端 API / 接口约定
### {接口名称}
{HTTP方法} {路径}
Body: {请求体结构}
Response: {响应结构}

## 需要创建 / 修改的文件
### {文件路径}（新建/修改）
{描述该文件要实现的内容，包含关键类/函数签名}

## 测试要求
- 在 `{测试目录}/` 下创建 ≥{N} 个测试
- 覆盖: {列出必须覆盖的核心路径}
- 边界: {列出需要测试的边界条件}

## 遵循规范 (Guidelines)
开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/dev-practices/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `skills/tech-stacks/{相关栈}/SKILL.md` (如适用于当前任务)

## 验收标准 (AC)
- [ ] {可量化的验收条件 1}
- [ ] {可量化的验收条件 2}
- [ ] 所有测试通过
- [ ] 代码符合 coding-standards 规范

## 注意事项
1. {重要约束 — 技术限制或性能要求}
2. **不要修改** `{其他 Agent 的工作目录}`
3. {数据安全相关注意事项}
```

---

## 2. Skill 开发/升级类任务模板

适用于 Oh My Skills 仓库自身的 Skill 新建或升级任务。

```markdown
---
oms:status: IN_PROGRESS
---

# [{角色名}] {任务ID}: {任务名称}

> **优先级:** {P0/P1/P2}
> **前置:** {前置任务ID} ✅ / 无
> **分发时间:** {今天日期}

---

## 任务目标
{用 2-4 句话描述 Skill 升级/创建的目标和预期收益}

### 升级目标清单（如适用）
| # | Skill | 路径 | 当前行数 | 升级重点 |
|---|-------|------|---------|---------|
| 1 | `{skill-name}` | `{path}` | {N} 行 | {具体升级内容} |

## 已有代码（勿修改，只读参考）
### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 完整工作流，**必须完整阅读**

### 已升级的标杆 Skill（参照其升级模式）
- `{标杆路径1}` + `references/`
- `{标杆路径2}` + `references/`

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### 每个 Skill 需要修改/创建的文件
1. **修改 `SKILL.md`** — 优化 Description 触发关键词、增强执行步骤指导深度、添加 Few-Shot 正反范例
2. **新建 `references/` 目录** — 按 Progressive Disclosure 拆分详细模板和示例

## 测试要求
对每个 Skill 执行：
1. 创建 ≥ 2 个测试用例（Eval scenarios）
2. 创建 20 条 trigger eval 查询（10 正 + 10 负）

## 遵循规范 (Guidelines)
开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/dev-practices/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)
- [ ] {N} 个 Skill 全部完成升级闭环
- [ ] 每个 Skill 都有 `references/` 目录，内含详细模板和示例
- [ ] 每个 Skill 的 SKILL.md < 300 行
- [ ] 每个 Skill 都有正反 Few-Shot 范例
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项
1. **必须先完整阅读 Skill-Creator 工作流** 了解改进流程
2. **不要修改** 已升级的标杆 Skill
3. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
4. 每个 Skill 保持核心设计理念不变，重点是补充深度和模板
```

---

## 3. 文档/规划类任务模板

适用于 PRD 编写、架构设计、调研报告等纯文档产出任务。

```markdown
---
oms:status: IN_PROGRESS
---

# [{角色名}] {任务ID}: {任务名称}

> **优先级:** {P0/P1/P2}
> **前置:** {前置任务ID} ✅ / 无
> **分发时间:** {今天日期}

---

## 任务目标
{用 2-4 句话描述文档产出目标和预期受众}

## 已有代码（勿修改，只读参考）
### {参考文档路径}
- {简要说明当前状态和可参考的内容}

## 后端 API / 接口约定
不适用（或列出需要文档化的接口）

## 需要创建 / 修改的文件
### `docs/{目录}/{文件名}.md`（新建/修改）
{描述该文档要包含的核心内容结构}

## 测试要求
- 文档结构完整性自检
- 交叉引用一致性检查

## 遵循规范 (Guidelines)
开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/dev-practices/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)

## 验收标准 (AC)
- [ ] {文档覆盖了所有必要的章节}
- [ ] {术语和格式统一}
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项
1. {增量原则 — 不覆盖已有文档}
2. **不要修改** `{其他 Agent 的工作目录}`
```

---

## 4. 基建/工具类任务模板

适用于脚本编写、CI/CD 配置、构建系统等基础设施任务。

```markdown
---
oms:status: IN_PROGRESS
---

# [{角色名}] {任务ID}: {任务名称}

> **优先级:** {P0/P1/P2}
> **前置:** {前置任务ID} ✅ / 无
> **分发时间:** {今天日期}

---

## 任务目标
{用 2-4 句话描述工具/基建要解决的问题}

## 已有代码（勿修改，只读参考）
### {现有脚本/配置路径}
- {简要说明当前状态和需要兼容的接口}

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### {脚本/配置路径}（新建/修改）
{描述该文件的输入、输出和核心逻辑}

## 测试要求
- 在 {平台} 上验证脚本正常运行
- 测试 {N} 种边界场景（空输入、重复运行、路径不存在等）

## 遵循规范 (Guidelines)
开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/dev-practices/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)

## 验收标准 (AC)
- [ ] {脚本在目标平台上运行通过}
- [ ] {幂等性 — 重复运行不产生副作用}
- [ ] {向后兼容 — 不破坏现有行为}

## 注意事项
1. {跨平台兼容性要求}
2. {安全性 — 不硬编码凭据}
3. **不要修改** `{其他 Agent 的工作目录}`
```
