# Task Log: T-015 新增 unity-development Skill

**Agent:** Skills Engineer
**Date:** 2026-03-10
**Task:** T-015 - 编写专门针对 Unity/C# 场景的开发技能

## 执行摘要
1. 基于 `SKILL.template.md`，在 `skills/tech-stacks/` 目录下创建了 `unity-development/SKILL.md`。
2. 配置了 `globs: ["*.cs", "*.unity", "*.prefab", "*.asset", "Assets/**/*.cs"]` 特征匹配。
3. 明确定义了技术栈门槛：
   - 必须贯彻逻辑层与表现层 (MonoBehaviour) 分离。
   - 避免在 `Update` 等生命周期方法中执行昂贵轮询操作（如 `Find`, `GetComponent`）。
   - 规定事件通信和对象池最佳实践。
4. 提供了一段详细的 `Good` 和 `Bad` Many-Shot 代码示例（如在 Bad 示例中展示在 Update 中获取 UI 和进行字符串分配）。
5. 同步加入了 `TEST_SCENARIOS.md` 及针对血条更新逻辑的具体测试 AC，用于校验将来的质量。

## 验收结果
- ✅ 脚本创建及结构合规性验证通过 (`.\test.ps1` 校验)。
- ✅ 包含了全部必须章节 (Technical Stack, Few-Shot 范例)。
- ✅ Inbox T-015 流转状态变更为 `DONE`。

## 下一步
交回用户检阅成果，并等待分配后续开发流转任务（如 T-011 `api-design`）。
