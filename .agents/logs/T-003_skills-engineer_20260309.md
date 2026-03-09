# T-003 执行日志 — Skills Engineer

> **任务:** 新增 Skill: `project-planning`
> **执行者:** Skills Engineer (AI Agent)
> **日期:** 2026-03-09
> **状态:** ✅ DONE

---

## 产出清单

### 新建文件
- `skills/project-planning/SKILL.md` — 项目规划 Skill 主文件
- `.agents/inbox/SKILLS-ENGINEER_T-003.md` — 任务 Inbox 简报

### 修改文件
- `docs/master/TASK_BOARD.md` — T-003 状态 TODO → DONE

---

## 实现细节

### Skill 内容结构

`project-planning` Skill 包含 5 个核心步骤：

1. **需求澄清** — 5 维问题框架（目标、用户、范围、约束、成功标准）
2. **用户故事编写** — INVEST 原则 + 标准模板 + S/M/L/XL 估算参考
3. **任务拆解 WBS** — 阶段化分解模板，含依赖标注
4. **优先级排序** — MoSCoW 方法（Must/Should/Could/Won't）
5. **项目计划输出** — 轻量版（小型项目）和 PRD 模板（中大型项目）两种格式

### Description 触发关键词

`项目规划`、`需求分析`、`用户故事`、`任务拆解`、`WBS`、`PRD`、`Sprint Planning`、`Roadmap`

---

## 验收标准核查

- [x] `skills/project-planning/SKILL.md` 存在且遵循标准模板结构
- [x] description 包含 ≥3 个触发关键词（实际包含 8 个）
- [x] 包含可直接使用的文档模板（用户故事模板、WBS 模板、轻量计划模板、PRD 模板）
- [x] 内容实用，不空泛，可指导 Agent 执行具体的项目规划工作流
- [x] `build.ps1` 可正常编译，新 Skill 输出到 adapters/

---

## Agent 反馈 (Feedback)

无阻塞项，无需其他 Agent 配合。

**改进建议：**
- 后续可考虑为该 Skill 补充「技术方案模板」部分，衔接从需求到技术设计的过渡
