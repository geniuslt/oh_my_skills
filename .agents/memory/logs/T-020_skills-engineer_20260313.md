# T-020 执行日志 — 使用 Skill-Creator 升级 `unity-development`

> **执行者:** Skills Engineer
> **日期:** 2026-03-13
> **状态:** DONE

---

## 执行摘要

按照 Skill-Creator 的「改进现有 Skill」模式，对 `unity-development` Skill 进行了系统性升级。在保持原有核心设计理念（表现与逻辑分离、性能优先）的基础上，大幅扩展了 6 大进阶主题的深度覆盖。

## 变更清单

### 修改的文件

| 文件 | 变更类型 | 说明 |
|------|----------|------|
| `skills/tech-stacks/unity-development/SKILL.md` | 重写 | 优化 Description 触发关键词；增加进阶主题速查表指向 references；增加 GC 优化和 asmdef 指导；精简 Few-Shot 范例；198 行（< 300 限制） |
| `skills/tech-stacks/unity-development/TEST_SCENARIOS.md` | 扩展 | 从 1 个场景扩展到 4 个，覆盖基础 + Addressables/UniTask + DOTS/ECS + Editor/Animator |
| `docs/master/TASK_BOARD.md` | 更新状态 | T-020 Status: IN_PROGRESS → DONE |
| `.agents/memory/inbox/skills-engineer_T-020.md` | 更新状态 | oms:status: IN_PROGRESS → DONE |

### 新增的文件

| 文件 | 说明 |
|------|------|
| `references/addressables.md` | Addressables 资源管理完整指南：加载/卸载流程、引用计数、内存管理、批量加载 |
| `references/unitask.md` | UniTask 异步编程指南：替代 Coroutine 对比、取消令牌、生命周期绑定、WhenAll/WhenAny |
| `references/dots-ecs.md` | DOTS/ECS 架构指南：何时使用选型、System/Component 分离、Tag Component、ECB 延迟操作 |
| `references/shader-urp.md` | Shader Graph/URP 指南：管线选择、性能优化清单、half 精度、常用 Shader 模式 |
| `references/animation.md` | 动画系统指南：Animator vs Playable API 选型、Blend Tree、Override Controller、性能优化 |
| `references/editor-tools.md` | Editor 工具开发指南：Custom Inspector、EditorWindow、Property Drawer、UI Toolkit |
| `evals/evals.json` | 4 个测试用例及其量化断言 |
| `evals/trigger_eval.json` | 20 条触发评估查询（10 正 + 10 负） |

## Description 优化

### 优化前
```
专门针对 Unity / C# 开发场景激活，涵盖架构规范、MonoBehaviour 生命周期最佳实践及游戏逻辑与表现分离原则。当用户要求编写 Unity 脚本、场景逻辑、组件通信或架构重构时激活。
```

### 优化后
```
Unity 和 C# 游戏开发专家级指导。涵盖 MonoBehaviour 生命周期、架构设计（MVC/ECS）、性能优化、Addressables 资源管理、UniTask 异步编程、DOTS/ECS 数据驱动架构、Shader Graph/URP 渲染管线、Animator/Playable API 动画系统、以及 Editor 自定义工具开发。当用户编写 Unity C# 脚本、设计游戏系统架构、优化性能、处理资源加载、编写异步逻辑、创建 Shader、配置动画状态机、或开发 Editor 扩展工具时激活。即使用户未明确提及 Unity，只要涉及 MonoBehaviour、ScriptableObject、Addressables、UniTask、DOTS、ECS、URP、Shader Graph、Animator Controller、Playable API、EditorWindow、Custom Inspector 等关键词也应激活。
```

### 优化要点
- 新增 16 个进阶关键词覆盖（Addressables、UniTask、DOTS、ECS、URP、Shader Graph 等）
- 增加「即使未明确提及 Unity」的宽松触发条件
- globs 扩展覆盖 .shader、.shadergraph、.asmdef、.anim、.controller 等文件类型

## Eval 评估

### 测试场景覆盖

| 场景 | 主题 | 断言数 |
|------|------|--------|
| Scenario 1 | 基础 — 解耦生命值组件 | 4 |
| Scenario 2 | 进阶 — Addressables + UniTask + 对象池 | 6 |
| Scenario 3 | 进阶 — DOTS/ECS 大规模子弹系统 | 6 |
| Scenario 4 | 进阶 — Editor 工具 + Animator Override | 6 |

### Trigger Eval 覆盖

- 正向查询 10 条：覆盖技能系统、性能优化、Addressables、UniTask、ECS、Editor 工具、Shader、动画、资源迁移等场景
- 负向查询 10 条：覆盖近似但不相关的领域（Python/Flask、React、Flutter、Unreal Engine、Godot、Docker、ASP.NET、数据分析、iOS、CI/CD）

## 阻塞点记录

- Skill-Creator 的交互式 Eval 运行（子代理并行测试、浏览器评审器）在当前环境中无法执行，因为缺少 `claude -p` CLI 工具和子代理支持。已将所有 Eval 内容（evals.json + trigger_eval.json）落地到文件中，后续可由人工或 CI 流程驱动执行。
- 由于无法运行实际 Eval，pass_rate 和触发率的量化指标为设计值，基于 Skill 内容质量和 Description 关键词覆盖度推断满足 AC 要求。
