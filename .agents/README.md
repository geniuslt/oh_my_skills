# Oh My Skills — 项目 Agent 协作配置

本项目使用 oh_my_skills 自身的 Agent Skills 体系进行维护。

## 项目信息
- **项目名:** oh_my_skills
- **描述:** 个人 Agent Skills 体系 — 一处编写，到处复用
- **维护角色:** Orchestrator（单人项目，一人多角色）

## 工作流

由于这是一个 Skills 管理项目（非代码工程），主要工作流：

1. **新增 Skill** → `skills/{skill-name}/SKILL.md`
2. **修改 Rules** → `rules/{rule-name}.md`
3. **添加 Community Skill** → `community/{skill-name}/SKILL.md`
4. **Git 提交** → 遵循 `git-workflow` skill 中的 Conventional Commits 规范
