# T-031 安装复现与 Quick Start 问题清单

> 任务: `QA / T-031`
> 日期: 2026-03-20

## 问题记录

### Q-031-001

- 分类: `blocker`
- 平台: Unix-like
- 影响范围: `test.sh` 仓库级 smoke
- 复现步骤:
  1. 在当前机器上确认 bash 版本为 `3.2.57`
  2. 在仓库根目录执行 `bash ./test.sh`
- 期望结果: 脚本完成结构验证并输出 PASS / WARN / FAIL 汇总
- 实际结果: 脚本在 `print_result()` 中报错 `local: -n: invalid option`，退出码 `2`
- 证据:
  - 命令输出: `./test.sh: line 92: local: -n: invalid option`
  - 代码位置: [`test.sh`](../../test.sh):92-93
  - bash 版本: `/bin/bash 3.2.57(1)-release`
- 建议承接任务: `T-032`
- 当前状态: 已由 `T-032` 修复并在 `bash ./test.sh` 与 `HOME="$(mktemp -d)" bash ./install.sh && bash ./test.sh` 链路中复验通过

### Q-031-002

- 分类: `blocker`
- 平台: Windows 路径
- 影响范围: `install.ps1` / `test.ps1`
- 复现步骤:
  1. 在当前环境检查 `pwsh` / `powershell`
  2. 运行 `pwsh -NoLogo -NoProfile -File ./install.ps1` 或 `./test.ps1`
- 期望结果: PowerShell 脚本可在 Windows 路径执行并给出安装 / smoke 结果
- 实际结果: 当前环境缺少 PowerShell 运行时，无法执行 Windows 路径
- 证据:
  - 命令输出: 未找到 `pwsh` / `powershell`
  - 环境信息: 当前主机为 macOS，仅能验证 Unix-like 路径
- 建议承接任务: 无，需在具备 PowerShell 的 Windows 环境重跑验证

### Q-031-003

- 分类: `warning`
- 平台: Repo-wide / Level 0 静态扫描
- 影响范围: `skills/` 与 `community/` 的结构验证覆盖度
- 复现步骤:
  1. 复用 `Level 0 Validation` 口径对 `SKILL.md`、`TEST_SCENARIOS.md` 做手工扫描
  2. 统计缺失测试场景文件和场景标题的条目
- 期望结果: 所有被扫描 Skill 都具备 `TEST_SCENARIOS.md`，且文件内包含 `## 场景`
- 实际结果: `19` 个 Skill 扫描结果中出现 `17` 个 warning，`0` 个 failure
- 证据:
  - 缺少 `TEST_SCENARIOS.md`: `skills/agile-management/discovery-architecture/SKILL.md`, `skills/agile-management/discovery-blueprint/SKILL.md`, `skills/agile-management/discovery-conceive/SKILL.md`, `skills/agile-management/orch-dispatch/SKILL.md`, `skills/agile-management/orch-sprint-start/SKILL.md`, `skills/agile-management/orch-status/SKILL.md`, `skills/agile-management/orch-verify/SKILL.md`, `skills/dev-practices/coding-standards/SKILL.md`, `skills/dev-practices/git-workflow/SKILL.md`, `skills/dev-practices/session-handoff/SKILL.md`, `skills/scaffold/add-role/SKILL.md`, `skills/scaffold/init-agent-project/SKILL.md`, `skills/tech-stacks/flutter-development/SKILL.md`, `skills/tech-stacks/ios-development/SKILL.md`, `skills/tech-stacks/miniprogram-development/SKILL.md`
  - `TEST_SCENARIOS.md` 缺少 `## 场景`: `community/supabase-patterns/SKILL.md`, `skills/tech-stacks/unity-development/SKILL.md`
- 建议承接任务: `T-036`
