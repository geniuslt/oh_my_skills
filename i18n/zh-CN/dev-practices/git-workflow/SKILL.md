---
name: oms-git-workflow
description: 在执行代码版本控制操作时调用，确保符合团队版本管理规范。负责生成 Commit Message、管理分支策略、发起 PR/MR、解决合并冲突。当用户需要提交代码、生成提交说明、创建分支、发起 Pull Request、解决 merge conflict、查看 git diff、规范化版本管理，或提到 commit、branch、merge、rebase、PR、MR、git flow、版本控制、提交信息时激活。
globs: [".git/*", "COMMIT_EDITMSG", ".github/workflows/*", ".github/PULL_REQUEST_TEMPLATE.md"]
---

# Skill: oms-git-workflow（Git 版本管理）

帮助开发者和 Agent 规范化执行 Git 版本控制操作，包括 Commit Message 编写、分支管理、PR 提交和合并冲突解决。确保团队协作中的版本历史清晰、可追溯、可审计。

> **核心原则**：每一次提交都是一份对团队的承诺 —— 清晰的提交信息让队友无需读代码就能理解变更意图。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: Git, Conventional Commits v1.0.0
- **强制要求**:
  1. Commit Message 必须符合 `<type>(<scope>): <subject>` 格式。
  2. 生成提交信息前必须先通过 `git diff` 读取实际变更，严禁编造。
  3. subject 不超过 50 字符，body 说明 **Why** 而不只是 What。
  4. 破坏性变更在 footer 中标注 `BREAKING CHANGE:`。

---

## 进阶参考速查

以下详细模板和示例库请参阅 `references/` 目录。在执行对应步骤时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Commit Message 示例库 | `references/commit-message-examples.md` | 编写提交信息时，查阅同类型的示例 |
| 分支策略模板 | `references/branch-strategy-templates.md` | 创建分支或规划分支策略时 |
| PR 规范模板 | `references/pr-templates.md` | 发起 Pull Request 时 |

---

## 执行步骤

### Step 1: 读取变更内容

在生成任何提交信息之前，必须先执行：

```bash
git diff --staged          # 查看已暂存的变更
git diff                   # 查看未暂存的变更
git status --short         # 查看文件状态概览
```

根据 diff 内容分析：变更的**目的**是什么（feat / fix / refactor 等）？涉及**哪个模块**（scope）？

### Step 2: 生成 Commit Message

使用 Conventional Commits 格式：

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Type 速查表**：

| type | 说明 | 示例 |
|------|------|------|
| `feat` | 新功能 | feat(auth): 添加微信登录 |
| `fix` | Bug 修复 | fix(cart): 修复数量为 0 时崩溃 |
| `docs` | 文档变更 | docs: 更新 API 文档 |
| `style` | 格式调整（不影响逻辑） | style: 统一缩进为 2 空格 |
| `refactor` | 重构（不改功能） | refactor(user): 提取公共验证逻辑 |
| `perf` | 性能优化 | perf: 首页列表懒加载 |
| `test` | 测试相关 | test(auth): 添加登录单元测试 |
| `chore` | 构建/工具变更 | chore: 升级 Flutter 到 3.24 |
| `ci` | CI/CD 变更 | ci: 添加 GitHub Actions 部署 |

更多示例请参阅 `references/commit-message-examples.md`。

### Step 3: 管理分支

遵循简化 Git Flow 模型：

```
main（生产环境）
  └── develop（开发主线）
        ├── feature/T-023-profile-edit（功能分支）
        ├── fix/T-025-crash-on-login（修复分支）
        └── hotfix/critical-fix（热修复分支）
```

**分支命名规则**：
- `feature/{task-id}-{简要描述}` — 新功能
- `fix/{task-id}-{简要描述}` — Bug 修复
- `hotfix/{描述}` — 生产热修复
- `release/{version}` — 发布分支

更多分支策略（Trunk-Based、GitHub Flow）请参阅 `references/branch-strategy-templates.md`。

### Step 4: 提交 PR

PR 标题格式同 Commit Message：`type(scope): subject`

PR 描述必须包含：变更说明、变更类型、关联任务、测试说明。完整模板请参阅 `references/pr-templates.md`。

**合并策略**：
- **Squash Merge** — 功能分支 → develop（保持历史干净）
- **Merge Commit** — develop → main（保留完整历史）
- 合并前 Rebase 到最新 base 分支

### Step 5: 冲突解决

1. 先执行 `git fetch origin` 同步远程
2. 使用 `git rebase origin/{base-branch}` 而非 `git merge`
3. 逐个解决冲突文件，优先保留功能完整性
4. 解决后执行 `git rebase --continue`
5. 如果冲突过于复杂，执行 `git rebase --abort` 回退，寻求人工协助

---

## 日常操作速查

```bash
# 开始新功能
git checkout develop && git pull origin develop
git checkout -b feature/T-023-profile-edit

# 开发过程中同步 develop
git fetch origin develop && git rebase origin/develop

# 提交
git add . && git commit -m "feat(profile): 添加用户资料编辑页面"

# 推送并创建 PR
git push -u origin feature/T-023-profile-edit
```

---

## .gitignore 必备项

- IDE 配置（`.idea/`, `.vscode/`, `*.iml`）
- 依赖目录（`node_modules/`, `.dart_tool/`, `Pods/`）
- 构建产物（`build/`, `dist/`, `.next/`）
- 环境文件（`.env`, `.env.local`）
- OS 文件（`.DS_Store`, `Thumbs.db`）
- 日志文件（`*.log`）

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 完成一个包含多个改动的功能开发后提交

```
feat(auth): 增加基于 JWT 的双因素认证流程

- 新增 TOTP 验证接口 POST /api/v1/auth/totp/verify
- 调整 user 表 schema，增加 totp_secret 字段
- 添加 3 个单元测试覆盖正常/过期/错误 token 路径

关联: T-042
```

**评析**: type 准确、scope 明确、body 逐条列出改动并说明 Why、关联了任务 ID。

### 反向范例 (Don't)

```
Update files
fix some bugs and added 2fa
```

**评析**: 缺少 type 和 scope 前缀，信息模糊无法追溯，多种改动混在一起（fix + feat），没有分条列出具体变更。

---

## 注意事项

- 当 diff 极其巨大时，提醒用户使用 `git add -p` 拆分 commit，避免一个 commit 杂糅多种功能。
- 绝不执行 `git push -f` 到共享分支（`main`/`develop`），除非用户明确强制要求并已确认风险。
- 不要提交 `.env` 文件（用 `.env.example` 作为模板）。
- 不要提交大文件（用 Git LFS 或 CDN）。
- 不要用无意义的 commit message（`fix`, `update`, `wip`）。
