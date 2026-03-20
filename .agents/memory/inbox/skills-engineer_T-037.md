---
oms:status: DONE
---

# [Skills Engineer] T-037: 接入基础 CI 检查

> **优先级:** P1
> **前置:** T-036 ✅
> **分发时间:** 2026-03-20

---

## 任务目标
本任务要为仓库接入一套最小但可持续复用的基础 CI，让当前已经验证过的发布前主链路能在 GitHub Actions 中自动执行，而不是继续依赖手工检查。你需要优先固化 Unix-like 的稳定链路，同时把 Windows runner 一并接入，用于持续暴露跨平台状态。当前 Windows job 的职责是“提供持续信号”，不是阻断当前 Sprint 验收，因此必须以 non-blocking 方式接入，不能让它取代后续 `T-040` 的 Windows 实机补验。

## 已有代码（勿修改，只读参考）
### `docs/testing/release-smoke-checklist.md`
- `Gate C` 已定义 Unix-like `install.sh -> test.sh` 为当前已验证主链路，Windows `install.ps1` / `test.ps1` 仍属于待补验证据。
- 本任务接入的 CI 应服务这些 smoke 项，但不能擅自把“CI 跑过”改写成“已完成 Windows 发布证据”。

### `docs/testing/release-acceptance-criteria.md`
- 当前发布状态仍被 Windows 补验证据阻塞。
- 本任务的 CI 证据属于工程化持续检查，不等价于 `T-040` 的发布前最终补验。

### `test.sh`
- 当前 Unix-like 结构验证入口，已在 bash 3.2 兼容修复后恢复可运行。

### `install.sh`
- 当前 Unix-like 安装入口；`T-032` 已确认最短链路 `install.sh -> test.sh` 可连续执行。

### `test.ps1`
- 当前 Windows 结构验证入口，应纳入 GitHub Actions Windows runner 检查。

### `install.ps1`
- 当前 Windows 安装入口；如 workflow 设计允许，应与 `test.ps1` 形成最小 smoke 链路。

### `.github/`
- 当前仅有 Issue / PR 模板，尚无 `workflows/` 目录；本任务默认从零创建基础 CI。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `.github/workflows/ci.yml`（新建）
- 新建基础 GitHub Actions workflow，至少覆盖 `push` 与 `pull_request` 到 `main`。
- workflow 至少拆成 Linux 与 Windows 两个 job。
- Linux job 需要自动执行：
  - 环境确认
  - `bash ./test.sh`
  - 临时 `HOME` 下执行 `bash ./install.sh`
  - 同一临时 `HOME` 下再次执行 `bash ./test.sh`
- Windows job 需要自动执行 PowerShell 路径：
  - 环境确认
  - `./test.ps1`
  - 如脚本设计允许，补跑 `./install.ps1` 后再验证
- Windows job 必须为 non-blocking，不得让其失败直接阻断当前 `T-037` 的完成判定。

### `docs/testing/release-smoke-checklist.md`（仅在必要时最小修改）
- 若需要补充“CI 已接入哪些自动检查、哪些仍属于人工/环境补验”的证据入口，可做最小更新。
- 不要改写当前 `Gate C` 的 blocker 结论，不要把 `T-040` 吃掉。

### `README.md`（仅在必要时最小修改）
- 默认不需要改。
- 只有在需要补充 CI 入口或校准公开承诺时，才允许做最小范围修订。

### `docs/master/TASK_BOARD.md`（仅标准收尾）
- 仅允许在交付完成后将 `T-037` 状态回写为 `DONE` 并追加 handoff 记录；不得顺手调整其他任务定义。

## 测试要求
- 至少完成以下 6 组检查，并在完成报告中记录：
- 静态检查 workflow 语法、触发条件和 job 结构完整性。
- 本地复核 Linux 侧命令与当前仓库脚本入口一致。
- 如可行，执行 GitHub Actions 语法自检或 dry-run 风格检查。
- 确认 Linux job 已覆盖 `bash ./test.sh`。
- 确认 Linux job 已覆盖最短链路 `HOME=... bash ./install.sh` 后接 `bash ./test.sh`。
- 确认 Windows job 已接入并明确定义为 non-blocking，而不是悄悄变成当前 Sprint blocker。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/testing/release-smoke-checklist.md`
- `docs/testing/release-acceptance-criteria.md`

## 验收标准 (AC)
- [ ] 已新增可在 GitHub Actions 执行的基础 CI workflow。
- [ ] workflow 触发条件至少覆盖 `push` 与 `pull_request` 到 `main`。
- [ ] Linux job 已自动化执行 `test.sh` 与 `install.sh -> test.sh` 最短链路。
- [ ] Windows job 已接入并实际定义执行 PowerShell 检查。
- [ ] Windows job 以 non-blocking 方式存在，不阻断 `T-037` 完成，也不替代 `T-040` 的 Windows 实机补验。
- [ ] 如对文档有修改，已清楚区分“CI 持续检查证据”与“发布前补验证据”。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是基建/工具类任务，允许你创建 `.github/workflows/` 下的 CI 配置，并在必要时最小修改 `README.md` 或 `docs/testing/release-smoke-checklist.md`；不要顺手扩散到无关脚本或文档。
2. 你不是一个人在代码库里工作，不要回滚他人的改动；如果发现并行变更，基于当前状态兼容处理。
3. 当前策略是“跨平台接入，但 Windows 非阻塞”；不要私自把 Windows job 做成当前阶段的硬失败门。
4. `T-040` 继续保留为 Windows 实机补验任务；本单不要把 CI 通过误写成发布 blocker 已解除。
