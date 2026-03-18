---
oms:status: Draft
---

# `oh_my_skills` 系统契约规范

> **状态:** Draft
> **负责人:** Architect
> **日期:** 2026-03-18
> **关联架构:** `docs/2_architecture/architecture.md`

---

## 1. Install Pipeline 契约

### `[Install Pipeline]`

**输入**
- `rules/`
- `skills/`
- `community/`
- `templates/`
- 用户本机 `HOME` 目录中的目标工具路径

**输出**
- `bin/<tool>/` 适配产物
- 用户全局工具目录中的合并结果
- 控制台安装摘要

**职责边界**
- 负责把仓库源资产转换为可安装、可复现的工具分发结果
- 负责保持 Windows 与 Unix-like 脚本的语义一致
- 负责增量合并，不重复覆盖用户已存在的非仓库资产

**失败 / 状态信号**
- `PASS`：安装完成，且生成产物与目标目录一致
- `WARN`：存在可继续的兼容性提示，但不阻断安装
- `FAIL`：输入缺失、产物生成失败或发生越权覆盖
- `BLOCKED`：目标环境不可写、路径不可达或存在权限限制

**约束**
- 必须支持重复执行
- 必须维持增量合并语义
- 不得覆盖用户本机外部官方 Skill，尤其是 Anthropic 官方 `skill-creator`
- Windows 与 Unix-like 脚本应保持语义一致

## 2. Level 0 Validation 契约

### `[Level 0 Validation]`

**别名**
- `Static Validation`

**输入**
- `skills/` 与 `community/` 下的 Skill 目录
- `SKILL.md`
- `TEST_SCENARIOS.md`

**输出**
- PASS / WARN / ERROR 统计
- 控制台逐 Skill 检查结果
- 退出码（`0 = 通过`, `1 = 失败`）

**职责边界**
- 负责最便宜的结构完整性检查
- 负责识别缺失 `SKILL.md`、frontmatter、执行步骤与 `TEST_SCENARIOS.md`
- 不负责判断 Skill 内容效果是否变好

**失败 / 状态信号**
- `PASS`：每个被扫描的 Skill 至少满足最小结构要求
- `WARN`：存在可修复的非致命结构提示
- `ERROR`：缺少必需文件、frontmatter 或关键章节
- `FAIL`：退出码非 `0`，表示 Level 0 未通过

**检查范围**
- `SKILL.md` 是否存在
- YAML frontmatter 是否存在且含 `name` / `description`
- 是否存在执行步骤章节
- 是否存在 `TEST_SCENARIOS.md`

## 3. Level 1 Validation 契约

### `[Level 1 Validation]`

**别名**
- `Install / Repository Smoke`

**输入**
- `install.ps1`
- `install.sh`
- `test.ps1`
- `test.sh`
- 仓库根目录中的脚本、配置与生成路径

**输出**
- 安装 smoke 结果
- 仓库级验证结果
- 平台差异说明
- 失败工件与最小修复线索

**职责边界**
- 负责验证安装链路与仓库级脚本是否可以正常跑通
- 负责确认 `install` 与 `test` 的基本可执行性
- 不负责评价 Skill 的内容质量

**失败 / 状态信号**
- `PASS`：脚本可执行，且干净环境 smoke 通过
- `WARN`：存在非阻断差异，但不影响核心流程
- `FAIL`：安装脚本、验证脚本或仓库级 smoke 任一失败
- `BLOCKED`：平台依赖缺失、外部目录不可写或执行环境不满足前置条件

**边界**
- 只验证仓库自身脚本与安装结果，不裁决发布门禁
- 只确认安装复现与仓库级验证信号，不定义最终发布策略

## 4. Level 2 Validation 契约

### `[Level 2 Validation]`

### `[Skill Quality Eval]`

**输入**
- 目标 Skill 目录
- `evals/evals.json`
- `TEST_SCENARIOS.md`
- baseline（`without_skill` 或 `old_skill snapshot`）
- assertions
- trigger eval 查询

**输出**
- `with_skill` / baseline 的运行结果
- `timing.json`
- `grading.json`
- `benchmark.json`
- `benchmark.md`
- `feedback.json`
- `eval_assessment.md`
- trigger eval 结果

**职责边界**
- 负责 Skill 内容质量验证
- 负责评估 assertions、trigger 准确率、benchmark 与人工反馈
- 不负责安装脚本 smoke 验证
- 不负责开源社区健康文件检查

**失败 / 状态信号**
- `PASS`：对照 baseline 后，核心评估指标达到预期
- `WARN`：部分指标波动但尚未影响判定结论
- `FAIL`：评估结果低于阈值或关键场景未覆盖
- `BLOCKED`：缺少 baseline、eval 配置或必要测试场景

**目录约定**

```text
<skill-root>/
- SKILL.md
- TEST_SCENARIOS.md
- evals/
  - evals.json
  - trigger_eval.json

<skill-root>-workspace/
- skill-snapshot/
- iteration-1/
- iteration-2/
- benchmark.json / benchmark.md
- feedback.json
- eval_assessment.md
```

## 5. Release Gate Shell 契约

### `[Release Gate Shell]`

**输入**
- 社区健康文件状态
- README / docs 状态
- install smoke 结果
- Level 0 Validation 结果
- Level 1 Validation 结果
- Level 2 Validation 结果
- CI 状态

**输出**
- `READY_FOR_T-023c`
- `INCOMPLETE`
- `BLOCKED`
- blockers 列表
- warnings 列表
- 证据包索引

**职责边界**
- 负责汇聚发布前的证据与信号
- 负责把不同验证层的结果整理成可交接的门禁输入
- 不负责在本任务内最终裁决 `Gate A-E`

**失败 / 状态信号**
- `READY_FOR_T-023c`：证据已整理完整，可交由 `T-023c` 定义最终门禁
- `INCOMPLETE`：缺少任一关键输入，不能进入门禁定稿
- `BLOCKED`：存在必须修复的阻断项
- `WARN`：存在非阻断风险，需要在后续门禁策略中显式考虑

**边界**
- 只定义发布总验收的接口壳层，不定稿 `Gate A-E`
- 不把变更类型验证策略写死到本任务内，交由 `T-023c` 承接

## 6. 变更类型到验证策略映射

> 说明：本节仅保留最小映射口径，供 `T-023c` 继续细化，不在本任务内固化最终门禁规则。

| 变更类型 | 说明 | 必跑验证 |
|------|------|------|
| `docs_only` | 只改 README / docs / 社区健康文件 | Level 0（如涉及 Skill 文档）、Release Gate Shell |
| `install_pipeline` | 改 `install.*` 或 `scripts/` | Level 0 + Level 1 + Release Gate Shell |
| `skill_content` | 改 `skills/` / `community/` / `templates/` | Level 0 + Level 2 + Release Gate Shell |
| `release_candidate` | 准备正式对外发布 | Level 0 + Level 1 + Level 2 + Release Gate Shell |

## 7. 技术实现任务映射

为避免实现阶段理解偏差，技术任务应优先围绕以下契约拆解：

- `T-023a` 锁定模块边界与目录职责
- `T-023b` 锁定 Install / Validation / Eval 契约
- `T-023c` 锁定 Release Gate 与变更类型映射
- `T-023d` 将技术契约映射到 QA smoke / CI / docs 落地任务
