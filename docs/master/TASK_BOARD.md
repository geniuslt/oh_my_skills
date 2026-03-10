# Task Board - oh_my_skills 任务看板

> **用途:** 集中管理所有 Skill 开发任务，唯一真相源 (SSOT)
> **维护者:** Orchestrator
> **最后更新:** 2026-03-09 14:51

---

## ~~Phase 1 - 项目初始化~~ ✅ DONE — 2026-03-06

> **归档摘要:** 完成 12/12 个任务 | 0 个阻塞 | 2026-03-06 归档
> **遗留任务:** 无

### 完成内容
- 行业调研 + 方案设计
- 仓库骨架搭建（README、install.ps1、.gitignore）
- 4 个全局 Rules（language、thinking、safety、quality）
- 3 个 P0 Skills 迁移改造（agent-orchestration、session-handoff、init-agent-project）
- 5 个 P1 Skills 新建（flutter、ios、miniprogram、coding-standards、git-workflow）
- Git 初始化 + install.ps1 分发验证通过

---

## Current Sprint: Phase 2 - 质量加固 & 生态扩展 🚀 IN PROGRESS

> **目标:** 提升现有 Skills 的实用性，补充高频使用场景的 Skills
> **策略:** 先加固已有 Skills 质量，再扩展新领域
> **启动日期:** 2026-03-06

### 关键决策

| 日期 | 决策 | 原因 |
|------|------|------|
| 2026-03-06 | 项目自身也用 agent-orchestration 管理 | 实践自己的 Skill 体系，吃自己的狗粮 |

---

### Sprint 2 任务列表

| ID | Task | Owner | Status | Priority | Dependencies | AC |
|----|------|-------|--------|----------|--------------|-----|
| T-001 | 现有 Skills 质量审查 — 检查所有 8 个 SKILL.md 的 description 是否足够精准触发 | Skills Engineer | DONE | P0 | — | 每个 description 包含至少 3 个触发关键词 |
| T-002 | build.ps1 增加 build.sh 对应的 macOS/Linux 版本 | Skills Engineer | DONE | P1 | — | macOS 可成功运行 build.sh 脚本 |
| T-003 | 新增 Skill: `project-planning` — 需求分析、任务拆解、文档模板 | Skills Engineer | DONE | P1 | — | SKILL.md 符合标准，含实用模板 |
| T-004 | 新增 Skill: `prompt-engineering` — Prompt 设计最佳实践 | Skills Engineer | DONE | P1 | — | 覆盖 CoT、Few-Shot、结构化输出等技术 |
| T-005 | 新增 Community Skill: `vue-element-plus` — Vue 3 + Element Plus 模式 | Skills Engineer | DONE | P2 | — | 可从 community/ 复制到项目使用 |
| T-006 | 新增 Community Skill: `supabase-patterns` — Edge Functions、RLS、Migration | Skills Engineer | DONE | P2 | — | 覆盖你之前项目中的常用模式 |
| T-007 | README 增加 Skill 目录索引 — 自动生成或手动维护 | Skills Engineer | DONE | P2 | — | 用户可在 README 快速浏览所有可用 Skills |

---

## Completed Tasks

| ID | Task | Owner | Completed | Notes |
|----|------|-------|-----------|-------|
| (Phase 1 全部任务) | 见上方归档 | — | 2026-03-06 | 首次构建完成 |
| T-001 | 现有 Skills 质量审查 | Skills Engineer | 2026-03-06 | 4/8 个 description 优化，全部达标 |
| T-002 | build.ps1 增加 build.sh 对应的 macOS/Linux 版本 | Skills Engineer | 2026-03-09 | 基于 build.ps1 从头编写了 bash 版脚本 |
| T-003 | 新增 Skill: project-planning | Skills Engineer | 2026-03-09 | 覆盖需求分析、用户故事、WBS、MoSCoW 排序、PRD 模板 |
| T-004 | 新增 Skill: prompt-engineering | Skills Engineer | 2026-03-09 | 新增 prompt 设计最佳实践，包含角色、CoT、Few-Shot 及结构化输出约束，含测试场景 |
| T-005 | 新增 Community Skill: vue-element-plus | Skills Engineer | 2026-03-09 | 基于 Browser Subagent 生成了包含 defineModel, script setup 和 rules 验证的 Element Plus 最佳实践 |
| T-006 | 新增 Community Skill: supabase-patterns | Skills Engineer | 2026-03-10 | 新增 supabase-patterns，覆盖 Edge Functions、RLS、Migration 模式 |
| T-007 | README 增加 Skill 目录索引 | Skills Engineer | 2026-03-09 | 创建了 automation script (generate-readme-index.ps1/sh) 实现自动提取 Title+Desc 并渲染到 README |

---

## Backlog（未来考虑）

| ID | Task | Priority | Notes |
|----|------|----------|-------|
| B-001 | 新增 Skill: `docker-deployment` | P2 | Docker + CI/CD 部署 |
| B-002 | 新增 Skill: `testing-strategy` | P2 | 测试策略与模板 |
| B-003 | 新增 Skill: `api-design` | P2 | RESTful / GraphQL API 设计规范 |
| B-004 | 新增 Skill: `database-design` | P2 | 数据库设计与 Migration 模式 |
| B-005 | 实现 Skill 依赖声明 | P3 | SKILL.md 支持声明前置 Skill |
| B-006 | 实现 Skill 版本机制 | P3 | 支持语义化版本号 |

---

## Handoff History

### 2026-03-06
- **[Init]** Phase 1 完成，项目初始化与首批 Skills 构建完毕
- **[Sprint 切换]** Phase 1 → Phase 2 质量加固 & 生态扩展
- **[Skills Engineer → Orchestrator]** T-001 验收通过 — 8 个 description 全部达标（≥3 触发关键词）

### 2026-03-09
- **[Skills Engineer → Orchestrator]** T-002 验收通过 — 添加了跨平台 `build.sh` 脚本以覆盖 macOS 和 Linux 用户
- **[Orchestrator → Skills Engineer]** T-003 已分发：新增 project-planning Skill
- **[Skills Engineer → Orchestrator]** T-003 验收通过 — 创建 project-planning Skill，含 5 步执行流程和 2 种文档模板
- **[Orchestrator → Skills Engineer]** T-005 已分发：新增 Community Skill: vue-element-plus
- **[Orchestrator → Skills Engineer]** T-007 已分发：README 增加 Skill 目录索引 — 自动生成或手动维护

### 2026-03-10
- **[Orchestrator → Skills Engineer]** T-006 已分发：新增 Community Skill: supabase-patterns
- **[Skills Engineer → Orchestrator]** T-006 验收通过 — 增加了 Edge Functions、RLS 和 Migration 的最佳实践，通过了结构测试
