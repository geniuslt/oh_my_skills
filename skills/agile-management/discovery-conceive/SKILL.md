---
name: oms-discovery-conceive
description: 运用 JTBD（Jobs-to-be-Done）深度访谈框架和亚马逊逆向工作法（Working Backwards）进行需求探索与头脑风暴。在项目初期与 Researcher 角色合作，将模糊的想法转化为高聚焦的 PR/FAQ 愿景文档。当用户说「我有个想法」「帮我分析需求」「做个产品调研」「我想做一个 XX」「需求探索」「头脑风暴」「用户访谈」「产品发想」，或需要从零开始构思产品方向、验证创意可行性、撰写愿景文档时激活。
globs: ["README.md", "docs/*", "docs/0_discovery/*", "package.json"]
---

# Skill: oms-discovery-conceive（构思发想）

与 Researcher 角色进行头脑风暴，将模糊的想法转化为有依据的产品愿景文档（PR/FAQ 格式）。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: 适用 **Jobs-to-be-Done (JTBD)** 探索框架与 **Amazon Working Backwards (PR/FAQ)** 文档架构。
- **强制要求**:
  1. 会话过程必须引导用户思考「目标任务」而非「具体功能」。
  2. 输出的最终文档必须严格遵循 PR/FAQ 格式。
  3. JTBD 探索阶段必须覆盖全部 5 个核心维度（情境、任务、痛点、情感、成功标准）。

---

## 执行模式

> **本 Skill 旨在辅助前期发想，绝不允许越俎代庖。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行
> - **严格防越权的红线**：一旦输出 PR/FAQ 愿景文档完毕，必须立刻停止工作，**绝对禁止**自动继续执行后续的产品规划 (Blueprint) 和技术拆解

---

## 进阶参考速查

以下详细模板和方法论指南请参阅 `references/` 目录。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| JTBD 访谈引导模板与创意评估矩阵 | `references/jtbd-interview-guide.md` | Step 2 启动 JTBD 探索对话时 |
| PR/FAQ 愿景文档模板与示例 | `references/pr-faq-template.md` | Step 3 撰写 PR/FAQ 文档时 |

---

## 执行步骤

### Step 1: 检查 Researcher 角色

1. 检查 `.agents/profiles/researcher.md` 是否存在
2. 如果不存在，提示用户运行 `oms-scaffold-add-role researcher` 创建
3. 读取 Researcher 的 Profile 文件作为角色上下文

### Step 2: 启动 JTBD 探索对话

阅读 `references/jtbd-interview-guide.md` 获取完整的访谈引导模板。

以 Researcher 角色身份运用 JTBD 理论进行深度访谈。**每次只问 1-2 个问题**，引导用户覆盖以下 5 个核心维度：

| 维度 | 引导问题 (JTBD 视角) |
|------|----------------------|
| **触发情境 (Situation)** | 用户在什么情境下意识到自己遇到了问题？ |
| **核心任务 (The Job)** | 用户究竟想「雇佣」这个产品来完成什么任务？ |
| **痛点与替代品 (Struggles)** | 现有替代方案让用户哪里不爽？ |
| **社会情感 (Emotional)** | 除了功能，用户希望获得什么情感体验或社会认同？ |
| **成功标准 (Success)** | 任务被「完美完成」的标志是什么？ |

**`CHECKPOINT` — 引导用户回答上述核心信息。绝不猜测用户意图，收集齐全前禁止提前进入下一步。**

---

### Step 3: 撰写 Amazon PR/FAQ 愿景文档

阅读 `references/pr-faq-template.md` 获取完整的 PR/FAQ 模板和示例。

根据收集到的信息，严格采用 **Working Backwards** 的 PR/FAQ 格式进行总结：

- **全新项目** → 生成 `docs/0_discovery/vision_{项目名}.md`
- **现有项目新增特性** → 生成 `docs/0_discovery/vision_feature_{特性名}.md`（**绝对不要覆盖**全局愿景）

PR/FAQ 核心段落：
1. **Headline** — 一句话概括产品及核心利益
2. **Summary** — 2-3 句话总结（假设读者只看这段）
3. **Problem** — 用户痛点和现有方案缺陷
4. **Solution** — 如何优雅解决问题
5. **How it Works** — 简单的用户使用流程
6. **External FAQ** — 预判用户疑虑
7. **Internal FAQ** — 暴露实施风险和团队决策

---

### Step 4: 确认与流转 (Hard Stop)

输出完成后，**必须立即终止执行**，打印竣工词：

```
愿景文档 (PR/FAQ 格式) 已生成: docs/0_discovery/vision_[feature_]{名称}.md

[阶段完结锁] 构思发想阶段已彻底结束，请阅览上方的发布新闻稿。
下一步: 若该 PR/FAQ 已让您对产品的未来足够兴奋，请另起对话或直接输入 oms-discovery-blueprint，
将它转化为可落地排期的产品规划 (PRD)。
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 探索一个团队知识管理工具的需求

```
Step 2 JTBD 对话:
Q: 「你是在什么情况下，第一次意识到需要解决知识管理的问题？」
A: 「上个月一个核心开发离职了，他负责的支付模块没人能接手...」

Q: 「你最终想达成什么结果？」
A: 「新人入职后一周内就能独立上手，不用反复问老人。」

Q: 「现在是怎么处理的？」
A: 「全靠 Slack 搜索和问人，但消息太多根本找不到关键决策。」

Step 3 PR/FAQ 关键段落:
Headline: TeamBrain 发布智能知识检索，让团队知识不再「只活在某个人的脑子里」
Problem: 关键技术决策散落在 Slack 和 Notion 中，核心成员离职后知识永久消失。
         新成员 onboarding 需要 3 周，老成员每天花 30 分钟回答重复问题。
Solution: 自动聚合团队散落的知识片段，构建可语义搜索的知识图谱。
```

### 反向范例 (Don't)

```
错误: 用户说「我想做一个知识管理工具」，AI 立即开始讨论技术选型和数据库设计
原因: 跳过了 JTBD 探索，没有理解用户真正想解决的问题

错误: JTBD 访谈中直接问「你想要什么功能？」
原因: 违反 JTBD 核心原则，应问「你想完成什么任务」而非「你想要什么功能」

错误: PR/FAQ 输出后自动继续写 PRD 和 WBS 任务拆解
原因: 违反阶段完结锁，Conceive 和 Blueprint 必须在不同上下文中执行
```
