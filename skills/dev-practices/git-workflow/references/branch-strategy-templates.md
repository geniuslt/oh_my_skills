# 分支策略模板

本文件为 `oms-git-workflow` Skill 的参考资料，提供 3 种常见分支策略模板，根据团队规模和项目性质选择适合的策略。

---

## 1. 简化 Git Flow（推荐 - 中小团队）

适用于 3-15 人团队、有明确版本发布节奏的项目。

### 分支结构

```
main（生产环境，始终可部署）
  └── develop（开发主线）
        ├── feature/T-023-profile-edit（功能分支）
        ├── feature/T-024-payment（功能分支）
        ├── fix/T-025-crash-on-login（修复分支）
        └── release/v1.2.0（发布分支，可选）
  └── hotfix/critical-security-fix（从 main 切出）
```

### 工作流程

```
1. 开发者从 develop 切出 feature 分支
2. 在 feature 分支上开发，定期 rebase develop
3. 开发完成后提交 PR → develop
4. Code Review 通过后 Squash Merge
5. 发布时从 develop 切出 release 分支（或直接合并到 main）
6. main 上打 tag 标记版本号

紧急修复:
1. 从 main 切出 hotfix 分支
2. 修复后同时 PR 到 main 和 develop
```

### 分支命名规则

```
feature/{task-id}-{简要描述}    # feature/T-023-profile-edit
fix/{task-id}-{简要描述}        # fix/T-025-crash-on-login
hotfix/{描述}                   # hotfix/critical-security-fix
release/{version}               # release/v1.2.0
```

### 合并策略

| 来源 | 目标 | 策略 | 原因 |
|------|------|------|------|
| feature → develop | Squash Merge | 保持 develop 历史干净 |
| develop → main | Merge Commit | 保留完整历史，便于追溯 |
| hotfix → main | Merge Commit | 保留修复记录 |
| hotfix → develop | Cherry-pick 或 Merge | 确保 develop 包含修复 |

---

## 2. GitHub Flow（极简 - 小团队或持续部署）

适用于 1-5 人团队、持续部署（CD）的项目，没有固定发布周期。

### 分支结构

```
main（生产环境，每次合并后自动部署）
  ├── feature/add-search（功能分支）
  ├── fix/login-error（修复分支）
  └── experiment/new-algorithm（实验分支）
```

### 工作流程

```
1. 所有人从 main 切出分支
2. 在分支上开发，频繁小步提交
3. 提交 PR → main
4. CI 自动运行测试
5. Code Review 通过后合并
6. 合并后自动部署到生产
```

### 适用条件

- 团队规模小（1-5 人）
- 有完善的 CI/CD 和自动化测试
- 不需要维护多个发布版本
- 能做到频繁小步发布

---

## 3. Trunk-Based Development（高效 - 成熟团队）

适用于有成熟 CI/CD 和 Feature Flag 基础设施的团队。

### 分支结构

```
main / trunk（所有人直接向这里提交）
  ├── short-lived/user-search（短命分支，< 2 天）
  └── release/v2.0（可选，仅在需要时创建）
```

### 工作流程

```
1. 开发者创建极短命的分支（生命周期 < 2 天）
2. 频繁小步提交，每天至少合并一次到 trunk
3. 使用 Feature Flag 控制未完成功能的可见性
4. CI 在每次提交后自动运行全量测试
5. 从 trunk 直接部署，或切出 release 分支

关键实践:
- 每个分支的生命周期不超过 2 天
- 使用 Feature Flag 替代长命分支
- CI 必须在 10 分钟内完成
```

### 前置条件

- 全量自动化测试覆盖率 > 80%
- CI 流水线 < 10 分钟
- Feature Flag 基础设施就绪
- 团队有持续集成的纪律

---

## 策略选择指南

| 维度 | 简化 Git Flow | GitHub Flow | Trunk-Based |
|------|--------------|-------------|-------------|
| 团队规模 | 3-15 人 | 1-5 人 | 5-50+ 人 |
| 发布频率 | 按版本发布 | 持续部署 | 持续部署 |
| 测试要求 | 中等 | 较高 | 极高 |
| 复杂度 | 中等 | 低 | 低（但前置高） |
| 适合项目 | 移动端、桌面端 | Web SaaS、API | 大型 Web 服务 |

---

## 分支保护规则建议

无论选择哪种策略，以下保护规则建议启用：

```
main 分支:
- [x] 禁止直接推送（Require PR）
- [x] 至少 1 人 Code Review
- [x] CI 检查全部通过
- [x] 分支必须是最新（Require up-to-date）
- [x] 禁止 Force Push

develop 分支（如使用 Git Flow）:
- [x] 禁止直接推送
- [x] CI 检查通过
- [ ] Code Review（可选，视团队效率）
```
