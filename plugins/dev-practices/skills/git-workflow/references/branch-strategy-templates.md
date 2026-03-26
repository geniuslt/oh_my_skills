# Branch Strategy Templates

This file is a reference for the `oms-git-workflow` Skill, providing 3 common branch strategy templates. Choose the appropriate strategy based on team size and project nature.

---

## 1. Simplified Git Flow (Recommended - Small to Medium Teams)

Suitable for teams of 3-15 people with a defined version release cadence.

### Branch Structure

```
main (production, always deployable)
  +-- develop (development mainline)
        +-- feature/T-023-profile-edit (feature branch)
        +-- feature/T-024-payment (feature branch)
        +-- fix/T-025-crash-on-login (fix branch)
        +-- release/v1.2.0 (release branch, optional)
  +-- hotfix/critical-security-fix (branched from main)
```

### Workflow

```
1. Developer branches feature from develop
2. Develops on feature branch, periodically rebases develop
3. Submits PR -> develop when development is complete
4. Squash Merge after Code Review approval
5. Cut release branch from develop for release (or merge directly to main)
6. Tag version number on main

Emergency fix:
1. Branch hotfix from main
2. After fix, PR to both main and develop
```

### Branch Naming Rules

```
feature/{task-id}-{brief-description}    # feature/T-023-profile-edit
fix/{task-id}-{brief-description}        # fix/T-025-crash-on-login
hotfix/{description}                     # hotfix/critical-security-fix
release/{version}                        # release/v1.2.0
```

### Merge Strategy

| Source | Target | Strategy | Reason |
|--------|--------|----------|--------|
| feature -> develop | Squash Merge | Keep develop history clean |
| develop -> main | Merge Commit | Preserve full history for traceability |
| hotfix -> main | Merge Commit | Preserve fix records |
| hotfix -> develop | Cherry-pick or Merge | Ensure develop includes the fix |

---

## 2. GitHub Flow (Minimal - Small Teams or Continuous Deployment)

Suitable for teams of 1-5 people with continuous deployment (CD) projects and no fixed release cycle.

### Branch Structure

```
main (production, auto-deploys after each merge)
  +-- feature/add-search (feature branch)
  +-- fix/login-error (fix branch)
  +-- experiment/new-algorithm (experiment branch)
```

### Workflow

```
1. Everyone branches from main
2. Develop on branch with frequent small commits
3. Submit PR -> main
4. CI automatically runs tests
5. Merge after Code Review approval
6. Auto-deploy to production after merge
```

### Applicable Conditions

- Small team size (1-5 people)
- Comprehensive CI/CD and automated testing
- No need to maintain multiple release versions
- Capable of frequent small releases

---

## 3. Trunk-Based Development (Efficient - Mature Teams)

Suitable for teams with mature CI/CD and Feature Flag infrastructure.

### Branch Structure

```
main / trunk (everyone commits directly here)
  +-- short-lived/user-search (short-lived branch, < 2 days)
  +-- release/v2.0 (optional, created only when needed)
```

### Workflow

```
1. Developers create extremely short-lived branches (lifespan < 2 days)
2. Frequent small commits, merge to trunk at least once daily
3. Use Feature Flags to control visibility of incomplete features
4. CI automatically runs full test suite after each commit
5. Deploy directly from trunk, or cut release branches

Key practices:
- Each branch lifespan does not exceed 2 days
- Use Feature Flags instead of long-lived branches
- CI must complete within 10 minutes
```

### Prerequisites

- Full automated test coverage > 80%
- CI pipeline < 10 minutes
- Feature Flag infrastructure ready
- Team has continuous integration discipline

---

## Strategy Selection Guide

| Dimension | Simplified Git Flow | GitHub Flow | Trunk-Based |
|-----------|-------------------|-------------|-------------|
| Team size | 3-15 people | 1-5 people | 5-50+ people |
| Release frequency | Version-based releases | Continuous deployment | Continuous deployment |
| Testing requirements | Medium | High | Very high |
| Complexity | Medium | Low | Low (but high prerequisites) |
| Suitable projects | Mobile, desktop apps | Web SaaS, APIs | Large web services |

---

## Branch Protection Rule Recommendations

Regardless of which strategy is chosen, the following protection rules are recommended:

```
main branch:
- [x] Require PR (no direct push)
- [x] At least 1 Code Review approval
- [x] All CI checks passing
- [x] Require up-to-date branch
- [x] No Force Push

develop branch (if using Git Flow):
- [x] No direct push
- [x] CI checks passing
- [ ] Code Review (optional, depends on team efficiency)
```
