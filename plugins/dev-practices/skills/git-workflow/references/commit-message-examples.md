# Commit Message Example Library

This file is a reference for the `oms-git-workflow` Skill, providing high-quality Commit Message examples organized by type. Refer to examples of the same type when writing commit messages.

---

## 1. feat -- New Feature

### Simple Feature

```
feat(user): add user avatar upload feature

- Supports JPG/PNG format, max 5MB
- Auto-crops to 200x200 square after upload
- Endpoint: POST /api/v1/user/avatar
```

### Complex Feature

```
feat(payment): integrate Alipay mobile payment

- Added AlipayService wrapping signature and verification logic
- Added PaymentCallback to handle async notifications
- Supports refund endpoint POST /api/v1/payment/refund
- Added payment_records table to record transaction flow

BREAKING CHANGE: PaymentService interface adds paymentMethod parameter
Related: T-056
```

### Multi-Module Collaboration

```
feat(flutter): add user profile edit page

- Added ProfileEditScreen and corresponding ViewModel
- Supports avatar upload and nickname modification
- Integrated with PUT /api/v1/user/profile

Related: T-023
```

---

## 2. fix -- Bug Fix

### Crash Fix

```
fix(cart): fix app crash when cart quantity is 0

Root cause: CartViewModel.updateQuantity() did not validate negative and zero
value inputs, causing a division-by-zero exception to propagate to the UI layer.

Fix: Added Guard Clause for quantity <= 0, returning error message instead of crashing.

Related: #127
```

### Data Issue Fix

```
fix(order): fix inventory overselling under concurrent orders

Root cause: Inventory deduction did not use database row lock, causing multiple
transactions to read stale values under high concurrency.

Fix: Changed UPDATE stock SET amount = amount - ? WHERE amount >= ?
to SELECT ... FOR UPDATE with row lock before deduction.

Related: T-089
```

### UI Fix

```
fix(ui): fix bottom safe area blocking Tab Bar on iOS 15 and below

- Added SafeArea wrapping BottomNavigationBar
- Only applies on iOS platform without physical Home button
```

---

## 3. refactor -- Refactoring

```
refactor(auth): extract authentication logic from Controller to AuthService

Motivation: LoginController bloated to 500+ lines, authentication logic coupled
with HTTP handling, unit tests required mocking extensive HTTP context.

Changes:
- Added AuthService encapsulating login/logout/refreshToken
- LoginController retains only route binding and parameter validation
- Migrated 8 related unit tests to AuthService.test

No functional changes.
```

---

## 4. perf -- Performance Optimization

```
perf(home): switch homepage product list to paginated lazy loading

Before: Loading all 500+ products at once, first screen load time 3.2s
After: 20 items per page + IntersectionObserver bottom-trigger loading, first screen load time 0.8s

- Added PaginationMixin encapsulating pagination logic
- Added skeleton screen Shimmer component as loading placeholder
```

---

## 5. docs -- Documentation Change

```
docs(api): add order module API documentation

- Added POST /api/v1/orders create order endpoint documentation
- Added error codes 4001~4005 meanings and handling suggestions
- Added request/response JSON Schema examples
```

---

## 6. test -- Testing

```
test(auth): add boundary test cases for login module

Added 5 test cases:
- Email format validation (empty/invalid format/too long)
- Password complexity validation (digits only/too short/special characters)
- Login returns 403 when account is locked

Coverage: auth module 78% -> 92%
```

---

## 7. chore -- Build/Tooling

```
chore(deps): upgrade Flutter SDK to 3.24.0

- Fixed Breaking Changes from 3.22 -> 3.24 (Material 3 enabled by default)
- Updated pubspec.lock
- CI image upgraded accordingly
```

---

## 8. ci -- CI/CD

```
ci: add pre-merge automated check pipeline for PRs

- ESLint + Prettier format checks
- Unit tests + coverage report (threshold 80%)
- Build artifact size comparison (vs main branch)
- Auto-comment on PR with problem lines on failure
```

---

## Anti-Pattern Summary

The following are common low-quality commit messages that are **strictly prohibited**:

| Bad Example | Problem |
|-------------|---------|
| `fix` | No scope, no subject, completely untraceable |
| `update` | Not a valid type, no specific content |
| `wip` | Work-in-progress should not be a formal commit |
| `fix bug` | Missing type prefix, "bug" is too vague |
| `feat: new feature` | Subject repeats the type's semantics, says nothing |
| `fix: fixed the issue` | Doesn't specify which issue was fixed, untraceable |
| `miscellaneous changes` | Single commit contains multiple unrelated changes |
