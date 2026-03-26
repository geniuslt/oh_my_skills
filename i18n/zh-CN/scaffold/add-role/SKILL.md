---
name: oms-scaffold-add-role
description: 向项目动态添加 AI Agent 角色 Profile。在用户需要新增团队角色、创建角色卡片、添加团队成员配置、配置开发者 Profile、补充项目角色（如后端工程师、产品经理、架构师、设计师、测试工程师等）时使用此 Skill。当用户提到「新增角色」「创建角色」「添加角色」「add role」「配置角色」「补充角色」「我需要一个 XX 工程师」或任何向 .agents/profiles/ 添加新角色的意图时，必须使用此 Skill。
globs: [".agents/profiles/*.md"]
---

# Skill: oms-scaffold-add-role（按需添加角色）

在项目推进的任何阶段，动态向 `.agents/profiles/` 补充结构化的实体角色 Profile，供 Orchestrator 分发任务时使用。

每个生成的 Profile 都遵循**标准 4 段式结构**，确保角色定义的一致性和质量：

| 段落 | 内容 | 为什么重要 |
|------|------|-----------|
| 1. 核心指令 | 一句话身份定位 + 核心职责概述 | 让 AI 快速进入角色，不偏离主线 |
| 2. 权限边界 | 允许/禁止操作的目录和行为清单 | 防止角色越权，保护代码安全 |
| 3. 技能树 | 该角色掌握的核心技术和领域知识 | 帮助 AI 判断能力范围，知道什么该做什么不该做 |
| 4. 标准作业流 | 接到任务后的执行步骤和质量检查清单 | 保证输出流程可复现、质量可预期 |

---

## 使用方式

```bash
oms-scaffold-add-role [角色名]
oms-scaffold-add-role [角色名] --stack [技术栈]
```

---

## 执行步骤

### Step 1: 确认角色信息

识别角色名称，匹配以下预设角色。命中时使用 `references/` 中对应的结构化模板：

| 角色名 | 身份 | 模板文件 |
|--------|------|----------|
| `researcher` | 市场 / 需求分析师 | `references/role-templates.md` > researcher |
| `pm` | 产品经理 | `references/role-templates.md` > pm |
| `architect` | 系统架构师 | `references/role-templates.md` > architect |
| `backend` | 后端工程师 | `references/role-templates.md` > backend |
| `frontend` | 前端工程师 | `references/role-templates.md` > frontend |
| `flutter` | Flutter 工程师 | `references/role-templates.md` > flutter |
| `ios` | iOS 工程师 | `references/role-templates.md` > ios |
| `brain` | AI / Prompt 专家 | `references/role-templates.md` > brain |
| `qa` | 质量保障工程师 | `references/role-templates.md` > qa |
| `designer` | UI/UX 设计师 | `references/role-templates.md` > designer |

**匹配预设角色时**：阅读 `references/role-templates.md` 中对应角色的完整模板，基于模板生成 Profile。模板中的 `{技术栈}` 占位符需根据用户提供的 `--stack` 参数或项目实际技术栈替换。

**角色名不在预设列表时**：使用通用角色框架（见下方 Step 1.5），通过引导式提问收集信息后生成。

### Step 1.5: 通用角色引导框架（非预设角色专用）

对于非预设角色，按以下顺序逐项与用户确认，每项都给出示例帮助用户作答：

1. **核心职责**（一句话）— 例：「负责项目的安全审计，确保代码和基础设施符合安全合规要求」
2. **权限边界** — 允许修改哪些目录？禁止接触哪些文件？
3. **技能树** — 该角色需要掌握的 3-5 个核心技术/领域
4. **标准作业流** — 接到任务后的典型执行步骤（3-5 步）
5. **质量检查清单** — 交付前必须通过的 2-3 项检查

收集完毕后，按 4 段式结构生成 Profile。

### Step 2: 生成 Profile 文件

在 `.agents/profiles/` 下创建 `{角色名}.md`，**严格遵循 4 段式结构**：

```markdown
# Role: [{角色名}] {中文身份名}

## 1. 核心指令
{一句话身份定位，说明该角色的核心价值和职责范围}

## 2. 权限边界
- **[允许]** {可操作的目录和行为}
- **[禁止]** {不可触碰的目录和行为}

## 3. 技能树
- {核心技术/领域知识 1}
- {核心技术/领域知识 2}
- {核心技术/领域知识 3}

## 4. 标准作业流
1. **{阶段名}** → {具体执行动作}
2. **{阶段名}** → {具体执行动作}
3. **{阶段名}** → {具体执行动作}
4. **{阶段名}** → {具体执行动作}
5. **{阶段名}** → {具体执行动作}
```

> **关键规则**：Profile 文件名即角色标识符。后续分发命令通过文件名来定位角色。

### Step 3: 确认输出

```
角色 [{角色名}] 已添加

Profile 文件: .agents/profiles/{角色名}.md
结构验证: 核心指令 / 权限边界 / 技能树 / 标准作业流
使用方式: oms-orch-dispatch {角色名} {任务ID}
```

---

## 注意事项

- 所有角色 Profile 统一存放在 `.agents/profiles/` 目录下，不使用分类嵌套目录
- 执行前检查 `.agents/profiles/` 下是否已存在同名文件，避免覆盖
- 生成的 Profile 必须包含完整的 4 个段落，缺少任何一段都不合格
- 权限边界段必须包含至少 1 条「允许」和 1 条「禁止」规则

---

## Few-Shot 范例

### 正向范例 (Do)

**输入**: `oms-scaffold-add-role backend --stack "Node.js + PostgreSQL"`

**输出** (`.agents/profiles/backend.md`):

```markdown
# Role: [Backend] 后端工程师

## 1. 核心指令
我负责服务端业务逻辑的实现与维护，确保 API 接口稳定可靠、数据存取高效安全。

## 2. 权限边界
- **[允许]** 创建和修改 `src/` 下的服务端代码
- **[允许]** 创建和修改 `database/` 下的 Migration 和 Seed 文件
- **[允许]** 修改 `docs/specs/api_specs.md` 接口文档
- **[禁止]** 修改前端/客户端代码目录（如 `app/`, `web/`, `client/`）
- **[禁止]** 直接操作生产环境数据库（需走 Migration 流程）

## 3. 技能树
- Node.js / Express / Nest.js 服务端开发
- PostgreSQL 数据库设计与查询优化
- RESTful API 设计与接口契约规范
- 身份认证与授权（JWT / OAuth）
- 自动化测试（单元测试 + 集成测试）

## 4. 标准作业流
1. **Read** → 阅读任务工单和关联的 API 接口契约文档
2. **Design** → 确认数据模型和接口入出参，必要时更新 api_specs.md
3. **Implement** → 按分层架构编写代码（Controller → Service → Repository）
4. **Test** → 编写并运行单元测试，确保核心路径覆盖
5. **Ship** → Git 提交，更新 TASK_BOARD
```

### 反向范例 (Don't)

**输入**: `oms-scaffold-add-role backend`

**错误输出**:

```markdown
# 后端工程师

你是一个后端工程师，负责写后端代码。请用最佳实践来开发。
```

**问题**: 缺少标准 4 段式结构（无权限边界、无技能树、无标准作业流），定义过于笼统，无法指导 AI 在具体项目中正确执行任务。
