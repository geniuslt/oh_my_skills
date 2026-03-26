# Code Smell Identification Guide

This file is a reference for the `oms-coding-standards` Skill, helping identify common code smells and providing corresponding refactoring techniques.

---

## Code Smell Classification

Code Smells are categorized into 3 severity levels:

| Level | Description | Handling Strategy |
|-------|------------|-------------------|
| **Critical** | Affects correctness or security | Must fix immediately |
| **Major** | Affects maintainability and readability | Fix in current PR |
| **Minor** | Affects code cleanliness | Record as TODO, fix in later iterations |

---

## Critical Level Smells

### 1. Swallowed Exception

```typescript
// Smell
try {
  await saveOrder(order);
} catch (error) {
  // does nothing
}

// Refactored
try {
  await saveOrder(order);
} catch (error) {
  logger.error('Failed to save order', { orderId: order.id, error });
  throw new OrderSaveError(order.id, error);
}
```

**Identification Signs**: Empty catch blocks, catch blocks with only `console.log`.
**Refactoring Technique**: Log the error + throw a specific error type + notify the caller.

### 2. Hardcoded Credentials

```typescript
// Smell
const API_KEY = 'sk-abc123def456';
const DB_PASSWORD = 'myP@ssw0rd';

// Refactored
const API_KEY = process.env.API_KEY;
const DB_PASSWORD = process.env.DB_PASSWORD;
if (!API_KEY || !DB_PASSWORD) {
  throw new ConfigError('Missing required environment variables');
}
```

**Identification Signs**: String literals in code containing key, secret, password, or token.
**Refactoring Technique**: Extract to environment variables, validate required config exists at startup.

### 3. SQL Injection Risk

```typescript
// Smell
const query = `SELECT * FROM users WHERE name = '${userName}'`;

// Refactored
const query = 'SELECT * FROM users WHERE name = ?';
const result = await db.execute(query, [userName]);
```

**Identification Signs**: String concatenation in SQL statements, template literals directly embedding user input.
**Refactoring Technique**: Use parameterized queries or ORM.

---

## Major Level Smells

### 4. Magic Number/String

```typescript
// Smell
if (retryCount >= 3) { ... }
if (status === 'active') { ... }
setTimeout(callback, 86400000);

// Refactored
const MAX_RETRY_COUNT = 3;
const STATUS_ACTIVE = 'active';
const ONE_DAY_MS = 24 * 60 * 60 * 1000;

if (retryCount >= MAX_RETRY_COUNT) { ... }
if (status === STATUS_ACTIVE) { ... }
setTimeout(callback, ONE_DAY_MS);
```

**Identification Signs**: Numbers appearing directly in code (except 0, 1, -1) and string literals.
**Refactoring Technique**: Extract into named constants or enums.

### 5. Deep Nesting (> 3 Levels)

```typescript
// Smell
function processOrder(order) {
  if (order) {
    if (order.items.length > 0) {
      if (order.status === 'pending') {
        if (order.total > 0) {
          // business logic...
        }
      }
    }
  }
}

// Refactored: Guard Clause
function processOrder(order) {
  if (!order) return;
  if (order.items.length === 0) return;
  if (order.status !== 'pending') return;
  if (order.total <= 0) return;

  // business logic...
}
```

**Identification Signs**: Code indentation exceeding 3-4 levels, forming "arrow-shaped" code.
**Refactoring Technique**: Guard Clause early returns, extract sub-functions, Strategy pattern.

### 6. God Method (> 30 Lines)

```typescript
// Smell: a 100+ line processCheckout function

// Refactored: split into semantically clear sub-functions
async function processCheckout(cart: Cart): Promise<Order> {
  const validatedCart = validateCart(cart);
  const pricing = calculatePricing(validatedCart);
  const payment = await processPayment(pricing);
  const order = await createOrder(validatedCart, payment);
  await sendConfirmationEmail(order);
  return order;
}
```

**Identification Signs**: Functions exceeding 30 lines, requiring scrolling to view completely, function name unable to accurately summarize content.
**Refactoring Technique**: Extract Method, each sub-function < 15 lines.

### 7. Duplicated Code

**Identification Signs**: Two or more places with similar code blocks (> 5 lines).
**Refactoring Techniques**:
- Extract common functions
- Use Template Method pattern
- Use higher-order functions/generics

### 8. Long Parameter List (> 3 Parameters)

```typescript
// Smell
function createUser(name, email, age, role, department, avatar, phone) { ... }

// Refactored
interface CreateUserParams {
  name: string;
  email: string;
  age: number;
  role: UserRole;
  department?: string;
  avatar?: string;
  phone?: string;
}
function createUser(params: CreateUserParams) { ... }
```

**Identification Signs**: Functions with more than 3 parameters.
**Refactoring Technique**: Introduce Parameter Object or Builder pattern.

---

## Minor Level Smells

### 9. Misleading Comment

```typescript
// Smell
// Get user list
async function deleteUser(id: string) { ... }
```

**Identification Signs**: Comment description doesn't match code behavior.
**Refactoring Technique**: Delete outdated comments, or update comments to match the code.

### 10. Dead Code

**Identification Signs**: Commented-out code blocks, conditional branches that never execute, unreferenced functions.
**Refactoring Technique**: Delete directly. Code history is in Git; no need to keep commented-out code.

### 11. Over-Engineering

**Identification Signs**: Factory pattern for interfaces with only one implementation, Strategy pattern for logic that won't change.
**Refactoring Technique**: Follow YAGNI (You Aren't Gonna Need It), remove unnecessary abstraction layers.

### 12. God Class

**Identification Signs**: A class with 10+ public methods, 500+ lines of code, involving multiple unrelated responsibilities.
**Refactoring Technique**: Split by responsibility into multiple small classes, use composition over inheritance.

---

## Smell Identification Quick Reference

| Smell | Identification Keyword | Severity | Preferred Refactoring |
|-------|----------------------|----------|----------------------|
| Swallowed Exception | Empty catch | Critical | Log + rethrow |
| Hardcoded Credentials | key/secret/password literals | Critical | Environment variables |
| SQL Injection | String concatenation SQL | Critical | Parameterized queries |
| Magic Number | Bare numbers other than 0/1 | Major | Named constants |
| Deep Nesting | Indentation > 3 levels | Major | Guard Clause |
| Long Function | > 30 lines | Major | Extract Method |
| Duplicated Code | Similar blocks > 5 lines | Major | Extract common function |
| Long Parameters | Parameters > 3 | Major | Parameter Object |
| Stale Comment | Comment contradicts code | Minor | Delete/update |
| Dead Code | Commented blocks/unreferenced | Minor | Delete |
| Over-Engineering | Single-implementation interface | Minor | Simplify |
| God Class | 500+ lines/10+ methods | Minor | Split |
