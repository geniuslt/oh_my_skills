---
name: "oms:my-skill-name"
description: 一句话描述 — Agent 用这个来判断是否需要激活此 skill。务必包含高频触发关键词（例如："编写前端代码", "数据库 Migration"）。
globs: ["*.ts", "*.tsx", "src/frontend/**"] # Cursor 等编辑器的触发路径匹配 (可选，按需修改)
---

# Skill: my-skill-name

简要描述这个 Skill 的作用和适用场景。

## 使用方式

```
描述触发条件或使用命令，以及在什么情境下需要激活这个能力。
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：明确列出该 Skill 适用的框架版本和必须遵守的代码底线。

- **框架/库版本**: (例如 Next.js 15, Tailwind v4)
- **强制要求**:
  1. (例如：必须使用 TypeScript 强类型，禁止使用 `any`)
  2. (例如：必须遵循统一的错误处理格式)

---

## 执行步骤

### Step 1: [步骤名称]

具体的操作指令...

### Step 2: [步骤名称]

具体的操作指令...

---

## 注意事项

- 重要约束或限制
- 常见陷阱
- 应当避免的落后写法 (Deprecated Methods)

---

## Few-Shot 最佳范例 (Examples)

> 💡 **提示**：AI 学东西最快的方式是看例子。提供一个正向范例（Good）和一个反向范例（Bad）。

### 🟢 正向范例 (Do)
```typescript
// 写明优秀的、期望产出的代码或结构示例
```

### 🔴 反向范例 (Don't)
```typescript
// 写出经常犯错的、不推荐的写法示例
```

---

## 参考资料

- 相关文档链接或文件路径

---

> 💡 **别忘了**创建 `TEST_SCENARIOS.md`！参考 `templates/TEST_SCENARIOS.template.md` 模板为你的 Skill 编写至少 1 个测试场景。

