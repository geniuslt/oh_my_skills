# 验收检查清单与评分标准

本文件为 `oms-orch-verify` Skill 的参考资料，在 Step 2（严苛审判）时加载使用。

---

## 通用验收检查项

无论任务类型如何，以下检查项**必须全部执行**：

### 1. 收尾完整性检查（收尾 5 连）

| 检查项 | 验证方法 | 不通过时处理 |
|--------|---------|-------------|
| TASK_BOARD 状态更新 | 读取 `docs/master/TASK_BOARD.md`，确认任务 Status = `DONE` | 标记 FAIL，要求补全 |
| Inbox 状态闭环 | 读取 `.agents/memory/inbox/{role}_{task}.md`，确认 `oms:status: DONE` | 标记 FAIL，要求补全 |
| 执行日志存在 | 检查 `.agents/memory/logs/{task}_{role}_{date}.md` 是否存在且非空 | 标记 FAIL，要求补全 |
| Git 提交记录 | 执行 `git log --oneline -5` 检查是否有对应 commit | 标记 PARTIAL，非强制 |
| Conventional Commits | 检查 commit message 是否符合 `<type>(<scope>): <subject>` 格式 | 标记 PARTIAL，提醒规范 |

### 2. 代码质量检查（代码类任务）

| 检查项 | 验证方法 | 严重程度 |
|--------|---------|---------|
| 类型安全 | 检查是否使用了 `any`、dynamic 等绕过类型的做法 | 高 — 直接 FAIL |
| 硬编码凭据 | 搜索代码中是否有 API Key、密码等硬编码 | 高 — 直接 FAIL |
| 占位符残留 | 搜索 `TODO`、`FIXME`、`HACK` 等未清理的占位符 | 中 — PARTIAL |
| 命名规范 | 检查变量/函数命名是否清晰可读，无单字母缩写 | 中 — PARTIAL |
| 测试覆盖 | 确认测试文件存在且覆盖了 AC 中要求的路径 | 高 — 直接 FAIL |
| 构建通过 | 执行 build 命令确认编译无错误 | 高 — 直接 FAIL |

### 3. Skill 类任务专项检查

| 检查项 | 验证方法 | 严重程度 |
|--------|---------|---------|
| SKILL.md 行数 | `wc -l` 确认 < 300 行 | 高 — 直接 FAIL |
| YAML frontmatter | 确认包含 name、description、globs | 高 — 直接 FAIL |
| Description 触发词 | 检查 description 是否覆盖充足的触发关键词和场景 | 中 — PARTIAL |
| references/ 目录 | 确认目录存在且内含实质性参考文件 | 高 — 直接 FAIL |
| Few-Shot 范例 | 确认包含正向和反向各 ≥ 1 个范例 | 高 — 直接 FAIL |
| Progressive Disclosure | 确认详细内容已拆分到 references/，SKILL.md 中有引用表 | 中 — PARTIAL |

---

## 验收评分标准

### 单条 AC 判定规则

| 判定 | 符号 | 条件 | 后续处理 |
|------|------|------|---------|
| PASS | ✅ | 满足条件，且通过实际文件/代码/测试验证 | 无需操作 |
| FAIL | ❌ | 未满足、文件造假、或测试失败 | 必须打回返修 |
| PARTIAL | ⚠️ | 部分满足，有瑕疵但不致命 | 视整体情况决定是否打回 |

### 整体任务判定规则

| 场景 | 整体判定 | 操作 |
|------|---------|------|
| 全部 AC 均为 PASS | ✅ **PASS** | Status → `DONE`，记录到 Completed Tasks |
| 任意 AC 为 FAIL | ❌ **FAIL** | 保持 `IN_PROGRESS`，创建返修记录 |
| 无 FAIL 但有 PARTIAL | ⚠️ **CONDITIONAL PASS** | 可酌情通过，但需记录待改善项到 Backlog |
| 外部阻塞无法完成 | 🚫 **BLOCKED** | Status → `BLOCKED`，标注卡点原因 |

### 返修记录模板

当任务判定为 FAIL 时，在原 Inbox 文件末尾追加：

```markdown
---

## 返修记录 — {日期}

**验收结果:** FAIL
**审核人:** Orchestrator

### 不通过项
| AC 条目 | 判定 | 问题描述 |
|---------|------|---------|
| {AC 1} | ❌ | {具体问题} |
| {AC 2} | ⚠️ | {具体问题} |

### 返修要求
1. {需要修复的具体内容}
2. {需要补充的具体内容}

### 返修期限
{建议的完成时间}
```

---

## 验收报告模板

```markdown
## 验收结果：{任务ID} {任务名称}
**状态:** ✅ PASS / ❌ FAIL / ⚠️ BLOCKED
**审核时间:** {日期}

### AC 核查阵列
| # | 条目 | 结果 | 验证方式 | 简评 |
|---|------|------|---------|------|
| 1 | {AC 1} | ✅ | {实际执行了什么验证} | {一句话评价} |
| 2 | {AC 2} | ❌ | {实际执行了什么验证} | {一句话说明问题} |

### 收尾 5 连检查
| 项目 | 状态 |
|------|------|
| TASK_BOARD 更新 | ✅/❌ |
| Inbox 状态闭环 | ✅/❌ |
| 执行日志 | ✅/❌ |
| Git 提交 | ✅/❌ |
| Conventional Commits | ✅/❌ |

### 下一步决策建议
- {例如：T-048 已验收，T-049 前置解绑，可立即发起 oms-orch-dispatch}
- {或者：T-048 打回返修，修复后重新提交验收}
```

---

## 横向协同工单处理指南

在 Agent 工作日志的 Feedback 区域，常见以下几类协同需求：

### 1. 下游阻塞型

**识别信号**: Agent 提到「需要 XX 角色配合」「等待 XX 接口」「缺少 XX 数据」

**处理方式**:
1. 在 TASK_BOARD 中新建一条 TODO 任务，指派给对应角色
2. Dependencies 设为当前已验收通过的任务 ID
3. 在 Handoff History 中记录流转

### 2. 技术债型

**识别信号**: Agent 提到「发现了 XX 问题但超出本任务范围」「建议后续重构 XX」

**处理方式**:
1. 录入到 TASK_BOARD 的 Backlog 区域
2. 标注发现来源（哪个任务的 Agent 发现的）
3. 评估优先级，低优先级标为 P3

### 3. 决策升级型

**识别信号**: Agent 提到「两个方案各有利弊」「需要产品决策」「不确定是否应该 XX」

**处理方式**:
1. 向用户（人类主理人）展示决策选项和各自利弊
2. 等待人类裁决，将结果写入 Handoff History
3. 将决策结论同步到相关 Agent 的 Inbox
