# 发布前验收标准

> 任务: `QA / T-036`
> 目标: 将 `Gate E` 的发布判定转成可执行标准

## 最小发布基线

本仓库进入对外发布前，至少应满足以下基线：

1. 开源健康文件齐全且入口不断裂
2. README 首访路径完整，外部访客能找到 `Quick Start`、`Example`、`Support`
3. Unix-like 安装与验证链路可重复执行
4. Windows 路径在具备 PowerShell 的目标环境中完成补验
5. 发布范围内的质量风险已被记录并裁决

## 判定状态

### `READY`

适用条件：
- Gate A、Gate B 无阻断
- Gate C 已具备 Unix-like 与 Windows 补验证据
- Gate D 的风险缺口已关闭，或已被主理人明确接受
- blockers = `0`

### `NOT_READY`

适用条件：
- 没有致命代码阻塞
- 但仍缺少必要证据、人工确认或发布前重跑结果
- 当前可以继续补证据，但不应对外发布

典型场景：
- Gate D 只有 warning，尚未做风险接受
- 需要发布前重跑 Level 0 / walkthrough，但还没执行

### `BLOCKED`

适用条件：
- 存在明确阻断项，未补齐前不能发布

当前已知 `BLOCKED` 项：
- Windows `install.ps1` / `test.ps1` 尚未在具备 PowerShell 的环境补验

## blocker / warning 处理规则

### blocker

满足以下任一情况，应记为 blocker：
- 必需文件缺失
- 关键入口断裂
- 安装链路失败
- 必要环境补验证据不存在
- 关键质量证据缺失且无法做风险接受

处理方式：
- 必须先补证据或修复，再考虑发布

### warning

满足以下情况，可记为 warning：
- 不影响主链路，但说明质量覆盖或文档完整性仍有缺口
- 当前已有替代证据或风险接受路径

当前已知 warning：
- Level 0 结构扫描有 `17` 个非阻断 warning
- 多个 Skill 缺少 `TEST_SCENARIOS.md`，少数文件缺少 `## 场景` 标题

处理方式：
- 进入发布记录
- 在发布前由主理人决定是接受、延期，还是转为后续任务

## Gate 结果映射

| Gate | 当前结论 | 说明 |
|---|---|---|
| Gate A | `PASS` | 社区健康文件和贡献入口已落地 |
| Gate B | `PASS` | README 首访路径、Example、Support 入口已就位 |
| Gate C | `BLOCKED` | Unix-like 已通过，Windows 补验缺失 |
| Gate D | `WARN` | 结构扫描无 fail，但有多项非阻断 warning |
| Gate E | `BLOCKED` | 上游 Gate C 仍有 blocker，尚不能判 `READY` |

## 发布前必做动作

1. 在 Windows + PowerShell 环境补跑 `install.ps1` / `test.ps1`
2. 重新执行一次发布前 smoke checklist
3. 对 warning 做显式风险接受或延期处理
4. 由 Orchestrator 给出最终 `READY / NOT_READY / BLOCKED` 结论

## 当前建议结论

基于截至 `2026-03-20` 的证据，当前仓库不应直接标记为 `READY`。  
更准确的状态是：

- `BLOCKED`：因为 Windows 路径仍缺少补验证据
- `NOT_READY`：如果只从文档和 Unix-like 路径看，主体链路已经接近可发布，但仍需补证据与最终裁决

因此，发布前推荐顺序是：

1. 先补 Windows 验证
2. 再执行一次完整 smoke checklist
3. 最后由 Orchestrator 汇总并落最终发布判定
