---
oms:status: DONE
---

# [Skills Engineer] T-015: 新增 Skill unity-development

> **优先级:** P1
> **前置:** T-010 ✅
> **分发时间:** 2026-03-10

---

## 任务目标
基于我们在 T-008 和 T-010 中确立的“高约束、强结构”以及 “globs / 门槛 / Few-Shot” 的最佳实践字典要求，编写专门针对 Unity 和 C# 游戏开发的技能规范。

## 验收标准 (AC)
- 1. 文件创建于 `skills/tech-stacks/unity-development/SKILL.md`，基于 `SKILL.template.md` 骨架搭建。
- 2. `globs` 必须包含 `.cs`, `.unity`, `.prefab`, `.asset` 等 Unity 项目特征文件。
- 3. `Technical Stack & Constraints` 需要明确指定 Unity 生命周期最佳实践（如少用 Update，使用对象池，不要使用 GameObject.Find 等）、跨组件通信方式（事件/单例/依赖注入）、以及游戏展现与数据分离的基础要求。
- 4. `Few-Shot` 包含正反两类示例（例如糟糕的单例实现、未优化的 GetComponent 与规范的依赖解耦）。
- 5. 必须通过结构测试 `.\test.ps1`。
