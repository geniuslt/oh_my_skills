---
name: oms-supabase-patterns
description: Supabase full-stack development best practices guide, standardizing Edge Functions development, RLS row-level security policy design, and database Migration pipelines. Triggered when users need to write Edge Functions, design database table structures, configure RLS policies, generate Migration scripts, implement Supabase authentication, or handle Webhook callbacks. When the user mentions "supabase", "edge function", "rls", "row level security", "migration", "supabase auth", "deno function", "database security", "row-level security", "supabase client", or any intent involving Supabase backend development, this Skill must be used.
globs: ["supabase/functions/**/*.ts", "supabase/migrations/**/*.sql", "src/**/supabase*.ts"]
---

# Skill: oms-supabase-patterns (Supabase Full-Stack Best Practices)

A collection of battle-tested architecture patterns and best practices for Supabase full-stack development. Covers Edge Functions, RLS policy design, Migration standards, and authentication verification.

---

## Usage

```bash
# Automatically activated when working with Supabase development
oms-supabase-patterns
```

---

## Technical Stack & Constraints

- **Runtime**: Supabase CLI, Deno (Edge Functions), PostgreSQL
- **Mandatory Requirements**:
  1. Must use `Deno.env.get()` to read environment variables; `process.env` is prohibited
  2. The first statement after creating a table must be `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`
  3. Authentication must go through JWT server-side verification (`supabase.auth.getUser()`); trusting client-provided userId is prohibited
  4. All schema changes must go through Migration files; directly modifying production via the console is prohibited

---

## Execution Steps

### Step 1: Identify Development Scenario

Match the user's requirements to the appropriate pattern and reference file:

| Scenario | Core Pattern | Reference File |
|----------|-------------|----------------|
| New Edge Function | Standard skeleton + CORS + Auth | `references/edge-function-patterns.md` |
| Webhook receiver | Signature verification + Service Role Client | `references/edge-function-patterns.md` > Webhook |
| Design RLS policies | Personal data / Team isolation / Public read | `references/rls-policy-templates.md` |
| Create table + Migration | Idempotent table creation + RLS + Index + Trigger | `references/migration-best-practices.md` |
| Scheduled tasks | pg_cron + Edge Function | `references/edge-function-patterns.md` > Cron |

### Step 2: Edge Functions Development

Follow the standard skeleton in `references/edge-function-patterns.md`:

1. **CORS Preflight** — All functions must handle `OPTIONS` requests
2. **Auth verification** — Get the real user from the JWT in the `Authorization` Header; trusting userId from the request body is prohibited
3. **Unified error handling** — Wrap business logic in try/catch, return structured error responses
4. **Shared modules** — Extract CORS, auth, and response formatting to the `supabase/functions/_shared/` directory

### Step 3: RLS Policy Design

Follow `references/rls-policy-templates.md` to choose the appropriate policy template:

- **Enable RLS by default** — First statement after creating a table
- **Separate read and write** — Define SELECT policies and INSERT/UPDATE/DELETE policies separately
- **Principle of least privilege** — Users can only access their own (or their team's) data
- **Use Security Definer cautiously** — Only use for complex business logic that RLS cannot express; permissions must be manually verified inside the function

### Step 4: Migration Standards

Follow `references/migration-best-practices.md`:

- **One Migration does one thing** (don't mix table creation, column addition, and index changes)
- **Idempotency first** — `IF NOT EXISTS` / `IF EXISTS`
- **Naming convention** — `{action}_{table_name}_{detail}` (e.g., `create_documents_table`)
- **Auto-update timestamps** — Include `updated_at` trigger when creating tables

---

## Notes

- **Environment variables**: `process.env` is not available in Deno; must use `Deno.env.get()`
- **Service Role privileges**: A Client initialized with `SUPABASE_SERVICE_ROLE_KEY` bypasses RLS. Do not use the same Client instance for both user-side queries and elevated-privilege queries
- **Webhook scenarios**: Requests come from third-party servers, not user browsers; must use Service Role Client and verify the Webhook signature
- **Migration rollback**: Supabase CLI does not support automatic rollback; back up before major changes

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Create user table + RLS + Migration

```sql
-- supabase/migrations/20240101000000_create_user_profiles.sql

CREATE TABLE IF NOT EXISTS public.user_profiles (
  id uuid REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  display_name text NOT NULL,
  avatar_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- Enable RLS immediately after table creation
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- Read: can only view own Profile
CREATE POLICY "user_profiles_select_own" ON public.user_profiles
  FOR SELECT USING (auth.uid() = id);

-- Write: can only modify own Profile
CREATE POLICY "user_profiles_update_own" ON public.user_profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- Insert: can only create for self
CREATE POLICY "user_profiles_insert_own" ON public.user_profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- Index
CREATE INDEX IF NOT EXISTS idx_user_profiles_display_name
  ON public.user_profiles(display_name);
```

### Negative Example (Don't)

**Incorrect approach**: Not enabling RLS after table creation, trusting client userId in Edge Function

```sql
-- Wrong: RLS not enabled, anonymous users can read/write all data
CREATE TABLE public.user_profiles (
  id uuid PRIMARY KEY,
  display_name text
);
```

```typescript
// Wrong: directly using userId from request body, attackers can forge it
const { userId, data } = await req.json()
await supabase.from('user_profiles').update(data).eq('id', userId)
```

**Problems**:
1. RLS not enabled, any anonymous request can read/write all data
2. Trusting client-provided `userId`, attackers can modify any user's data
3. Correct approach: Enable RLS + get real user identity from JWT via `auth.getUser()`
