# Migration 最佳实践

> 本文件整理 Supabase 数据库 Migration 的规范和常用模板，确保数据库变更安全、可追溯、可回滚。

---

## 核心原则

1. **所有结构变更必须通过 Migration 文件**：禁止在 Supabase Dashboard SQL Editor 中直接修改生产库结构
2. **幂等性优先**：尽可能使用 `IF NOT EXISTS` / `IF EXISTS`，让 Migration 可重复执行
3. **原子性**：一个 Migration 文件只做一件事（建表、加列、改索引），不要混合多个不相关的变更
4. **前向兼容**：新增列使用 `DEFAULT` 值或允许 `NULL`，避免破坏已有数据

---

## 常用命令

```bash
# 创建新的 Migration 文件
supabase migration new create_users_table

# 本地应用 Migration
supabase db reset          # 重置本地数据库并重跑所有 Migration

# 推送到远程
supabase db push           # 将本地 Migration 推送到远程 Supabase 项目

# 查看 Migration 状态
supabase migration list    # 列出所有 Migration 及其应用状态
```

---

## 模板一：建表 + RLS + 索引

```sql
-- 建表
CREATE TABLE IF NOT EXISTS public.documents (
  id uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  title text NOT NULL,
  content text DEFAULT '',
  author_id uuid NOT NULL REFERENCES auth.users(id) ON DELETE CASCADE,
  team_id uuid REFERENCES public.teams(id) ON DELETE SET NULL,
  status text NOT NULL DEFAULT 'draft' CHECK (status IN ('draft', 'published', 'archived')),
  created_at timestamptz NOT NULL DEFAULT now(),
  updated_at timestamptz NOT NULL DEFAULT now()
);

-- 启用 RLS（建表后的第一条语句）
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;

-- RLS 策略
CREATE POLICY "documents_select_own" ON public.documents
  FOR SELECT USING (auth.uid() = author_id);

CREATE POLICY "documents_insert_own" ON public.documents
  FOR INSERT WITH CHECK (auth.uid() = author_id);

CREATE POLICY "documents_update_own" ON public.documents
  FOR UPDATE USING (auth.uid() = author_id)
  WITH CHECK (auth.uid() = author_id);

-- 索引
CREATE INDEX IF NOT EXISTS idx_documents_author_id ON public.documents(author_id);
CREATE INDEX IF NOT EXISTS idx_documents_team_id ON public.documents(team_id);
CREATE INDEX IF NOT EXISTS idx_documents_status ON public.documents(status);

-- 自动更新 updated_at 触发器
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$;

CREATE TRIGGER set_documents_updated_at
  BEFORE UPDATE ON public.documents
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();
```

---

## 模板二：安全加列

```sql
-- 新增列（带默认值，不破坏已有数据）
ALTER TABLE public.documents
  ADD COLUMN IF NOT EXISTS category text DEFAULT 'general';

-- 如果需要索引
CREATE INDEX IF NOT EXISTS idx_documents_category
  ON public.documents(category);
```

---

## 模板三：枚举类型变更

```sql
-- PostgreSQL 不支持直接从 enum 中删除值，推荐使用 CHECK 约束替代 enum
-- 如果已经使用了 enum，可以这样添加新值：
ALTER TYPE public.document_status ADD VALUE IF NOT EXISTS 'review';
```

---

## 模板四：创建数据库函数

```sql
CREATE OR REPLACE FUNCTION public.get_user_documents(p_user_id uuid)
RETURNS SETOF public.documents
LANGUAGE sql
STABLE
SECURITY INVOKER  -- 使用调用者的 RLS 权限（默认且推荐）
SET search_path = public
AS $$
  SELECT * FROM public.documents
  WHERE author_id = p_user_id
  ORDER BY created_at DESC;
$$;
```

---

## 模板五：种子数据（开发环境）

种子数据放在 `supabase/seed.sql` 中，仅在 `supabase db reset` 时执行：

```sql
-- supabase/seed.sql
-- 仅用于本地开发环境，生产环境不执行

INSERT INTO public.teams (id, name) VALUES
  ('00000000-0000-0000-0000-000000000001', 'Demo Team')
ON CONFLICT (id) DO NOTHING;
```

---

## 命名规范

| 对象 | 命名格式 | 示例 |
|------|---------|------|
| Migration 文件 | `{动作}_{表名}_{细节}` | `create_documents_table` |
| 表名 | 复数、snake_case | `user_profiles` |
| 列名 | snake_case | `created_at` |
| 索引 | `idx_{表名}_{列名}` | `idx_documents_author_id` |
| RLS 策略 | `{表名}_{操作}_{范围}` | `documents_select_own` |
| 函数 | `{动词}_{描述}` | `get_user_documents` |
| 触发器 | `set_{表名}_{动作}` | `set_documents_updated_at` |
