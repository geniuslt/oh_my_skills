# RLS Policy Template Library

> This file provides common Row Level Security (RLS) policy templates for Supabase.
> The first statement after creating a table must be `ALTER TABLE ... ENABLE ROW LEVEL SECURITY`.

---

## 1. Personal Data Protection (Users Can Only Access Their Own Data)

```sql
-- Enable RLS
ALTER TABLE public.user_profiles ENABLE ROW LEVEL SECURITY;

-- Read: view own data only
CREATE POLICY "user_profiles_select_own"
  ON public.user_profiles
  FOR SELECT
  USING (auth.uid() = user_id);

-- Write: modify own data only
CREATE POLICY "user_profiles_update_own"
  ON public.user_profiles
  FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

-- Insert: can only create records for self
CREATE POLICY "user_profiles_insert_own"
  ON public.user_profiles
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- Delete: can only delete own records
CREATE POLICY "user_profiles_delete_own"
  ON public.user_profiles
  FOR DELETE
  USING (auth.uid() = user_id);
```

---

## 2. Organization / Team Data Isolation

```sql
ALTER TABLE public.team_documents ENABLE ROW LEVEL SECURITY;

-- Read: team members can view
CREATE POLICY "team_documents_select"
  ON public.team_documents
  FOR SELECT
  USING (
    team_id IN (
      SELECT team_id FROM public.team_members
      WHERE user_id = auth.uid()
    )
  );

-- Write: only team admins can modify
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

## 3. Public Read + Author-Only Write

Suitable for blog posts, public comments, and similar scenarios.

```sql
ALTER TABLE public.posts ENABLE ROW LEVEL SECURITY;

-- Read: all authenticated users (or anonymous users) can read
CREATE POLICY "posts_public_read"
  ON public.posts
  FOR SELECT
  USING (published = true);

-- Write: author only
CREATE POLICY "posts_author_write"
  ON public.posts
  FOR ALL
  USING (auth.uid() = author_id)
  WITH CHECK (auth.uid() = author_id);
```

---

## 4. Admin Full Access + Regular Users Restricted

```sql
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;

-- Admin: all operations
CREATE POLICY "settings_admin_all"
  ON public.settings
  FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.user_roles
      WHERE user_id = auth.uid() AND role = 'admin'
    )
  );

-- Regular users: read-only
CREATE POLICY "settings_user_read"
  ON public.settings
  FOR SELECT
  USING (true);
```

---

## 5. Service Role Bypass Pattern

When business logic is too complex to express with RLS policies, use `SECURITY DEFINER` functions:

```sql
-- Create a secure function (executes with superuser privileges, bypassing RLS)
CREATE OR REPLACE FUNCTION public.admin_get_all_users()
RETURNS SETOF public.user_profiles
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT * FROM public.user_profiles;
$$;

-- Manually check permissions inside the function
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
  -- Manual permission check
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

## RLS Debugging Tips

```sql
-- Check all RLS policies for a table
SELECT * FROM pg_policies WHERE tablename = 'your_table';

-- Temporarily test RLS as a specific user
SET request.jwt.claims = '{"sub": "user-uuid-here"}';
SELECT * FROM public.your_table;  -- Verify RLS is working
RESET request.jwt.claims;
```
