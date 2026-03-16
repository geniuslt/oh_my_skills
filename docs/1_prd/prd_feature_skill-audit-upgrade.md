# Skill 审视与工程化升级 Lean PRD

> **状态:** Draft
> **负责人:** Orchestrator (PM 角色暂缺)
> **日期:** 2026-03-12

## 1. 核心目标 (Objective & Value)

- **问题 (Problem)**: Oh My Skills 仓库中 19 个存量 Skill 质量参差不齐——部分 Skill 内容过于笼统（如 `discovery-architecture` 无法指导具体技术栈）、输出不稳定（如 `add-role` 完全靠 AI 自由发挥）、缺乏领域最佳实践支撑；同时 Skill 的迭代维护缺少工程化手段，改完无法量化评估效果。此外，仓库的 `.system/skill-creator` 仍是 OpenAI Codex 版本，`install.ps1` 的 `Merge-Skills-Flat` 函数会将其覆盖到 `~/.claude/skills/`，导致 Anthropic 官方 Skill-Creator 被错误替换。
- **价值主张 (Value Proposition)**: 直接使用 Anthropic 官方 Skill-Creator 的 Eval 驱动迭代闭环，对每个存量 Skill 进行可量化验证的系统性升级，同时修复安装脚本的覆盖风险，确保工具链长期可用。

## 2. 核心受众 (Target Personas)

- **Persona 1**: Skill 维护者（项目所有者），日常创建和迭代 Skill，需要稳定可靠的触发和高质量的输出
- **Persona 2**: 团队成员（产品、研发、设计、测试），在各自项目中调用 Skill，需要无需额外指导即可上手使用

## 3. 用户故事地图核心骨架 (Story Mapping Backbone)

- [修复基础设施：清理 .system 中的 OpenAI 版 Skill-Creator，修复 install.ps1 防止覆盖] → [逐个 Skill 使用 /skill-creator 走完「改进现有 Skill」闭环] → [验证升级效果，推广至全部 Skill]

## 4. 成功指标 (Success Metrics / KPIs)

- **触发准确率**: 通过 Description Optimization 的 20 条 eval query 测试，触发命中率 ≥ 90%
- **输出质量**: 定量 assertions pass_rate ≥ 85%，with-skill 版本显著优于 baseline
- **安装安全性**: `install.ps1` 执行后不再覆盖 `~/.claude/skills/` 中非本仓库管理的 Skill（如官方 Skill-Creator）

## 5. 绝对不做 (Out-of-Scope / Non-Goals)

- ❌ 绝对不做：本轮不新增任何 Skill（聚焦存量优化）
- ❌ 绝对不做：不自建评估工具——完全复用 Anthropic 官方 Skill-Creator 工具链
- ❌ 绝对不做：不做全部 19 个 Skill 的一次性升级——先验证 3 个优先 Skill，再推广
