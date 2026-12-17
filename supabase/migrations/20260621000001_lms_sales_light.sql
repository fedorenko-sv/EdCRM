-- LMS and Sales-light schema additions migration

-- 1. Create Enums if they do not exist
create type public.content_status as enum (
  'draft',
  'published',
  'archived'
);

create type public.material_visibility as enum (
  'admin_only',
  'teacher_only',
  'student_visible',
  'parent_visible',
  'public_preview'
);

create type public.material_type as enum (
  'lesson_plan',
  'presentation',
  'build_scheme',
  'code_listing',
  'student_handout',
  'homework',
  'quiz',
  'control_task',
  'teacher_notes',
  'video',
  'image',
  'external_link',
  'checklist',
  'safety',
  'equipment_list'
);

create type public.lesson_session_status as enum (
  'planned',
  'completed',
  'cancelled',
  'moved'
);

create type public.homework_assignment_status as enum (
  'assigned',
  'submitted',
  'checked',
  'cancelled'
);

create type public.lead_interaction_type as enum (
  'call',
  'message',
  'email',
  'telegram',
  'max',
  'comment',
  'meeting'
);

create type public.lead_interaction_result as enum (
  'answered',
  'no_answer',
  'interested',
  'scheduled_trial',
  'thinking',
  'rejected',
  'paid'
);

-- 2. Create Tables
create table public.course_modules (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,
  description text,
  sort_order int not null default 100,
  status public.content_status not null default 'draft',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.lesson_templates (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  module_id uuid references public.course_modules(id) on delete set null,
  title text not null,
  description text,
  goals text,
  plan text,
  duration_minutes int not null default 90,
  teacher_notes text,
  equipment text,
  sort_order int not null default 100,
  status public.content_status not null default 'draft',
  version int not null default 1,
  created_by uuid references public.profiles(id) on delete set null,
  updated_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.lesson_materials (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  lesson_template_id uuid not null references public.lesson_templates(id) on delete cascade,
  title text not null,
  type public.material_type not null,
  visibility public.material_visibility not null default 'teacher_only',
  file_url text,
  external_url text,
  content text,
  sort_order int not null default 100,
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now()
);

create table public.lesson_sessions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  group_id uuid not null references public.groups(id) on delete cascade,
  course_id uuid references public.courses(id) on delete set null,
  module_id uuid references public.course_modules(id) on delete set null,
  lesson_template_id uuid references public.lesson_templates(id) on delete set null,
  teacher_id uuid references public.profiles(id) on delete set null,
  room_id uuid references public.rooms(id) on delete set null,
  starts_at timestamptz not null,
  ends_at timestamptz,
  status public.lesson_session_status not null default 'planned',
  topic text,
  teacher_comment text,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 3. Modify public.attendance
alter table public.attendance
add column if not exists lesson_session_id uuid references public.lesson_sessions(id) on delete cascade;

-- 4. Homework Tables
create table public.homework_templates (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  course_id uuid references public.courses(id) on delete set null,
  module_id uuid references public.course_modules(id) on delete set null,
  lesson_template_id uuid references public.lesson_templates(id) on delete set null,
  title text not null,
  description text,
  difficulty text,
  estimated_minutes int,
  file_url text,
  external_url text,
  status public.content_status not null default 'draft',
  created_by uuid references public.profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.homework_assignments (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  homework_template_id uuid not null references public.homework_templates(id) on delete cascade,
  group_id uuid references public.groups(id) on delete cascade,
  lesson_session_id uuid references public.lesson_sessions(id) on delete set null,
  assigned_by uuid references public.profiles(id) on delete set null,
  due_at timestamptz,
  status public.homework_assignment_status not null default 'assigned',
  created_at timestamptz not null default now()
);

-- 5. Sales Tables
create table public.lead_interactions (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  lead_id uuid not null references public.leads(id) on delete cascade,
  manager_id uuid references public.profiles(id) on delete set null,
  type public.lead_interaction_type not null,
  result public.lead_interaction_result,
  summary text,
  next_action_at timestamptz,
  created_at timestamptz not null default now()
);

create table public.call_scripts (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  stage text,
  content text not null,
  checklist jsonb not null default '[]'::jsonb,
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.objections (
  id uuid primary key default gen_random_uuid(),
  organization_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  category text,
  recommended_answer text not null,
  tags text[] not null default '{}',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- 6. Create Indexes
create index if not exists idx_course_modules_course_order
  on public.course_modules(course_id, sort_order);

create index if not exists idx_lesson_templates_course_module_order
  on public.lesson_templates(course_id, module_id, sort_order);

create index if not exists idx_lesson_materials_template_order
  on public.lesson_materials(lesson_template_id, sort_order);

create index if not exists idx_lesson_sessions_group_starts
  on public.lesson_sessions(group_id, starts_at);

create index if not exists idx_homework_assignments_group_created
  on public.homework_assignments(group_id, created_at desc);

create index if not exists idx_lead_interactions_lead_created
  on public.lead_interactions(lead_id, created_at desc);

-- 7. Enable RLS
alter table public.course_modules enable row level security;
alter table public.lesson_templates enable row level security;
alter table public.lesson_materials enable row level security;
alter table public.lesson_sessions enable row level security;
alter table public.homework_templates enable row level security;
alter table public.homework_assignments enable row level security;
alter table public.lead_interactions enable row level security;
alter table public.call_scripts enable row level security;
alter table public.objections enable row level security;

-- 8. Add RLS Policies using existing is_org_member & has_org_role helpers
-- course_modules
create policy "course_modules_select" on public.course_modules
  for select to authenticated using (public.is_org_member(organization_id));
create policy "course_modules_all" on public.course_modules
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- lesson_templates
create policy "lesson_templates_select" on public.lesson_templates
  for select to authenticated using (public.is_org_member(organization_id));
create policy "lesson_templates_all" on public.lesson_templates
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- lesson_materials
create policy "lesson_materials_select" on public.lesson_materials
  for select to authenticated using (public.is_org_member(organization_id));
create policy "lesson_materials_all" on public.lesson_materials
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- lesson_sessions
create policy "lesson_sessions_select" on public.lesson_sessions
  for select to authenticated using (public.is_org_member(organization_id));
create policy "lesson_sessions_insert" on public.lesson_sessions
  for insert to authenticated with check (public.has_org_role(organization_id, array['owner','admin','manager','teacher']::public.app_role[]));
create policy "lesson_sessions_update" on public.lesson_sessions
  for update to authenticated using (public.is_org_member(organization_id));
create policy "lesson_sessions_delete" on public.lesson_sessions
  for delete to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- homework_templates
create policy "homework_templates_select" on public.homework_templates
  for select to authenticated using (public.is_org_member(organization_id));
create policy "homework_templates_all" on public.homework_templates
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- homework_assignments
create policy "homework_assignments_select" on public.homework_assignments
  for select to authenticated using (public.is_org_member(organization_id));
create policy "homework_assignments_all" on public.homework_assignments
  for all to authenticated using (public.is_org_member(organization_id));

-- lead_interactions
create policy "lead_interactions_select" on public.lead_interactions
  for select to authenticated using (public.is_org_member(organization_id));
create policy "lead_interactions_all" on public.lead_interactions
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- call_scripts
create policy "call_scripts_select" on public.call_scripts
  for select to authenticated using (public.is_org_member(organization_id));
create policy "call_scripts_all" on public.call_scripts
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));

-- objections
create policy "objections_select" on public.objections
  for select to authenticated using (public.is_org_member(organization_id));
create policy "objections_all" on public.objections
  for all to authenticated using (public.has_org_role(organization_id, array['owner','admin','manager']::public.app_role[]));
