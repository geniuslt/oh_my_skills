---
name: oms-supabase-patterns
description: Supabase 全栈开发最佳实践指南，标准化 Edge Functions 编写、RLS 行级安全策略设计、数据库 Migration 流水线。在用户需要编写 Edge Function、设计数据库表结构、配置 RLS 策略、生成 Migration 脚本、实现 Supabase 鉴权、处理 Webhook 回调时触发。当用户提到「supabase」「edge function」「rls」「row level security」「migration」「supabase auth」「deno function」「数据库安全」「行级安全」「supabase client」或任何涉及 Supabase 后端开发的意图时，必须使用此 Skill。
globs: ["supabase/functions/**/*.ts", "supabase/migrations/**/*.sql", "src/**/supabase*.ts"]
---

# Skill: oms-supabase-patterns（Supabase 全栈最佳实践）

汇总 Supabase 全栈开发中经过实战验证的架构模式和最佳实践。涵盖 Edge Functions、RLS 策略设计、Migration 规范和鉴权验证。

---

## 使用方式

```bash
# 在涉及 Supabase 开发时自动激活
oms-supabase-patterns
```

---

## Technical Stack & Constraints（技术栈与约束）

- **运行时**: Supabase CLI、Deno（Edge Functions）、PostgreSQL
- **强制要求**:
  1. 必须使用 `Deno.env.get()` 读取环境变量，禁止 `process.env`
  2. 建表后的第一条语句必须是 `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`
  3. 鉴权必须通过 JWT 服务端验证（`supabase.auth.getUser()`），禁止信任客户端传递的 userId
  4. 所有结构变更必须通过 Migration 文件，禁止在生产控制台直接修改

---

## 执行步骤

### Step 1: 识别开发场景

根据用户需求匹配对应的模式和参考文件：

| 场景 | 核心模式 | 参考文件 |
|------|---------|---------|
| 新建 Edge Function | 标准骨架 + CORS + 鉴权 | `references/edge-function-patterns.md` |
| Webhook 接收 | 签名验证 + Service Role Client | `references/edge-function-patterns.md` > Webhook |
| 设计 RLS 策略 | 个人数据 / 团队隔离 / 公开读 | `references/rls-policy-templates.md` |
| 建表 + Migration | 幂等建表 + RLS + 索引 + 触发器 | `references/migration-best-practices.md` |
| 定时任务 | pg_cron + Edge Function | `references/edge-function-patterns.md` > Cron |

### Step 2: Edge Functions 开发

遵循 `references/edge-function-patterns.md` 中的标准骨架：

1. **CORS Preflight** — 所有函数必须处理 `OPTIONS` 请求
2. **鉴权验证** — 从 `Authorization` Header 的 JWT 中获取真实用户，禁止信任请求体中的 userId
3. **统一错误处理** — try/catch 包裹业务逻辑，返回结构化错误响应
4. **共享模块** — CORS、鉴权、响应格式抽到 `supabase/functions/_shared/` 目录

### Step 3: RLS 策略设计

遵循 `references/rls-policy-templates.md` 选择合适的策略模板：

- **默认开启 RLS** — 建表后第一条语句
- **读写分离** — SELECT 策略和 INSERT/UPDATE/DELETE 策略分开定义
- **最小权限原则** — 用户只能访问自己（或所属团队）的数据
- **Security Definer 慎用** — 仅在 RLS 无法表达的复杂业务中使用，函数内必须手动校验权限

### Step 4: Migration 规范

遵循 `references/migration-best-practices.md`：

- **一个 Migration 只做一件事**（建表、加列、改索引不混合）
- **幂等性优先** — `IF NOT EXISTS` / `IF EXISTS`
- **命名规范** — `{动作}_{表名}_{细节}`（如 `create_documents_table`）
- **自动更新时间戳** — 建表时附带 `updated_at` 触发器

---

## 注意事项

- **环境变量**: Deno 中无法使用 `process.env`，必须用 `Deno.env.get()`
- **Service Role 权限**: 使用 `SUPABASE_SERVICE_ROLE_KEY` 初始化的 Client 会绕过 RLS。禁止将用户侧查询和提权查询混用同一个 Client 实例
- **Webhook 场景**: 请求来自第三方服务器而非用户浏览器，必须使用 Service Role Client 且验证 Webhook 签名
- **Migration 回滚**: Supabase CLI 不支持自动回滚，重大变更前先备份

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 创建用户表 + RLS + Migration

```sql
-- supabase/migrations/20240101000000_create_user_profiles.sql

CREATE TABLE IF NOT EXISTS public.user_profiles (
  id uuid REFERENCES auth.users(id) ON DELETE CASCADE PRIMARY KEY,
  display_name text NOT NULL,
  avatar_url text,
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 建表后立刻启用 RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- 读：只能查看自己的 Profile
CREATE POLICY "user_profiles_select_own" ON public.user_profiles
  FOR SELECT USING (auth.uid() = id);

-- 写：只能修改自己的 Profile
CREATE POLICY "user_profiles_update_own" ON public.user_profiles
  FOR UPDATE USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- 插入：只能为自己创建
CREATE POLICY "user_profiles_insert_own" ON public.user_profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

-- 索引
CREATE INDEX IF NOT EXISTS idx_user_profiles_display_name
  ON public.user_profiles(display_name);
```

### 反向范例 (Don't)

**错误写法**: 建表后不开启 RLS，在 Edge Function 中信任客户端 userId

```sql
-- 错误：没有启用 RLS，匿名用户可以读写所有数据
CREATE TABLE public.user_profiles (
  id uuid PRIMARY KEY,
  display_name text
);
```

```typescript
// 错误：直接使用请求体中的 userId，攻击者可以伪造
const { userId, data } = await req.json()
await supabase.from('user_profiles').update(data).eq('id', userId)
```

**问题**:
1. 未启用 RLS，任何匿名请求都能读写全部数据
2. 信任客户端传递的 `userId`，攻击者可以修改任意用户的数据
3. 正确做法：启用 RLS + 通过 `auth.getUser()` 从 JWT 获取真实用户身份
