# T-017 执行日志 — Skills Engineer

> **任务:** 修复 `install.ps1` / `install.sh` 的 Merge-Skills 系列函数为增量合并
> **执行者:** Skills Engineer
> **日期:** 2026-03-12
> **状态:** DONE

---

## 问题分析

4 个合并函数（`Merge-Skills`、`Merge-Skills-Flat`、`merge_skills`、`merge_skills_flat`）在执行前都会 `rm -rf` 整个目标目录，导致用户通过其他渠道安装的 Skill（如 Anthropic 官方 Skill-Creator）被误删。

## 修改内容

### install.ps1

- **`Merge-Skills`（第 50-56 行）**: 移除整体 `Remove-Item` + `New-Item` 模式，改为遍历 `$SkillsSource` 下各子目录，对每个子目录精准删除目标同名目录后重新复制。
- **`Merge-Skills-Flat`（第 58-72 行）**: 同样移除整体删除，改为按 SKILL.md 发现的每个 Skill 目录精准替换目标中的同名子目录。

### install.sh

- **`merge_skills`（第 46-54 行）**: 移除 `rm -rf "$target_dir"`，改为遍历 `$SKILLS_SOURCE/*/` 逐个覆盖。
- **`merge_skills_flat`（第 56-69 行）**: 移除 `rm -rf "$target_dir"`，改为按 SKILL.md 发现的每个 Skill 目录精准替换。

## 验证结果

1. `install.ps1` 运行成功，所有工具适配文件正常生成
2. `~/.claude/skills/` 下创建的 `_test-external-skill/` 在安装后仍然存在（增量合并验证通过）
3. 本仓库管理的 17 个 Skill 全部正确同步到 `~/.claude/skills/`
4. `test.ps1` 结构验证 17/17 通过，0 错误

## 未修改的部分

- `Merge-GlobalRules` / `merge_global_rules` — 已是增量模式，未改动
- Rules 相关逻辑（3.1 ~ 3.7 段）— 未改动
- 脚本整体结构 — 未改动
