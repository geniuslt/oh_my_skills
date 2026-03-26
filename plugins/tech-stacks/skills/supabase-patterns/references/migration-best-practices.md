# Migration Best Practices

> This file documents Supabase database Migration standards and common templates, ensuring database changes are safe, traceable, and reversible.

---

## Core Principles

1. **All schema changes must go through Migration files**: Directly modifying production database schema in the Supabase Dashboard SQL Editor is prohibited
2. **Idempotency first**: Use `IF NOT EXISTS` / `IF EXISTS` wherever possible so Migrations can be re-executed
3. **Atomicity**: One Migration file does one thing (create table, add column, change index) — don't mix unrelated changes
4. **Forward compatibility**: New columns should use `DEFAULT` values or allow `NULL` to avoid breaking existing data

---

## Common Commands

```bash
# Create a new Migration file
supabase migration new create_users_table

# Apply Migrations locally
supabase db reset          # Reset local database and re-run all Migrations

# Push to remote
supabase db push           # Push local Migrations to remote Supabase project

# Check Migration status
supabase migration list    # List all Migrations and their application status
```

---

## Template 1: Create Table + RLS + Index

```sql
-- Create table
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

-- Enable RLS (first statement after table creation)
ALTER TABLE public.documents ENABLE ROW LEVEL SECURITY;

-- RLS policies
CREATE POLICY "documents_select_own" ON public.documents
  FOR SELECT USING (auth.uid() = author_id);

CREATE POLICY "documents_insert_own" ON public.documents
  FOR INSERT WITH CHECK (auth.uid() = author_id);

CREATE POLICY "documents_update_own" ON public.documents
  FOR UPDATE USING (auth.uid() = author_id)
  WITH CHECK (auth.uid() = author_id);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_documents_author_id ON public.documents(author_id);
CREATE INDEX IF NOT EXISTS idx_documents_team_id ON public.documents(team_id);
CREATE INDEX IF NOT EXISTS idx_documents_status ON public.documents(status);

-- Auto-update updated_at trigger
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

## Template 2: Safe Column Addition

```sql
-- Add column (with default value, does not break existing data)
ALTER TABLE public.documents
  ADD COLUMN IF NOT EXISTS category text DEFAULT 'general';

-- Add index if needed
CREATE INDEX IF NOT EXISTS idx_documents_category
  ON public.documents(category);
```

---

## Template 3: Enum Type Changes

```sql
-- PostgreSQL does not support directly removing values from enums; using CHECK constraints instead of enums is recommended
-- If enums are already in use, you can add new values like this:
ALTER TYPE public.document_status ADD VALUE IF NOT EXISTS 'review';
```

---

## Template 4: Create Database Function

```sql
CREATE OR REPLACE FUNCTION public.get_user_documents(p_user_id uuid)
RETURNS SETOF public.documents
LANGUAGE sql
STABLE
SECURITY INVOKER  -- Uses the caller's RLS permissions (default and recommended)
SET search_path = public
AS $$
  SELECT * FROM public.documents
  WHERE author_id = p_user_id
  ORDER BY created_at DESC;
$$;
```

---

## Template 5: Seed Data (Development Environment)

Seed data goes in `supabase/seed.sql` and is only executed during `supabase db reset`:

```sql
-- supabase/seed.sql
-- For local development environment only, not executed in production

INSERT INTO public.teams (id, name) VALUES
  ('00000000-0000-0000-0000-000000000001', 'Demo Team')
ON CONFLICT (id) DO NOTHING;
```

---

## Naming Conventions

| Object | Naming Format | Example |
|--------|---------------|---------|
| Migration file | `{action}_{table_name}_{detail}` | `create_documents_table` |
| Table name | Plural, snake_case | `user_profiles` |
| Column name | snake_case | `created_at` |
| Index | `idx_{table_name}_{column_name}` | `idx_documents_author_id` |
| RLS policy | `{table_name}_{operation}_{scope}` | `documents_select_own` |
| Function | `{verb}_{description}` | `get_user_documents` |
| Trigger | `set_{table_name}_{action}` | `set_documents_updated_at` |
