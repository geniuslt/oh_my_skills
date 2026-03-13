---
oms:status: DONE
---

# [Skills Engineer] T-021c: 批量升级第 3 批技术栈 Skill

> **优先级:** P1
> **前置:** T-021a ✅
> **分发时间:** 2026-03-13

---

## 任务目标

批量升级以下 3 个技术栈 Skill。这些 Skill 为特定平台的开发提供深度架构和编码指导，升级后应达到与 `unity-development`（标杆）同等的深度和质量。

### 升级目标清单

| # | Skill | 路径 | 当前行数 | 升级重点 |
|---|-------|------|---------|---------|
| 1 | `oms-flutter-development` | `skills/tech-stacks/flutter-development/SKILL.md` | 176 行 | 补充 Riverpod/Bloc 架构示例、Widget 测试模板、平台通道 (Platform Channel) 指南 |
| 2 | `oms-ios-development` | `skills/tech-stacks/ios-development/SKILL.md` | 246 行 | 补充 SwiftUI/TCA 架构模板、Combine 数据流示例、App Store 审核清单 |
| 3 | `oms-miniprogram-development` | `skills/tech-stacks/miniprogram-development/SKILL.md` | 253 行 | 补充 Taro/UniApp 跨端适配示例、小程序性能优化清单、分包加载策略 |

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 完整工作流，**必须完整阅读**

### 同类标杆：已升级的 `unity-development`
- `skills/tech-stacks/unity-development/SKILL.md` + `references/`（6 个参考文件）
- 这是同属 tech-stacks 类别的标杆，直接对标其升级模式和深度

## 后端 API / 接口约定

不适用

## 需要创建 / 修改的文件

对以上 3 个 Skill，每个都需要：

1. **修改 `SKILL.md`** — 优化 Description 触发关键词、增强执行步骤指导深度、添加 Few-Shot 正反范例
2. **新建 `references/` 目录** — 按 Progressive Disclosure 拆分详细模板和示例，保持 SKILL.md < 300 行

## 测试要求

对每个 Skill 执行手动评估：
1. Description 触发关键词覆盖度评估
2. 内容深度和模板实用性评估

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)

- [ ] 3 个 Skill 全部完成 Skill-Creator 升级闭环
- [ ] 每个 Skill 都有 `references/` 目录，内含详细模板和示例
- [ ] 每个 Skill 的 SKILL.md < 300 行
- [ ] 每个 Skill 都有正反 Few-Shot 范例
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **参照 `unity-development`** 作为同类标杆对标
2. **不要修改** 已升级的 Skill
3. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
4. 每个 Skill 保持其核心设计理念不变，重点是补充深度和模板
5. 交互式 Eval 步骤如无法执行，将内容改进先落地，在日志中标注
