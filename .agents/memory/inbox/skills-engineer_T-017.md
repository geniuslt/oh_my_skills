---
oms:status: DONE
---

# [Skills Engineer] T-017: 修复 `install.ps1` 的 `Merge-Skills-Flat` 为增量合并

> **优先级:** P0
> **前置:** T-016 ✅
> **分发时间:** 2026-03-12

---

## 任务目标

当前 `install.ps1` 的 `Merge-Skills-Flat` 函数和 `install.sh` 的 `merge_skills_flat` 函数会先 `rm -rf` 整个目标目录再重建，导致用户通过其他渠道安装的 Skill（如 Anthropic 官方 Skill-Creator）被删除。需要将这两个函数改为**增量覆盖**模式：只覆盖本仓库管理的 Skill 文件夹，保留目标目录中不属于本仓库的 Skill。

同时，`Merge-Skills` 函数（非 Flat 版本，用于 Cursor、Copilot、Antigravity、Gemini、Roo Code）也存在同样的破坏性删除问题，应一并修复为增量合并。

## 已有代码（勿修改，只读参考）

### `install.ps1` 第 23-48 行 `Merge-GlobalRules` 函数
- 此函数已经是增量合并模式（只替换标记区块），可作为设计参考，但逻辑不同，不要修改它

### `install.sh` 第 18-43 行 `merge_global_rules` 函数
- 同上，只读参考

## 后端 API / 接口约定

不适用（本任务为脚本修复，不涉及 API）

## 需要创建 / 修改的文件

### `install.ps1`（修改）

**`Merge-Skills-Flat` 函数（第 58-72 行）**：
- 移除 `Remove-Item -Path $TargetDir -Recurse -Force` 这一行
- 改为：遍历本仓库 `skills/` 下的所有 Skill 文件夹，逐个覆盖到 `$TargetDir` 中对应的子目录
- 如果目标子目录已存在，则删除该子目录后重新复制（精准替换单个 Skill，而非清空整个目录）
- 不属于本仓库的 Skill 文件夹（如官方 Skill-Creator）保持不动

**`Merge-Skills` 函数（第 50-56 行）**：
- 同样的增量合并改造：移除整体删除，改为逐个 Skill 目录覆盖

### `install.sh`（修改）

**`merge_skills_flat` 函数（第 56-69 行）**：
- 同 PowerShell 版本的改造逻辑

**`merge_skills` 函数（第 46-54 行）**：
- 同样的增量合并改造

## 测试要求

进行以下验证：
1. 运行 `install.ps1`，确认 `~/.claude/skills/` 下本仓库的 Skill 被正确同步
2. 在 `~/.claude/skills/` 下手动创建一个测试目录（如 `_test-external-skill/`），运行 `install.ps1` 后确认该目录仍然存在
3. 运行 `test.ps1` 确认 Skill 结构验证通过
4. （如在 bash 环境）对 `install.sh` 执行同样的验证

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)

## 验收标准 (AC)

- [ ] `Merge-Skills-Flat`（install.ps1）不再删除整个 `~/.claude/skills/`，改为增量覆盖本仓库管理的 Skill
- [ ] `merge_skills_flat`（install.sh）同步改造
- [ ] `Merge-Skills`（install.ps1）不再删除整个目标目录，改为增量覆盖
- [ ] `merge_skills`（install.sh）同步改造
- [ ] 运行 `install.ps1` 后，`~/.claude/skills/` 中非本仓库管理的 Skill（如官方 Skill-Creator）不被删除
- [ ] 运行 `install.ps1` 后，本仓库管理的 Skill 被正确同步到目标目录
- [ ] 运行 `test.ps1` 结构验证通过
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **不要修改** `Merge-GlobalRules` / `merge_global_rules` 函数 — 它们已经是增量模式，无需变动
2. **不要修改** 脚本中 Rules 相关的逻辑（第 89-106 行及对应 bash 部分）
3. **不要改动** 脚本的整体结构和各工具适配段（3.1 ~ 3.7），只修改合并函数本身
4. 注意 `Merge-Skills` 的调用方（Cursor、Copilot、Antigravity、Gemini、Roo）和 `Merge-Skills-Flat` 的调用方（Claude）的区别 — 前者保留目录层级，后者扁平化
5. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
