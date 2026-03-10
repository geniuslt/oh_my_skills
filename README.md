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
| [Project Discovery（项目探索与规划）](skills/agile-management/project-discovery/SKILL.md) | `skills/agile-management/project-discovery` | 项目前期探索与规划 — 从构思阶段的头脑风暴，到输出愿景文档，再到与 PM 合作敲定蓝图（PRD与初始看板）。包含两个子命令：oms:conceive（构思发想）和 oms:blueprint（敲定蓝图）。 |
| [Project Management（全局项目管理）](skills/agile-management/project-management/SKILL.md) | `skills/agile-management/project-management` | 全局项目管理与复盘 — 快速总览当前项目的进展，查阅阻塞项；在当前阶段竣工时将日志安全封存归档并开启新一轮开发周期 (Sprint)。包含两个核心子命令：oms:status（查看进度报表）和 oms:sprint-start（启动新 Sprint）。 |
| [Project Orchestration（任务分发与验收）](skills/agile-management/project-orchestration/SKILL.md) | `skills/agile-management/project-orchestration` | 项目核心分发与验收 — 这是全生命周期流转的核心调度引擎。包含两个高频调用的子命令：oms:dispatch（分发派单，基于看板装载上下文唤醒具体执行 Agent）和 oms:verify（验收交付成果，对照 AC 条目判定是否通过并更新状态链）。 |
| [Project Planning（项目规划）](skills/agile-management/project-planning/SKILL.md) | `skills/agile-management/project-planning` | 项目规划与需求分析 — 从模糊想法或构思阶段愿景文档到可执行计划的系统化方法论。输出带有机器可读 YAML 状态标记的 PRD 并填充 TASK_BOARD 依赖图。适用于 PM 角色在 oms:blueprint 阶段主导使用。 |

### Dev Practices

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Coding Standards（编码规范）](skills/dev-practices/coding-standards/SKILL.md) | `skills/dev-practices/coding-standards` | 通用编码规范 — 跨语言的代码质量标准，包括命名约定、函数设计、错误处理、注释规范、代码组织和安全实践。适用于代码编写、代码审查（Code Review）、重构和 Clean Code 改善。 |
| [Git Workflow](skills/dev-practices/git-workflow/SKILL.md) | `skills/dev-practices/git-workflow` | Git 工作流规范 — 包括 commit message 格式（Conventional Commits）、分支命名与策略、PR/MR 规范、合并策略等。适用于 git commit、创建分支、提交代码、代码合并和版本管理。 |
| [prompt-engineering (提示词工程)](skills/dev-practices/prompt-engineering/SKILL.md) | `skills/dev-practices/prompt-engineering` | 提示词工程最佳实践 — 指导 Agent 编写和优化 Prompt，包含角色设定、思维链 (CoT)、少样本 (Few-Shot)、结构化输出防幻觉等技巧。当用户要求设计 prompt、写提示词、生成 prompt、优化 prompt 或写 system prompt 时触发。 |
| [Session Handoff（会话交接）](skills/dev-practices/session-handoff/SKILL.md) | `skills/dev-practices/session-handoff` | 会话上下文交接 — 当对话过长、上下文接近上限或回复质量下降时，采集项目状态快照并生成交接文档和新会话启动提示词。适用于切换会话、新开对话、上下文溢出、延续工作等场景。 |

### Scaffold

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Init Agent Project（初始化项目脚手架）](skills/scaffold/init-agent-project/SKILL.md) | `skills/scaffold/init-agent-project` | 初始化 Agent 协作项目脚手架 — 创建扁平化 profiles 角色池、隔离式 memory 工作区、TASK_BOARD 任务看板。支持按需动态添加角色（oms:add-role）。适用于搭建新项目、启动多 Agent 协作。 |

### Tech Stacks

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Flutter Development](skills/tech-stacks/flutter-development/SKILL.md) | `skills/tech-stacks/flutter-development` | Flutter 跨平台开发最佳实践 — 涵盖 Dart 3.x、Flutter 3.x、Material 3、Riverpod 状态管理、go_router 导航、Dio 网络请求等。适用于 Flutter 项目的开发、代码审查和架构设计。 |
| [iOS Development](skills/tech-stacks/ios-development/SKILL.md) | `skills/tech-stacks/ios-development` | iOS 原生开发最佳实践 — 涵盖 Swift 5.x+、SwiftUI、UIKit、MVVM 架构、Combine/async-await、Swift Package Manager 等。适用于 iOS/iPadOS 原生应用的开发、代码审查和架构设计。 |
| [微信小程序开发](skills/tech-stacks/miniprogram-development/SKILL.md) | `skills/tech-stacks/miniprogram-development` | 微信小程序原生开发最佳实践 — 涵盖 WXML/WXSS/JS(TS)、自定义组件、分包加载、性能优化、wx API 等。适用于微信小程序的开发、代码审查和架构设计。 |

### Community Skills

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [vue-element-plus](community/vue-element-plus/SKILL.md) | `community/vue-element-plus` | 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。在生成中后台页面、表单、表格等涉及 Element Plus 的组件时触发。 |

<!-- SKILLS_INDEX_END -->



