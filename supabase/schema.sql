-- DIGITAL BANGLA SEVA PORTAL — Supabase schema
-- Run in Supabase SQL Editor as project owner.
create extension if not exists pgcrypto;

create table if not exists public.admin_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'owner' check (role = 'owner'),
  singleton boolean not null default true unique check (singleton = true),
  created_at timestamptz not null default now()
);

-- Keep this migration safe for an earlier installation of the starter schema.
alter table public.admin_roles add column if not exists singleton boolean not null default true;
create unique index if not exists admin_roles_single_owner on public.admin_roles(singleton);
create table if not exists public.categories (
  id text primary key,
  name_bn text not null,
  name_en text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.schemes (
  id uuid primary key default gen_random_uuid(),
  title_bn text not null, title_en text not null,
  description_bn text default '', description_en text default '',
  category text not null references public.categories(id),
  eligibility_bn text default '', eligibility_en text default '',
  benefits_bn text default '', benefits_en text default '',
  documents_bn text default '', documents_en text default '',
  process_bn text default '', process_en text default '',
  start_date date, end_date date,
  official_url text, pdf_url text,
  published boolean not null default false,
  demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.documents (
  id uuid primary key default gen_random_uuid(),
  title_bn text not null, title_en text not null,
  category text not null,
  file_url text not null,
  storage_path text not null,
  created_at timestamptz not null default now()
);
create table if not exists public.notices (
  id uuid primary key default gen_random_uuid(),
  title_bn text not null, title_en text not null,
  body_bn text not null, body_en text not null,
  published boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.application_links (
  id uuid primary key default gen_random_uuid(),
  title_bn text not null, title_en text not null,
  category text not null references public.categories(id),
  instructions_bn text default '', instructions_en text default '',
  official_url text not null,
  status_url text,
  created_at timestamptz not null default now()
);
create table if not exists public.favorites (
  user_id uuid not null references auth.users(id) on delete cascade,
  scheme_id uuid not null references public.schemes(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key(user_id, scheme_id)
);
create table if not exists public.user_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text,
  created_at timestamptz not null default now()
);

insert into public.categories(id,name_bn,name_en) values
('wb','পশ্চিমবঙ্গ সরকারি প্রকল্প','West Bengal Government Schemes'),
('central','কেন্দ্রীয় সরকারি প্রকল্প','Central Government Schemes'),
('scholarship','ছাত্রছাত্রীদের বৃত্তি','Student Scholarships'),
('women','মহিলা কল্যাণ প্রকল্প','Women Welfare Schemes'),
('farmer','কৃষক প্রকল্প','Farmer Schemes'),
('employment','কর্মসংস্থান প্রকল্প','Employment Schemes'),
('senior','প্রবীণ নাগরিক প্রকল্প','Senior Citizen Schemes'),
('housing','আবাসন প্রকল্প','Housing Schemes')
on conflict(id) do nothing;

create or replace function public.is_owner_admin()
returns boolean language sql stable security definer
set search_path = public
as $$ select exists(select 1 from public.admin_roles where user_id = auth.uid() and role = 'owner'); $$;

alter table public.admin_roles enable row level security;
alter table public.categories enable row level security;
alter table public.schemes enable row level security;
alter table public.documents enable row level security;
alter table public.notices enable row level security;
alter table public.application_links enable row level security;
alter table public.favorites enable row level security;
alter table public.user_profiles enable row level security;

-- No public signup or role assignment. Owner role is inserted manually from SQL Editor only.
create policy "admins can read own admin role" on public.admin_roles for select to authenticated using (user_id = auth.uid());
create policy "categories public read" on public.categories for select to anon, authenticated using (true);
create policy "categories owner manage" on public.categories for all to authenticated using (public.is_owner_admin()) with check (public.is_owner_admin());
create policy "published schemes public read" on public.schemes for select to anon, authenticated using (published = true or public.is_owner_admin());
create policy "owner manages schemes" on public.schemes for all to authenticated using (public.is_owner_admin()) with check (public.is_owner_admin());
create policy "documents public read" on public.documents for select to anon, authenticated using (true);
create policy "owner manages documents" on public.documents for all to authenticated using (public.is_owner_admin()) with check (public.is_owner_admin());
create policy "published notices public read" on public.notices for select to anon, authenticated using (published = true or public.is_owner_admin());
create policy "owner manages notices" on public.notices for all to authenticated using (public.is_owner_admin()) with check (public.is_owner_admin());
create policy "published application links read" on public.application_links for select to anon, authenticated using (true);
create policy "owner manages application links" on public.application_links for all to authenticated using (public.is_owner_admin()) with check (public.is_owner_admin());
create policy "users manage own favorites" on public.favorites for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());
create policy "users manage own profile" on public.user_profiles for all to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Storage bucket: PDF files only, 10 MB max. Create bucket via SQL if supported.
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('public-pdfs','public-pdfs',true,10485760,array['application/pdf'])
on conflict(id) do update set public=true,file_size_limit=10485760,allowed_mime_types=array['application/pdf'];

create policy "public can read published pdf objects" on storage.objects for select to anon, authenticated using (bucket_id='public-pdfs');
create policy "owner can upload pdf objects" on storage.objects for insert to authenticated with check (bucket_id='public-pdfs' and public.is_owner_admin());
create policy "owner can update pdf objects" on storage.objects for update to authenticated using (bucket_id='public-pdfs' and public.is_owner_admin()) with check (bucket_id='public-pdfs' and public.is_owner_admin());
create policy "owner can delete pdf objects" on storage.objects for delete to authenticated using (bucket_id='public-pdfs' and public.is_owner_admin());

-- IMPORTANT: After creating the first Auth user in Supabase Dashboard, insert that exact user UUID:
-- insert into public.admin_roles(user_id, role) values ('YOUR_AUTH_USER_UUID', 'owner');
-- Never add a public admin-registration page or expose the service_role key.
