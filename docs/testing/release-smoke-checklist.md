# 发布前 Smoke Checklist

> 任务: `QA / T-036`
> 适用范围: `release_candidate`
> 依据: `Gate A-E`、`T-030`、`T-031`、`T-032`

## 使用方式

在每次准备对外发布前，按下面顺序逐项勾选。每项都需要记录责任角色、证据来源和当前状态。

状态说明:
- `PASS`: 当前已有有效证据，且无需额外补验
- `RE-RUN`: 发布前需要重新执行一次
- `BLOCKED`: 依赖特定环境或前置条件，当前不能在本机完成
- `MANUAL`: 需要人工检查或主理人确认

## 执行顺序

1. `Gate A` 开源健康检查
2. `Gate B` 首访路径检查
3. `Gate C` 安装与验证检查
4. `Gate D` Skill 质量证据检查
5. `Gate E` 发布信心汇总

## Gate A: Open Source Health

| 检查项 | 责任角色 | 当前状态 | 证据来源 | 发布前动作 |
|---|---|---|---|---|
| `LICENSE` 存在且一级可发现 | Skills Engineer | `PASS` | 根目录 `LICENSE`、`README.md` 一级入口 | 发布前抽查链接可达 |
| `SECURITY.md` 存在且一级可发现 | Skills Engineer | `PASS` | 根目录 `SECURITY.md`、`README.md` 一级入口 | 发布前抽查链接可达 |
| `CODE_OF_CONDUCT.md` 存在 | Skills Engineer | `PASS` | 根目录 `CODE_OF_CONDUCT.md` | 发布前确认文件未丢失 |
| `CONTRIBUTING.md`、Issue 模板、PR 模板可发现 | Skills Engineer | `PASS` | `CONTRIBUTING.md`、`.github/` 模板、`README.md` | 发布前抽查模板入口 |

通过标准:
- 上述 4 项均不缺失，且入口不断裂

阻断标准:
- 任一社区健康文件缺失
- 贡献入口完全不可发现

## Gate B: First-Visit Flow

| 检查项 | 责任角色 | 当前状态 | 证据来源 | 发布前动作 |
|---|---|---|---|---|
| README 首屏含定位、目标用户、合法性信息 | Skills Engineer | `PASS` | `README.md` | 发布前人工通读首屏 |
| `Quick Start` 可见且命令与脚本一致 | QA | `PASS` | `README.md`、`T-031`/`T-032` 验证结果 | 发布前抽查命令未漂移 |
| `Example` 入口可见且指向真实文档 | Skills Engineer | `PASS` | `README.md`、`docs/examples/reading-list-walkthrough.md` | 发布前点击验证 |
| `Support` 入口可见 | Skills Engineer | `PASS` | `README.md` | 发布前点击验证 |
| 首访主链路 `Quick Start -> Example -> Support` 完整 | QA | `PASS` | `T-031` 验证结论 + `T-032` 复验结果 | 发布前做一次 walkthrough |

通过标准:
- 陌生访客无需额外解释即可找到安装、示例和支持入口

阻断标准:
- README 首屏失去定位或关键入口断裂

## Gate C: Install & Verify

| 检查项 | 责任角色 | 当前状态 | 证据来源 | 发布前动作 |
|---|---|---|---|---|
| Unix-like `install.sh` smoke | QA | `PASS` | `T-031` 验证报告 | 发布前建议 `RE-RUN` 一次 |
| Unix-like `test.sh` smoke | QA | `PASS` | `T-032` 修复日志与复验结果 | 发布前建议 `RE-RUN` 一次 |
| Unix-like 最短链路 `install.sh -> test.sh` | QA | `PASS` | `T-032` 执行日志 | 发布前建议 `RE-RUN` 一次 |
| Windows `install.ps1` smoke | QA | `BLOCKED` | `T-031` 问题清单 `Q-031-002` | 需在具备 `pwsh` / `powershell` 的环境补验 |
| Windows `test.ps1` smoke | QA | `BLOCKED` | `T-031` 问题清单 `Q-031-002` | 需在具备 `pwsh` / `powershell` 的环境补验 |
| Level 0 结构扫描 | QA | `RE-RUN` | `T-031` 验证报告 | 发布前重跑并记录 warning / fail |

通过标准:
- Unix-like 路径可连续执行
- Windows 路径在目标环境完成补验
- Level 0 无 `FAIL`

阻断标准:
- 任一平台核心安装链路失败
- 发布前仍无 Windows 补验证据

## Gate D: Skill Quality

| 检查项 | 责任角色 | 当前状态 | 证据来源 | 发布前动作 |
|---|---|---|---|---|
| 涉及发布范围的 Skill 有最小结构证据 | QA | `WARN` | `T-031` Level 0 结果 | 发布前确认 warning 是否可接受 |
| `TEST_SCENARIOS.md` 覆盖度风险已知 | QA | `WARN` | `docs/testing/install-quickstart-issues.md` `Q-031-003` | 若走严格发布，需补计划或显式接受风险 |
| 关键 Skill 质量证据可索引 | Orchestrator / QA | `MANUAL` | `TEST_SCENARIOS.md`、eval 相关资产 | 发布前人工确认本次发布范围需要哪些额外质量证据 |

通过标准:
- 发布范围内的关键 Skill 没有未解释的质量证据缺口

阻断标准:
- 核心发布资产缺少最基本质量证据且未做风险接受

## Gate E: Publish Confidence

| 检查项 | 责任角色 | 当前状态 | 证据来源 | 发布前动作 |
|---|---|---|---|---|
| Gate A 无阻断项 | Orchestrator | `PASS` | Gate A 检查结果 | 发布前汇总 |
| Gate B 无阻断项 | Orchestrator | `PASS` | Gate B 检查结果 | 发布前汇总 |
| Gate C 有完整跨平台证据 | Orchestrator / QA | `BLOCKED` | 当前缺少 Windows 补验证据 | 先补 Windows 环境验证 |
| Gate D 风险已接受或已关闭 | Orchestrator | `MANUAL` | Gate D 检查结果 | 发布前主理人裁决 |
| blockers = 0 | Orchestrator | `BLOCKED` | 当前仍有 Windows 补验 blocker | 补验证据后再判定 |

## 发布前人工确认项

- [ ] Windows + PowerShell 环境已完成 `install.ps1` / `test.ps1` 补验
- [ ] README 首访主链路已做一次人工 walkthrough
- [ ] 当前 warning 是否允许随本次发布一起公开
- [ ] 本次发布范围涉及的 Skill 质量证据已被主理人确认可接受
- [ ] 最终 `READY / NOT_READY / BLOCKED` 结论已写入发布记录
