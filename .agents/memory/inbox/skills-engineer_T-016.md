---
oms:status: DONE
---

# [Skills Engineer] T-016: 清理仓库 `.system/` 中的 OpenAI 版 skill-creator 和 skill-installer

> **优先级:** P0
> **前置:** 无
> **分发时间:** 2026-03-12

---

## 任务目标

仓库 `skills/.system/` 目录下存放了 OpenAI Codex 版本的 `skill-creator` 和 `skill-installer`，这些内容与本项目无关，且会在 `install.ps1` 的 `Merge-Skills-Flat` 流程中意外覆盖用户 `~/.claude/skills/` 下的官方 Anthropic 版本。需要将整个 `skills/.system/` 目录从仓库中移除，消除覆盖风险。

## 已有代码（勿修改，只读参考）

### `install.ps1` (第 55 行)
- 当前已用 `-Exclude ".system"` 排除了 `.system` 目录的复制，但源码仍存在于仓库中，容易引起混淆

### `install.sh` (第 51-52 行)
- 当前已用 `-not -name ".system"` 排除，同理

### `test.ps1` / `test.sh` / `scripts/generate-readme-index.ps1` / `scripts/generate-readme-index.sh`
- 以上脚本均已包含 `.system` 排除逻辑，移除目录后这些排除逻辑可保留（向前兼容）或清理（更简洁），由你判断

## 后端 API / 接口约定

不适用（本任务为仓库清理，不涉及 API）

## 需要创建 / 修改的文件

### `skills/.system/`（删除整个目录）
移除以下全部内容：
- `skills/.system/skill-creator/` — OpenAI Codex 版 skill-creator（含 SKILL.md、agents/openai.yaml、scripts/、assets/、references/）
- `skills/.system/skill-installer/` — OpenAI Codex 版 skill-installer（含 SKILL.md、agents/openai.yaml、scripts/、assets/）
- `skills/.system/.codex-system-skills.marker` — OpenAI 标记文件

### `.gitignore`（可选修改）
- 考虑添加 `skills/.system/` 到 `.gitignore`，防止未来误提交

## 测试要求

在项目根目录下执行以下验证：
1. 确认 `skills/.system/` 目录不再存在
2. 运行 `test.ps1` 或 `test.sh` 确保现有 Skill 结构验证仍然通过
3. 确认 `install.ps1` / `install.sh` 脚本逻辑不受影响（可 dry-run 或代码审查确认）

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)

## 验收标准 (AC)

- [ ] `skills/.system/skill-creator/` 目录已从仓库中移除
- [ ] `skills/.system/skill-installer/` 目录已从仓库中移除
- [ ] `skills/.system/.codex-system-skills.marker` 文件已移除
- [ ] 运行 `test.ps1` 或 `test.sh` 结构验证通过
- [ ] 现有的 install 脚本（`install.ps1` / `install.sh`）功能不受影响
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **不要修改** `install.ps1` 和 `install.sh` 的核心合并逻辑 — 那是 T-017 的范围
2. 脚本中已有的 `.system` 排除逻辑可以保留，不影响功能
3. 确认删除的是仓库中的文件，**不要触碰** `~/.claude/skills/` 下用户本地已安装的任何内容
4. **不要修改** 其他 Agent 的工作目录（`.agents/profiles/` 等）
