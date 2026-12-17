-- Migration: Simple Site Editor
-- Path: supabase/migrations/20260629000001_simple_site_editor.sql

-- 1. Create site_block_status enum if not exists
do $$
begin
  if not exists (select 1 from pg_type where typname = 'site_block_status') then
    create type public.site_block_status as enum (
      'draft',
      'published',
      'hidden'
    );
  end if;
end
$$;

-- 2. Create site_content_blocks table
create table if not exists public.site_content_blocks (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  page_slug text not null default '/',
  block_key text not null,
  title text,
  subtitle text,
  content jsonb not null default '{}'::jsonb,
  image_url text,
  image_alt text,
  sort_order int not null default 100,
  status public.site_block_status not null default 'published',
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (organization_id, page_slug, block_key)
);

-- 3. Enable RLS
alter table public.site_content_blocks enable row level security;

-- 4. Create RLS Policies for site_content_blocks
drop policy if exists "site_content_blocks_select_public" on public.site_content_blocks;
create policy "site_content_blocks_select_public"
on public.site_content_blocks
for select
using (status = 'published');

drop policy if exists "site_content_blocks_admin_all" on public.site_content_blocks;
create policy "site_content_blocks_admin_all"
on public.site_content_blocks
for all
to authenticated
using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]))
with check (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- 5. Add show_on_site column to groups
alter table public.groups
add column if not exists show_on_site boolean not null default true;

-- 6. RLS Policies for public access to courses, groups, and schedule rules
drop policy if exists "courses_select_public" on public.courses;
create policy "courses_select_public"
on public.courses
for select
using (is_public = true);

drop policy if exists "groups_select_public" on public.groups;
create policy "groups_select_public"
on public.groups
for select
using (show_on_site = true);

drop policy if exists "group_schedule_rules_select_public" on public.group_schedule_rules;
create policy "group_schedule_rules_select_public"
on public.group_schedule_rules
for select
using (exists (
  select 1 from public.groups g
  where g.id = group_id
    and g.show_on_site = true
));
