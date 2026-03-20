---
oms:status: DONE
---

# [Skills Engineer] T-032: 修复安装与首访路径中的阻塞问题

> **优先级:** P0
> **前置:** T-031 ✅
> **分发时间:** 2026-03-20

---

## 任务目标
本任务要修复 `T-031` 已经证据化确认、且属于仓库本身可改动范围内的阻塞项，让 `Gate C` 的 Unix-like 验证链路恢复到可继续推进的状态。当前主阻塞是：`bash ./test.sh` 在 macOS 默认 `/bin/bash 3.2.57` 环境下因 `local -n` 不兼容而直接报错，导致 README 的 `Quick Start` 在本机环境里无法形成完整闭环。你需要聚焦修复这一代码级阻塞，并在不引入新的平台回归的前提下，让 `test.sh` 至少在当前默认 bash 3.2 环境中可运行。Windows 路径缺少 `pwsh` / `powershell` 属于验证环境缺口，不是本任务要“修掉”的代码问题；可以保留为后续复验前置，不要误把环境缺失改写成脚本逻辑。

## 已有代码（勿修改，只读参考）
### `docs/testing/install-quickstart-validation-report.md`
- `T-031` 已确认：`HOME="$(mktemp -d)" bash ./install.sh` 成功，但 `bash ./test.sh` 退出码为 `2`，并阻断 Quick Start 闭环。

### `docs/testing/install-quickstart-issues.md`
- `Q-031-001` 已把 Unix-like 下的 blocker 锁定为 `test.sh` 第 92-93 行使用 `local -n`，与 bash 3.2 不兼容。
- `Q-031-002` 已明确 Windows 路径当前是环境 `BLOCKED`，建议在有 PowerShell 的环境重跑，而不是在本任务中修改脚本去绕过缺失运行时。

### `test.sh`
- 当前仓库级 smoke 入口；`print_result()` 使用 bash nameref，已在 macOS 默认 bash 3.2 中实际复现报错。

### `README.md`
- 当前 `Quick Start` 依赖 `./test.sh` 作为 Unix-like 验证路径。修复必须与 README 的现有最短路径保持一致，避免 README 文案与脚本行为脱节。

### `docs/specs/system_interfaces.md`
- `Gate C` 与 `Level 1 Validation` 要求安装与仓库级 smoke 在目标环境中可重复执行；本任务修复应直接服务这个门禁要求。

### `.agents/memory/logs/T-031_qa_20260320.md`
- QA 已完成复现并确认当前问题属于仓库代码阻塞，而非仅日志推测。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `test.sh`（修改）
- 修复 `print_result()` 对 `local -n` 的依赖，使脚本在 macOS 默认 `/bin/bash 3.2` 环境下也能运行。
- 保持原有验证语义和输出结构尽可能稳定，不要为了兼容性大幅改写整份脚本。
- 修改后要确保脚本仍能处理错误 / warning 聚合，不只是“能跑”。

### `README.md`（仅在必要时最小修改）
- 默认不需要改 README。
- 只有在脚本行为或执行方式必须做轻微澄清时，才允许做最小范围修订；若无需改动，请保持 README 不变。

### `docs/testing/install-quickstart-issues.md`（如有必要最小补充）
- 若修复后需要在原问题下补充“已修复 / 待复验”的说明，可做最小更新；不要重写 QA 结论主体。

### `docs/master/TASK_BOARD.md`（仅标准收尾）
- 仅允许在交付完成后将 `T-032` 状态回写为 `DONE` 并追加 handoff 记录；不得改动其他任务定义。

## 测试要求
- 至少完成以下 5 组验证，并在完成报告中记录：
- 在当前环境执行 `bash --version`，确认目标兼容环境为 macOS 默认 bash 3.2。
- 运行 `bash ./test.sh`，确认不再因 `local -n` 报错退出。
- 如 `test.sh` 仍有后续 warning / fail，需区分“脚本兼容性已修复”与“仓库内容扫描结果”两类结论，不得混为一谈。
- 重新走一次 Unix-like 最短链路：`HOME="$(mktemp -d)" bash ./install.sh` 后接 `bash ./test.sh`，验证 `Quick Start` 的核心脚本路径可以连续执行。
- 如对 README 做了任何修改，需额外确认 `Quick Start` 文案与实际命令保持一致。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/testing/install-quickstart-validation-report.md`
- `docs/testing/install-quickstart-issues.md`
- `docs/specs/system_interfaces.md`

## 验收标准 (AC)
- [ ] `test.sh` 已修复 bash 3.2 与 `local -n` 的兼容性问题，`bash ./test.sh` 不再因该语法直接报错退出。
- [ ] 修复后保留原有仓库级 smoke 的核心语义，不以删除检查逻辑换取“表面通过”。
- [ ] Unix-like 最短路径 `install.sh -> test.sh` 可以连续执行，恢复 `Quick Start` 的核心验证链路。
- [ ] 本任务只修复仓库内可承接的代码阻塞，不把“当前环境缺少 PowerShell”误处理为脚本逻辑修复项。
- [ ] 修改范围控制在必要文件内；如 README 无需调整则保持不变。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是针对 `Skills Engineer` 的临时授权任务：除你原有权限外，本单**额外允许**你修改根目录 `test.sh`，并在必要时最小修改 `README.md`。不要顺手扩散到 `install.ps1`、`install.sh`、`test.ps1` 或其他无关文件。
2. 不要通过要求“用户改 shell”来回避问题；优先修脚本兼容性，让默认环境也能走通。
3. Windows 路径当前缺少 PowerShell 运行时是验证环境阻塞，不是这单的代码修复范围；除非你发现脚本本身还有独立问题，否则不要把它并入本次实现。
