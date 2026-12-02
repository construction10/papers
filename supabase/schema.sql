-- PAPERS.LK initial schema. Run this in Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function public.is_admin()
returns boolean language sql stable security definer
set search_path = public
as $$
  select exists (select 1 from public.admin_users where user_id = auth.uid());
$$;

create table if not exists public.resources (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 180),
  level text not null check (level in ('O/L','A/L')),
  grade smallint not null check (grade between 10 and 13),
  category text not null check (category in ('Past Papers','Model Papers','Notes','Short Notes','Marking Schemes','Term Tests','Syllabus')),
  subject text not null,
  medium text not null check (medium in ('Sinhala','English','Tamil')),
  year smallint,
  description text,
  file_path text not null,
  file_url text not null,
  is_published boolean not null default false,
  downloads bigint not null default 0 check (downloads >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint resource_grade_matches_level check (
    (level='O/L' and grade in (10,11)) or (level='A/L' and grade in (12,13))
  )
);

create index if not exists resources_public_browse_idx
on public.resources (is_published, level, grade, category, subject, medium, created_at desc);

alter table public.admin_users enable row level security;
alter table public.resources enable row level security;

drop policy if exists "Admins can read admin list" on public.admin_users;
create policy "Admins can read admin list" on public.admin_users
for select to authenticated using (public.is_admin());

drop policy if exists "Public can read published resources" on public.resources;
create policy "Public can read published resources" on public.resources
for select to anon, authenticated using (is_published or public.is_admin());

drop policy if exists "Admins can insert resources" on public.resources;
create policy "Admins can insert resources" on public.resources
for insert to authenticated with check (public.is_admin());

drop policy if exists "Admins can update resources" on public.resources;
create policy "Admins can update resources" on public.resources
for update to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Admins can delete resources" on public.resources;
create policy "Admins can delete resources" on public.resources
for delete to authenticated using (public.is_admin());

-- Public download counter: only increments the counter, not arbitrary resource fields.
create or replace function public.increment_resource_downloads(resource_id uuid)
returns void language sql security definer
set search_path = public
as $$
  update public.resources
  set downloads = downloads + 1
  where id = resource_id and is_published = true;
$$;
revoke all on function public.increment_resource_downloads(uuid) from public;
grant execute on function public.increment_resource_downloads(uuid) to anon, authenticated;

-- Storage bucket for public PDF delivery; uploads/deletes remain admin-only.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('resources', 'resources', true, 26214400, array['application/pdf'])
on conflict (id) do update set public=true, file_size_limit=26214400, allowed_mime_types=array['application/pdf'];

drop policy if exists "Public can read resource PDFs" on storage.objects;
create policy "Public can read resource PDFs" on storage.objects
for select to anon, authenticated using (bucket_id='resources');

drop policy if exists "Admins can upload resource PDFs" on storage.objects;
create policy "Admins can upload resource PDFs" on storage.objects
for insert to authenticated with check (bucket_id='resources' and public.is_admin());

drop policy if exists "Admins can update resource PDFs" on storage.objects;
create policy "Admins can update resource PDFs" on storage.objects
for update to authenticated using (bucket_id='resources' and public.is_admin())
with check (bucket_id='resources' and public.is_admin());

drop policy if exists "Admins can delete resource PDFs" on storage.objects;
create policy "Admins can delete resource PDFs" on storage.objects
for delete to authenticated using (bucket_id='resources' and public.is_admin());

-- IMPORTANT: create an Auth user in Supabase Dashboard, then insert that user's UUID:
-- insert into public.admin_users(user_id) values ('YOUR-AUTH-USER-UUID');
