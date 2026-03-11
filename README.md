# 🎯 Oh My Skills

> 个人 Agent Skills 体系 — 一处编写，到处复用

基于 [Agent Skills 开放标准](https://agentskills.io)，构建的个人可复用 AI Agent 技能库。

## 支持的工具

| 工具 | 用户级 Skills 路径 | 状态 |
|------|---|---|
| **Claude Code** | `~/.claude/skills/` | ✅ |
| **GitHub Copilot** | `~/.copilot/skills/` | ✅ |
| **Cursor** | `~/.cursor/skills/` | ✅ |
| **Gemini CLI** | `~/.gemini/skills/` | ✅ |
| **Antigravity** | `.agents/skills/` | ✅ |
| **Roo Code / Codex** | `~/.roo/skills/`, `~/.codex/` | ✅ |

## 使用方法

由于不同 AI 助手对全局规则和技能字典库的读取机制各不相同，本项目采取了“源文件 + 预制编译”的方式：

### 1. 编译生成适配文件

在项目根目录下运行构建脚本，它会读取 `rules/` 和 `skills/` 的源文件，并为你合并打包出各大工具直接可用（开箱即用）的配置文件。

## 新建 Skill

你可以参考 `templates/SKILL.template.md`，在 `skills/` 下新建目录并定制你自己的特有技能：

```bash
mkdir skills/my-new-skill
cp templates/SKILL.template.md skills/my-new-skill/SKILL.md
```

完成后，别忘了重新运行一次 `.\install.ps1`，把你的新魔法烧录进 `bin/` 产物里！


## 可用技能索引

<!-- SKILLS_INDEX_START -->

### Agile Management

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [oms-discovery-architecture（敲定技术架构）](skills/agile-management/discovery-architecture/SKILL.md) | `skills/agile-management/discovery-architecture` | 承接 PRD 需求，与 Architect 角色合作，产出系统架构设计、数据库表结构 (Schema) 及核心 API 接口契约说明 (Specs)。 |
| [oms-discovery-blueprint（敲定蓝图）](skills/agile-management/discovery-blueprint/SKILL.md) | `skills/agile-management/discovery-blueprint` | 落实规划需求并生成 TASK_BOARD。基于愿景文档，与 PM 角色合作产出 PRD 与初始看板。 |
| [oms-discovery-conceive（构思发想）](skills/agile-management/discovery-conceive/SKILL.md) | `skills/agile-management/discovery-conceive` | 头脑风暴与需求探索。在项目初期，与 Researcher 角色合作，将模糊的想法转化为有依据的愿景文档。 |
| [oms-orch-dispatch（任务分发）](skills/agile-management/orch-dispatch/SKILL.md) | `skills/agile-management/orch-dispatch` | 作为主理人/领航员，调度分配具体的技能任务给其他具体角色的 AI，创建带有测试要求的前溯简报 (Inbox brief) 并唤醒目标角色执行任务。 |
| [oms-orch-sprint-start（阶段迭代）](skills/agile-management/orch-sprint-start/SKILL.md) | `skills/agile-management/orch-sprint-start` | 收尾当前开发阶段，归档 TASK_BOARD 历史日志，启动新的 Sprint 迭代开发。 |
| [oms-orch-status（状态播报）](skills/agile-management/orch-status/SKILL.md) | `skills/agile-management/orch-status` | 基于 TASK_BOARD 生成当前 Sprint 周期的执行状态、阻塞进度反馈及验收报告摘要。 |
| [oms-orch-verify（任务验收）](skills/agile-management/orch-verify/SKILL.md) | `skills/agile-management/orch-verify` | 验收指定 Agent 完成的任务日志与代码修改，判定结果并同步更新 TASK_BOARD 状态。 |
| [Project Planning（项目规划）](skills/agile-management/project-planning/SKILL.md) | `skills/agile-management/project-planning` | 在项目开发前或阶段性重构前使用。负责输出详尽的技术实现方案，将宏大概念落地为可执行路径。计划的系统化方法论。输出带有机器可读 YAML 状态标记的 PRD 并填充 TASK_BOARD 依赖图。适用于 PM 角色在 oms:blueprint 阶段主导使用。 |

### Dev Practices

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [prompt-engineering (提示词工程)](skills/dev-practices/prompt-engineering/SKILL.md) | `skills/dev-practices/prompt-engineering` | 专门负责编写、优化和重构各类 LLM 的 Prompt（提示词），在需要生成复杂指令或构建基于大模型的流程时激活。 |
| [Session Handoff（会话交接）](skills/dev-practices/session-handoff/SKILL.md) | `skills/dev-practices/session-handoff` | 在长周期开发任务暂缓、或当前对话遇到上下文长度瓶颈需要切换新窗户时激活，生成状态日志以便下一次启动时完美恢复记忆。 |
| [核心关注点](skills/dev-practices/coding-standards/SKILL.md) | `skills/dev-practices/coding-standards` | 开发过程中随时调用，提供项目级别或语言级别的代码风格审查与格式化建议，确保代码提交符合团队规约。 |
| [开始新功能](skills/dev-practices/git-workflow/SKILL.md) | `skills/dev-practices/git-workflow` | 在执行代码版本控制操作（如生成 Commit Message、解决合并冲突、发起 PR/MR）时调用，确保符合团队版本管理规范。 |

### Scaffold

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Init Agent Project（初始化项目脚手架）](skills/scaffold/init-agent-project/SKILL.md) | `skills/scaffold/init-agent-project` | 在全新空目录或只有基础模板的目录中调用，用于快速初始化标准的代码库骨架结构及配置必备工具链。 |
| [oms-scaffold-add-role（按需添加角色）](skills/scaffold/add-role/SKILL.md) | `skills/scaffold/add-role` | 按需添加角色。在项目推进的任何阶段，动态向 .agents/profiles/ 添加新角色卡片。 |

### Community Skills

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Supabase Patterns](community/supabase-patterns/SKILL.md) | `community/supabase-patterns` | Supabase 开发全栈最佳实践指南 — 标准化 Edge Functions 编写、RLS (行级安全) 策略设计、以及数据库 Migration 流水线。涵盖鉴权验证、异常处理与类型安全。 |

### Tech Stacks

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Flutter Development](skills/tech-stacks/flutter-development/SKILL.md) | `skills/tech-stacks/flutter-development` | 在涉及 Flutter/Dart 跨端开发、UI 还原、状态管理重构或插件调用业务场景时激活。 |
| [iOS Development](skills/tech-stacks/ios-development/SKILL.md) | `skills/tech-stacks/ios-development` | 专门针对 Apple 全家桶生态 (iOS/macOS) 的 Swift 和 SwiftUI 开发任务时激活。 |
| [unity-development](skills/tech-stacks/unity-development/SKILL.md) | `skills/tech-stacks/unity-development` | 专门针对 Unity / C# 开发场景激活，涵盖架构规范、MonoBehaviour 生命周期最佳实践及游戏逻辑与表现分离原则。当用户要求编写 Unity 脚本、场景逻辑、组件通信或架构重构时激活。 |
| [微信小程序开发](skills/tech-stacks/miniprogram-development/SKILL.md) | `skills/tech-stacks/miniprogram-development` | 微信小程序 / 跨端小程序 (Taro/UniApp) 开发与调试场景时专属激活。 |

### Community Skills

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [vue-element-plus](community/vue-element-plus/SKILL.md) | `community/vue-element-plus` | 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。在生成中后台页面、表单、表格等涉及 Element Plus 的组件时触发。 |

<!-- SKILLS_INDEX_END -->









