---
name: oms-git-workflow
description: Invoked during code version control operations to ensure compliance with team version management standards. Handles generating Commit Messages, managing branch strategies, initiating PRs/MRs, and resolving merge conflicts. Activated when users need to commit code, generate commit messages, create branches, initiate Pull Requests, resolve merge conflicts, view git diff, standardize version management, or mention commit, branch, merge, rebase, PR, MR, git flow, version control, commit message.
globs: [".git/*", "COMMIT_EDITMSG", ".github/workflows/*", ".github/PULL_REQUEST_TEMPLATE.md"]
---

# Skill: oms-git-workflow (Git Version Management)

Helps developers and Agents standardize Git version control operations, including Commit Message writing, branch management, PR submission, and merge conflict resolution. Ensures version history in team collaboration is clear, traceable, and auditable.

> **Core Principle**: Every commit is a promise to the team -- a clear commit message lets teammates understand the change intent without reading the code.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Git, Conventional Commits v1.0.0
- **Mandatory Requirements**:
  1. Commit Messages must follow the `<type>(<scope>): <subject>` format.
  2. Must read actual changes via `git diff` before generating commit messages; fabrication is strictly prohibited.
  3. Subject must not exceed 50 characters; body should explain **Why**, not just What.
  4. Breaking changes must be annotated in the footer with `BREAKING CHANGE:`.

---

## Advanced Reference Quick Lookup

Detailed templates and example libraries are available in the `references/` directory. Read the corresponding file when executing the relevant step.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Commit Message Example Library | `references/commit-message-examples.md` | When writing commit messages, consult examples of the same type |
| Branch Strategy Templates | `references/branch-strategy-templates.md` | When creating branches or planning branch strategies |
| PR Standard Templates | `references/pr-templates.md` | When initiating a Pull Request |

---

## Execution Steps

### Step 1: Read Change Content

Before generating any commit message, you must first execute:

```bash
git diff --staged          # View staged changes
git diff                   # View unstaged changes
git status --short         # View file status overview
```

Analyze based on diff content: What is the **purpose** of the change (feat / fix / refactor, etc.)? Which **module** (scope) is involved?

### Step 2: Generate Commit Message

Use Conventional Commits format:

```
<type>(<scope>): <subject>

<body>

<footer>
```

**Type Quick Reference**:

| type | Description | Example |
|------|------------|---------|
| `feat` | New feature | feat(auth): add WeChat login |
| `fix` | Bug fix | fix(cart): fix crash when quantity is 0 |
| `docs` | Documentation change | docs: update API documentation |
| `style` | Formatting adjustment (no logic change) | style: standardize indentation to 2 spaces |
| `refactor` | Refactoring (no feature change) | refactor(user): extract common validation logic |
| `perf` | Performance optimization | perf: lazy load homepage list |
| `test` | Test related | test(auth): add login unit tests |
| `chore` | Build/tooling change | chore: upgrade Flutter to 3.24 |
| `ci` | CI/CD change | ci: add GitHub Actions deployment |

For more examples, see `references/commit-message-examples.md`.

### Step 3: Manage Branches

Follow the simplified Git Flow model:

```
main (production, always deployable)
  +-- develop (development mainline)
        +-- feature/T-023-profile-edit (feature branch)
        +-- fix/T-025-crash-on-login (fix branch)
        +-- hotfix/critical-fix (hotfix branch)
```

**Branch Naming Rules**:
- `feature/{task-id}-{brief-description}` -- New feature
- `fix/{task-id}-{brief-description}` -- Bug fix
- `hotfix/{description}` -- Production hotfix
- `release/{version}` -- Release branch

For more branch strategies (Trunk-Based, GitHub Flow), see `references/branch-strategy-templates.md`.

### Step 4: Submit PR

PR title format follows Commit Message: `type(scope): subject`

PR description must include: change description, change type, linked task, and test notes. For complete templates, see `references/pr-templates.md`.

**Merge Strategy**:
- **Squash Merge** -- Feature branch -> develop (keep history clean)
- **Merge Commit** -- develop -> main (preserve full history)
- Rebase to latest base branch before merging

### Step 5: Conflict Resolution

1. First run `git fetch origin` to sync remote
2. Use `git rebase origin/{base-branch}` instead of `git merge`
3. Resolve conflict files one by one, prioritizing feature completeness
4. After resolution, run `git rebase --continue`
5. If conflicts are too complex, run `git rebase --abort` to roll back, seek manual assistance

---

## Daily Operations Quick Reference

```bash
# Start new feature
git checkout develop && git pull origin develop
git checkout -b feature/T-023-profile-edit

# Sync develop during development
git fetch origin develop && git rebase origin/develop

# Commit
git add . && git commit -m "feat(profile): add user profile edit page"

# Push and create PR
git push -u origin feature/T-023-profile-edit
```

---

## .gitignore Essentials

- IDE configuration (`.idea/`, `.vscode/`, `*.iml`)
- Dependency directories (`node_modules/`, `.dart_tool/`, `Pods/`)
- Build artifacts (`build/`, `dist/`, `.next/`)
- Environment files (`.env`, `.env.local`)
- OS files (`.DS_Store`, `Thumbs.db`)
- Log files (`*.log`)

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Committing after completing a feature with multiple changes

```
feat(auth): add JWT-based two-factor authentication flow

- Added TOTP verification endpoint POST /api/v1/auth/totp/verify
- Modified user table schema, added totp_secret field
- Added 3 unit tests covering normal/expired/invalid token paths

Related: T-042
```

**Analysis**: Accurate type, clear scope, body lists changes with Why explanation, linked to task ID.

### Negative Example (Don't)

```
Update files
fix some bugs and added 2fa
```

**Analysis**: Missing type and scope prefix, information is vague and untraceable, multiple types of changes mixed together (fix + feat), no itemized list of specific changes.

---

## Notes

- When the diff is extremely large, remind the user to use `git add -p` to split commits, avoiding a single commit that mixes multiple features.
- Never run `git push -f` to shared branches (`main`/`develop`), unless the user explicitly requests it and has confirmed the risk.
- Don't commit `.env` files (use `.env.example` as a template).
- Don't commit large files (use Git LFS or CDN).
- Don't use meaningless commit messages (`fix`, `update`, `wip`).
