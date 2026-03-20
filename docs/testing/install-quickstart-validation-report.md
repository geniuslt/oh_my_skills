# T-031 安装复现与 Quick Start 验证报告

> 任务: `QA / T-031`
> 日期: 2026-03-20
> 结论: 已完成证据采集与问题归档，当前存在可追踪阻塞项

## 1. 执行环境

- 主机平台: macOS
- Shell: `/bin/bash` 3.2.57
- Windows 运行时: 当前环境未安装 `pwsh` / `powershell`
- 验证方式: 在仓库根目录执行真实脚本，并使用临时 `HOME` 避免污染本机用户目录

## 2. 运行记录

| 平台 / 路径 | 命令 | 退出码 | 结果判定 | 关键观察 |
|---|---|---:|---|---|
| Windows 路径 | `pwsh -NoLogo -NoProfile -File ./install.ps1` / `./test.ps1` | N/A | `BLOCKED` | 当前环境缺少 PowerShell 运行时，无法执行 `install.ps1` / `test.ps1` |
| Unix-like 安装 | `HOME="$(mktemp -d)" bash ./install.sh` | `0` | `PASS` | 安装脚本成功生成适配产物，并将仓库资产合并到临时 `HOME` |
| Unix-like smoke | `bash ./test.sh` | `2` | `BLOCKED` | `test.sh` 在 bash 3.2 下因 `local -n` 报错，未进入完整结构检查 |
| Level 0 静态扫描 | 复用 `Level 0 Validation` 口径做手工结构扫描 | `0` | `WARN` | 19 个 Skill 扫描结果无硬失败，但有 17 个非阻断警告 |

## 3. 证据摘要

### 3.1 Unix-like 安装结果

- `install.sh` 执行成功，退出码 `0`
- 控制台摘要显示 Cursor、Windsurf、Copilot、Claude Code、Antigravity、Gemini CLI、Roo Code / Codex 的适配文件均已生成
- 临时 `HOME` 下生成了目标产物，例如 `.claude/CLAUDE.md`、`.codex/AGENTS.md`、`.gemini/system_prompt.txt`、`.roo/rules/oh_my_skills_global.md`

### 3.2 Unix-like smoke 结果

- `bash ./test.sh` 退出码 `2`
- 实际报错为 `local: -n: invalid option`
- 报错定位在 `test.sh` 的 `print_result()`，脚本使用了 bash nameref

### 3.3 Quick Start walkthrough

- `README.md` 中的 `Quick Start`、`Example`、`Support` 入口都可直接发现
- `install.sh` 可按 README 的最短路径执行成功
- `test.sh` 作为 README 中的下一步验证入口，在当前 bash 3.2 环境被阻断，因此 Quick Start 没有形成完整闭环
- `Example` 入口本身已可达，`docs/examples/reading-list-walkthrough.md` 也已存在

### 3.4 Level 0 静态扫描

- 扫描对象: `skills/` 与 `community/` 下的 `SKILL.md`
- 总数: `19`
- 结果: `WARN=17`, `FAIL=0`
- 主要警告: 多个 Skill 缺少 `TEST_SCENARIOS.md`，少数 Skill 的测试场景文件缺少 `## 场景` 级标题

## 4. 结果判定

- `Windows` 路径: `BLOCKED`
- `Unix-like install.sh`: `PASS`
- `Unix-like test.sh`: `BLOCKED`
- `Level 0`: `WARN`
- `Quick Start walkthrough`: `PARTIAL`，因为验证步骤在本机 bash 3.2 下被阻断

## 5. 问题索引

详见 [install-quickstart-issues.md](./install-quickstart-issues.md)。

