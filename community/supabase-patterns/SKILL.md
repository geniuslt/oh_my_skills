---
name: "oms:supabase-patterns"
description: Supabase 开发全栈最佳实践指南 — 标准化 Edge Functions 编写、RLS (行级安全) 策略设计、以及数据库 Migration 流水线。涵盖鉴权验证、异常处理与类型安全。
globs: ["supabase/functions/**/*.ts", "supabase/migrations/**/*.sql", "src/**/supabase*.ts"]
---

# Skill: Supabase Patterns

这份指南汇总了在 Supabase 全栈开发中经过大量实战验证的架构模式和最佳实践。当你在编写 Edge Function、涉及数据库设计及安全性时应当自动遵循。

## 使用方式

当用户要求：
- "新建/修改一个 Edge Function"
- "设计数据库表和 RLS"
- "生成数据库 Migration 脚本"
请参考并遵守本指南。
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：Supabase 安全与架构底线。

- **框架/库版本**: Supabase CLI, Deno, PostgreSQL.
- **强制要求**:
  1. 必须使用 `Deno.env.get` 读取环境变量，禁止使用 `process.env`。
  2. 建表脚本必须连同开启 RLS 的 `ALTER TABLE` 一同生成。

---

## 核心模式

### 模式一：Edge Functions 标准模板

在开发 Edge Function 时，强烈建议遵循以下规范：

1. **统一 CORS 和异常捕获**
```typescript
import { serve } from 'https://deno.land/std@0.168.0/http/server.ts'
import { corsHeaders } from '../_shared/cors.ts'

serve(async (req) => {
  // CORS Preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { name } = await req.json()
    return new Response(JSON.stringify({ message: `Hello ${name}!` }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    })
  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    })
  }
})
```

2. **鉴权必须在服务端通过 JWT 验证**
千万不要信任客户端传过来的 `userId`。必须使用 Request Header 中的 `Authorization` JWT 来换取真实用户信息。

```typescript
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'

// 在 Edge Function 内部
const supabaseClient = createClient(
  Deno.env.get('SUPABASE_URL') ?? '',
  Deno.env.get('SUPABASE_ANON_KEY') ?? '',
  { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
)

// 使用 getUser 安全获取当前用户
const { data: { user }, error } = await supabaseClient.auth.getUser()
if (error || !user) throw new Error('Unauthorized')
```

### 模式二：RLS (Row Level Security) 设计哲学

1. **默认开启 RLS**：建表后首个动作必须是开启行级安全 `ALTER TABLE my_table ENABLE ROW LEVEL SECURITY;`。
2. **读写分离策略**：
   - 读 (SELECT): `auth.uid() = user_id` 控制个人数据可见。
   - 写 (INSERT/UPDATE/DELETE): 控制个人修改权限或仅限 Service Role 后台修改。
3. **安全函数越权执行 (Security Definer)**：如果业务极其复杂且无法用单次 RLS 表达，使用 `SECURITY DEFINER` 数据库函数来绕过 RLS 并在函数内部手动写逻辑进行权限卡点，严防注入。

### 模式三：Migration 本地化策略

1. **绝对禁止手动在生产控制台修改结构**，所有的表结构变更必须化作 Migration 脚本。
2. **规范命令流程**：
   - 生成：`supabase migration new create_users_table`
   - 应用：`supabase db push` (直接推远端) 或 `supabase migration up` (本地)
3. **Idempotence (幂等性)**：尽可能让变更保持幂等，如 `CREATE TABLE IF NOT EXISTS`。虽然对于 Supabase 并非强制，但这是防止冲突的好习惯。

---

## 注意事项

- **环境变量**：Deno 运行环境中无法读取普通 Node `process.env`，必须使用 `Deno.env.get()`。
- **Service Role 权限**：若 Edge Function 初始化 Supabase Client 传入了 `SUPABASE_SERVICE_ROLE_KEY`，该 Client 将拥有无视 RLS 的超级上帝权限。请不要将用户侧的查询和提权查询混在一个 Client 实例内，以免数据穿透。

---

## Few-Shot 最佳范例 (Examples)

### 🟢 正向范例 (Do)
```sql
-- 规范：建表后立刻开启 RLS 保护
CREATE TABLE public.profiles (
  id uuid references auth.users not null primary key,
  username text unique
);
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
```

### 🔴 反向范例 (Don't)
```sql
-- 错误：建表后光秃秃的，导致所有匿名用户都可以读写你的数据
CREATE TABLE public.profiles (
  id uuid references auth.users not null primary key,
  username text unique
);
```

---

## 参考资料

- [Supabase Edge Functions Docs](https://supabase.com/docs/guides/functions)
- [Supabase RLS Documentation](https://supabase.com/docs/guides/auth/row-level-security)

