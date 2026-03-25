# RLS 策略模板库

> 本文件提供 Supabase Row Level Security (RLS) 的常见策略模板。
> 建表后的第一条语句必须是 `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`。

---

## 1. 个人数据保护（用户只能访问自己的数据）

```sql
-- 启用 RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- 读：仅查看自己的数据
CREATE POLICY "user_profiles_select_own"
  ON public.user_profiles
  FOR SELECT
  USING (auth.uid() = user_id);

-- 写：仅修改自己的数据
CREATE POLICY "user_profiles_update_own"
  ON public.user_profiles
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- 插入：只能为自己创建记录
CREATE POLICY "user_profiles_insert_own"
  ON public.user_profiles
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- 删除：只能删自己的
CREATE POLICY "user_profiles_delete_own"
  ON public.user_profiles
  FOR DELETE
  USING (auth.uid() = user_id);
```

---

## 2. 组织 / 团队数据隔离

```sql
ALTER TABLE public.team_documents ENABLE ROW LEVEL SECURITY;

-- 读：同团队成员可查看
CREATE POLICY "team_documents_select"
  ON public.team_documents
  FOR SELECT
  USING (
    team_id IN (
      SELECT team_id FROM public.team_members
      WHERE user_id = auth.uid()
    )
  );

-- 写：仅团队管理员可修改
CREATE POLICY "team_documents_modify"
  ON public.team_documents
  FOR ALL
  USING (
    team_id IN (
      SELECT team_id FROM public.team_members
      WHERE user_id = auth.uid() AND role = 'admin'
    )
  )
  WITH CHECK (
    team_id IN (
      SELECT team_id FROM public.team_members
      WHERE user_id = auth.uid() AND role = 'admin'
    )
  );
```

---

## 3. 公开读 + 仅作者写

适用于博客文章、公开评论等场景。

```sql
ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;

-- 读：所有已认证用户（或匿名用户）可读
CREATE POLICY "posts_public_read"
  ON public.posts
  FOR SELECT
  USING (published = true);

-- 写：仅作者本人
CREATE POLICY "posts_author_write"
  ON public.posts
  FOR ALL
  USING (auth.uid() = author_id)
  WITH CHECK (auth.uid() = author_id);
```

---

## 4. 管理员全权 + 普通用户受限

```sql
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

-- 管理员：全部操作
CREATE POLICY "settings_admin_all"
  ON public.settings
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.user_roles
      WHERE user_id = auth.uid() AND role = 'admin'
    )
  );

-- 普通用户：只读
CREATE POLICY "settings_user_read"
  ON public.settings
  FOR SELECT
  USING (true);
```

---

## 5. Service Role 旁路模式

当业务逻辑过于复杂，无法用 RLS 策略表达时，使用 `SECURITY DEFINER` 函数：

```sql
-- 创建安全函数（以超级权限执行，绕过 RLS）
CREATE OR REPLACE FUNCTION public.admin_get_all_users()
RETURNS SETOF public.user_profiles
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT * FROM public.user_profiles;
$$;

-- 在函数内部手动检查权限
CREATE OR REPLACE FUNCTION public.transfer_ownership(
  p_document_id uuid,
  p_new_owner_id uuid
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- 手动权限校验
  IF NOT EXISTS (
    SELECT 1 FROM public.documents
    WHERE id = p_document_id AND owner_id = auth.uid()
  ) THEN
    RAISE EXCEPTION 'Unauthorized: not the document owner';
  END IF;

  UPDATE public.documents
  SET owner_id = p_new_owner_id
  WHERE id = p_document_id;
END;
$$;
```

---

## RLS 调试技巧

```sql
-- 检查某张表的所有 RLS 策略
SELECT * FROM pg_policies WHERE tablename = 'your_table';

-- 临时以某用户身份测试 RLS
SET request.jwt.claims = '{"sub": "user-uuid-here"}';
SELECT * FROM public.your_table;  -- 验证 RLS 是否生效
RESET request.jwt.claims;
```
