# Oh My Skills — 项目 Agent 协作配置

本项目使用 oh_my_skills 自身的 Agent Skills 体系进行管理，实践"吃自己的狗粮"。

## 项目信息
- **项目名:** oh_my_skills
- **描述:** 个人 Agent Skills 体系 — 一处编写，到处复用
- **看板:** `docs/master/TASK_BOARD.md`

## 角色定义

| 角色 | ROLE_CARD | 职责 |
|------|-----------|------|
| Orchestrator | `.agents/orchestrator/ROLE_CARD.md` | 需求分析、任务拆解、质量把关、进度管理 |
| Skills Engineer | `.agents/engineering_track/skills-engineer/ROLE_CARD.md` | 编写/修改 Skills、调研最佳实践 |

## 工作流

```
用户提出需求
  → Orchestrator 分析并更新 TASK_BOARD
    → Skills Engineer 执行具体 Skill 编写
      → 质量检查（格式 + 内容 + 代码示例）
        → Git 提交（Conventional Commits）
```

## 常用命令

- **查看进度** → 读取 `docs/master/TASK_BOARD.md`
- **启动新 Sprint** → 按 agent-orchestration 的 sprint-start 流程
- **交接会话** → 使用 session-handoff skill
