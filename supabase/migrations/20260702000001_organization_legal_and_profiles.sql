-- Migration: Organization Legal Details, Profiles Contacts, and Course Tariffs
-- Path: supabase/migrations/20260702000001_organization_legal_and_profiles.sql

-- 1. Add legal/bank fields to public.organizations
ALTER TABLE public.organizations 
ADD COLUMN IF NOT EXISTS short_legal_name text,
ADD COLUMN IF NOT EXISTS full_legal_name text,
ADD COLUMN IF NOT EXISTS legal_address text,
ADD COLUMN IF NOT EXISTS bank_name text,
ADD COLUMN IF NOT EXISTS bank_inn text,
ADD COLUMN IF NOT EXISTS bik text,
ADD COLUMN IF NOT EXISTS account_number text,
ADD COLUMN IF NOT EXISTS correspondent_account text,
ADD COLUMN IF NOT EXISTS bank_address text;

-- 2. Add show_public_contacts field to public.profiles
ALTER TABLE public.profiles
ADD COLUMN IF NOT EXISTS show_public_contacts boolean not null default false;

-- Drop foreign key constraint referencing auth.users to allow teachers without login
ALTER TABLE public.profiles DROP CONSTRAINT IF EXISTS profiles_id_fkey;

-- 3. Create course_tariffs table
CREATE TABLE IF NOT EXISTS public.course_tariffs (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  audience text check (audience in ('preschool', 'school', 'general')),
  format text,
  lessons_per_month integer,
  visits_per_week integer,
  price numeric not null default 0,
  is_one_time boolean not null default false,
  sort_order integer not null default 100,
  show_on_site boolean not null default true,
  created_at timestamptz not null default now()
);

-- 4. Enable RLS on course_tariffs
ALTER TABLE public.course_tariffs enable row level security;

-- 5. Create RLS Policies for course_tariffs
DROP POLICY IF EXISTS "course_tariffs_select_public" on public.course_tariffs;
CREATE POLICY "course_tariffs_select_public"
ON public.course_tariffs
FOR SELECT
USING (show_on_site = true);

DROP POLICY IF EXISTS "course_tariffs_admin_all" on public.course_tariffs;
CREATE POLICY "course_tariffs_admin_all"
ON public.course_tariffs
FOR ALL
TO authenticated
USING (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]))
WITH CHECK (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));
