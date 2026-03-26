# PR Standard Templates

This file is a reference for the `oms-git-workflow` Skill, providing Pull Request templates for different scenarios. Select the appropriate template based on the change type when creating a PR.

---

## 1. Feature Development PR Template

Applicable to `feat` type PRs.

```markdown
## Change Description

{Briefly describe what was done and why}

## Change Type

- [x] New feature (feat)
- [ ] Bug fix (fix)
- [ ] Refactoring (refactor)
- [ ] Performance optimization (perf)
- [ ] Other: {specify}

## Related Task

- {Task ID}: {Task name}

## Scope of Changes

### New Files
- `src/services/payment_service.dart` -- Payment service core logic
- `src/screens/payment_screen.dart` -- Payment page UI

### Modified Files
- `src/models/order.dart` -- Added paymentMethod field
- `src/routes.dart` -- Registered payment page route

## Test Notes

- [x] Unit tests pass (5 new cases added)
- [x] Manual testing passed
- [x] Build passed
- [ ] E2E tests passed (if applicable)

## Screenshots / Screen Recording (if UI changes involved)

{Paste screenshots or screen recording GIFs}

## Self-Review Checklist

- [x] Code follows project coding standards
- [x] No hardcoded credentials or sensitive information
- [x] No leftover console.log / print debug statements
- [x] Commit messages follow Conventional Commits format
```

---

## 2. Bug Fix PR Template

Applicable to `fix` type PRs.

```markdown
## Bug Description

**Symptom**: {What the user observed}
**Steps to Reproduce**:
1. {Step 1}
2. {Step 2}
3. {Observed error behavior}

**Expected Behavior**: {What should have happened}

## Root Cause Analysis

{Root cause of the bug, precise to code line/logic}

## Fix Approach

{Brief description of the fix strategy}

## Change Type

- [ ] New feature (feat)
- [x] Bug fix (fix)
- [ ] Refactoring (refactor)
- [ ] Other

## Related Issue

- Fixes #{issue-number}

## Scope of Changes

- `{file path}` -- {modification description}

## Test Notes

- [x] Added regression test to reproduce this bug
- [x] Manual reproduction confirmed fixed
- [x] No regression in related functionality

## Impact Assessment

- Impact scope: {global / local module}
- Data migration needed: {yes / no}
- User notification needed: {yes / no}
```

---

## 3. Refactoring PR Template

Applicable to `refactor` type PRs, emphasizing no functional changes.

```markdown
## Refactoring Goal

{Why refactoring is needed, what technical debt it addresses}

## Change Type

- [ ] New feature (feat)
- [ ] Bug fix (fix)
- [x] Refactoring (refactor)
- [ ] Other

## Refactoring Strategy

{What refactoring techniques were used: Extract Method / Split Class / Strategy Pattern, etc.}

## Scope of Changes

### Before Refactoring
- `{old file path}` -- {original structure description}

### After Refactoring
- `{new file path}` -- {new structure description}

## Functional Impact Statement

**This refactoring does not change any externally observable behavior.**

Verification:
- [x] All existing tests pass, unmodified
- [x] Manual smoke test passed
- [x] API contracts unchanged

## Self-Review Checklist

- [x] No functional changes
- [x] All existing tests pass
- [x] Line count change is reasonable (note: +{N} / -{N})
```

---

## 4. Emergency Hotfix PR Template

Applicable to emergency scenarios where a `hotfix` branch is merged directly to `main`.

```markdown
## [HOTFIX] {Issue Summary}

**Severity Level**: P0 / P1
**Impact Scope**: {affected users/functionality}
**Discovery Time**: {time}

## Issue Description

{Briefly describe the production issue}

## Root Cause

{Root cause of the issue}

## Fix Approach

{Fix strategy, minimize changes}

## Scope of Changes

- `{file path}` -- {modification description}

## Test Notes

- [x] Manual verification passed after fix
- [x] Regression tests show no degradation
- [ ] Synced to develop branch

## Deployment Notes

- {Whether cache clearing / service restart / data repair is needed}
- {Rollback plan}
```

---

## PR Title Standards

PR title format is consistent with Commit Message:

```
type(scope): subject
```

**Examples**:
- `feat(payment): integrate Alipay mobile payment`
- `fix(auth): fix race condition during JWT Token refresh`
- `refactor(user): split UserService into UserQuery + UserCommand`
- `docs(api): add order module API documentation`

**Prohibited**:
- `Update payment.dart` -- Missing type and scope
- `fix bugs` -- Too vague
- `WIP: working on stuff` -- WIP should not be submitted as a PR (use Draft PR)

---

## Code Review Key Points

Reviewers should focus on the following when reviewing PRs:

1. **Logical Correctness** -- Is the business logic correct, are boundary conditions handled
2. **Security** -- Are there injection risks, hardcoded credentials, sensitive information leaks
3. **Performance** -- Are there N+1 queries, memory leaks, unnecessary re-renders
4. **Readability** -- Are names clear, is logic overly nested
5. **Testing** -- Do critical paths have test coverage
6. **Backward Compatibility** -- Are there Breaking Changes and are they annotated
