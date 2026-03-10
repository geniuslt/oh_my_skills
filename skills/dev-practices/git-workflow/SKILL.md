---
name: git-workflow
description: Git 工作流规范 — 包括 commit message 格式（Conventional Commits）、分支命名与策略、PR/MR 规范、合并策略等。适用于 git commit、创建分支、提交代码、代码合并和版本管理。
---

# Skill: Git Workflow

Git 版本控制的工作流规范和最佳实践。

---

## 提交信息格式（Conventional Commits）

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Type 类型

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

### 规则

- subject 使用**中文或英文均可**，但项目内需统一
- subject 不超过 50 字符
- body 说明 **Why**（为什么改），不只是 What
- 破坏性变更在 footer 中标注 `BREAKING CHANGE:`

### 示例

```
feat(flutter): 添加用户资料编辑页面

- 新增 ProfileEditScreen 及对应 ViewModel
- 支持头像上传和昵称修改
- 接口对接 PUT /api/v1/user/profile

关联: T-023
```

---

## 分支策略

### 推荐：简化 Git Flow

```
main（生产环境）
  └── develop（开发主线）
        ├── feature/T-023-profile-edit（功能分支）
        ├── feature/T-024-payment（功能分支）
        └── fix/T-025-crash-on-login（修复分支）
```

### 分支命名

```
feature/{task-id}-{简要描述}    # 新功能
fix/{task-id}-{简要描述}        # Bug 修复
hotfix/{描述}                   # 生产热修复
release/{version}               # 发布分支
```

### 规则

- `main` 始终可部署，仅通过 PR 合并
- `develop` 为日常开发主线
- 功能分支从 `develop` 切出，完成后 PR 回 `develop`
- 热修复从 `main` 切出，修复后同时合并到 `main` 和 `develop`

---

## PR（Pull Request）规范

### PR 标题

格式同 Commit Message：`type(scope): subject`

### PR 描述模板

```markdown
## 变更说明
{简要描述做了什么}

## 变更类型
- [ ] 新功能 (feat)
- [ ] Bug 修复 (fix)
- [ ] 重构 (refactor)
- [ ] 其他

## 关联任务
- {任务ID}: {任务名称}

## 测试说明
- [ ] 单元测试通过
- [ ] 手动测试通过
- [ ] 构建通过

## 截图 / 录屏（如涉及 UI 变更）
```

### 合并策略

- **Squash Merge** — 功能分支合并到 develop（保持 develop 历史干净）
- **Merge Commit** — develop 合并到 main（保留完整历史）
- 合并前 Rebase 到最新 base 分支

---

## 日常操作速查

```bash
# 开始新功能
git checkout develop
git pull origin develop
git checkout -b feature/T-023-profile-edit

# 开发过程中同步 develop
git fetch origin develop
git rebase origin/develop

# 提交
git add .
git commit -m "feat(profile): 添加用户资料编辑页面"

# 推送并创建 PR
git push -u origin feature/T-023-profile-edit
```

---

## .gitignore 必备项

- IDE 配置文件（`.idea/`, `.vscode/`, `*.iml`）
- 依赖目录（`node_modules/`, `.dart_tool/`, `Pods/`）
- 构建产物（`build/`, `dist/`, `.next/`）
- 环境文件（`.env`, `.env.local`）
- OS 文件（`.DS_Store`, `Thumbs.db`）
- 日志文件（`*.log`）

---

## 常见陷阱

- ❌ 不要 `git push --force` 到共享分支（`main`/`develop`）
- ❌ 不要提交 `.env` 文件（用 `.env.example` 作为模板）
- ❌ 不要提交大文件（用 Git LFS 或 CDN）
- ❌ 不要把不相关的修改混在一个 commit 里
- ❌ 不要用无意义的 commit message（`fix`, `update`, `wip`）

