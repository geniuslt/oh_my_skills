---
name: oms-scaffold-add-role
description: 按需添加角色。在项目推进的任何阶段，动态向 .agents/profiles/ 添加新角色卡片。
globs: [".agents/profiles/*.md"]
---

# Skill: oms-scaffold-add-role（按需添加角色）

在项目推进的任何阶段，动态向 `.agents/profiles/` 补充新的实体化角色，供 orchestrater 分发任务时使用。

## 使用方式

```bash
oms-scaffold-add-role [角色名]
oms-scaffold-add-role [角色名] --stack [技术栈]
```

## 执行步骤

### Step 1: 确认角色信息

识别角色名称，匹配以下预设角色（如命中则使用预设模板）：

| 角色名 | 身份 | 典型阶段 |
|--------|------|----------|
| `researcher` | 市场 / 需求分析师 | 构思阶段 (oms-discovery-conceive) |
| `pm` | 产品经理 | 规划阶段 (oms-discovery-blueprint) |
| `architect` | 系统架构师 | 技术方案阶段 |
| `backend` | 后端工程师 | 开发阶段 |
| `frontend` | 前端工程师 | 开发阶段 |
| `flutter` | Flutter 工程师 | 开发阶段 |
| `ios` | iOS 工程师 | 开发阶段 |
| `brain` | AI / Prompt 专家 | 开发阶段 |
| `qa` | 质量保障工程师 | 测试阶段 |
| `designer` | UI/UX 设计师 | 设计阶段 |

如果角色名不在预设列表中，使用**通用角色模板**生成，并询问用户补充：
- 该角色的一句话核心职责
- 该角色的权限边界（允许/禁止修改的目录）

### Step 2: 生成 Profile 文件

在 `.agents/profiles/` 下直接创建 `{角色名}.md`：

```
.agents/profiles/{角色名}.md
```

文件内容参考 `skills/agile-management/orch-dispatch` 或全局角色定义中对应的角色模板。

> **关键规则**：Profile 文件名即角色标识符。后续分发命令通过文件名来定位角色。

### Step 3: 确认输出

```
✅ 角色 [{角色名}] 已添加

📄 Profile 文件: .agents/profiles/{角色名}.md
📌 使用方式: oms-orch-dispatch {角色名} {任务ID}
```

## 注意事项

- 所有角色 Profile 统一存放在 `.agents/profiles/` 目录下，**不再使用**分类嵌套目录
- 执行前检查 `.agents/profiles/` 下是否已存在同名文件，避免覆盖
