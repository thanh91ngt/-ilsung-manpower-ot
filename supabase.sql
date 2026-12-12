-- ILSUNG-TECH Production Manpower & OT
-- Run once in Supabase SQL Editor. Then create users in Authentication > Users.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  email text,
  role text not null default 'user' check (role in ('admin','user')),
  approved boolean not null default false,
  created_at timestamptz not null default now()
);
create table if not exists public.user_line_access (
  user_id uuid not null references public.profiles(id) on delete cascade,
  line_name text not null,
  created_at timestamptz not null default now(),
  primary key(user_id,line_name)
);
create table if not exists public.app_records (
  record_type text not null check (record_type in ('standard','actual','ot')),
  record_key text not null,
  line_name text,
  payload jsonb not null,
  updated_by uuid references auth.users(id),
  updated_at timestamptz not null default now(),
  primary key(record_type,record_key)
);
create index if not exists app_records_type_line_idx on public.app_records(record_type,line_name);
alter table public.profiles enable row level security;
alter table public.user_line_access enable row level security;
alter table public.app_records enable row level security;

create or replace function public.current_role()
returns text language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() and approved=true $$;
create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path=public
as $$ select coalesce(public.current_role()='admin',false) $$;
create or replace function public.can_access_line(p_line text)
returns boolean language sql stable security definer set search_path=public
as $$ select public.is_admin() or exists(select 1 from public.user_line_access a where a.user_id=auth.uid() and a.line_name=p_line) $$;

-- Auto-create an unapproved standard user profile when an Auth user is created.
create or replace function public.handle_new_auth_user()
returns trigger language plpgsql security definer set search_path=public
as $$ begin
 insert into public.profiles(id,email,role,approved)
 values(new.id,new.email,'user',false)
 on conflict(id) do update set email=excluded.email;
 return new;
end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_auth_user();

drop policy if exists "profile self/admin read" on public.profiles;
create policy "profile self/admin read" on public.profiles for select to authenticated
using (id=auth.uid() or public.is_admin());
drop policy if exists "profile admin manage" on public.profiles;
create policy "profile admin manage" on public.profiles for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "line access self/admin read" on public.user_line_access;
create policy "line access self/admin read" on public.user_line_access for select to authenticated
using (user_id=auth.uid() or public.is_admin());
drop policy if exists "line access admin manage" on public.user_line_access;
create policy "line access admin manage" on public.user_line_access for all to authenticated
using (public.is_admin()) with check (public.is_admin());

drop policy if exists "approved read standards ot" on public.app_records;
create policy "approved read standards ot" on public.app_records for select to authenticated
using (
 exists(select 1 from public.profiles p where p.id=auth.uid() and p.approved=true)
 and (record_type in ('standard','ot') or public.can_access_line(line_name))
);
drop policy if exists "admin insert standards ot" on public.app_records;
create policy "admin insert standards ot" on public.app_records for insert to authenticated
with check (
 (record_type in ('standard','ot') and public.is_admin())
 or (record_type='actual' and public.can_access_line(line_name)
     and exists(select 1 from public.profiles p where p.id=auth.uid() and p.approved=true))
);
drop policy if exists "admin or assigned update" on public.app_records;
create policy "admin or assigned update" on public.app_records for update to authenticated
using (
 (record_type in ('standard','ot') and public.is_admin())
 or (record_type='actual' and public.can_access_line(line_name))
)
with check (
 (record_type in ('standard','ot') and public.is_admin())
 or (record_type='actual' and public.can_access_line(line_name))
);
drop policy if exists "admin or assigned delete" on public.app_records;
create policy "admin or assigned delete" on public.app_records for delete to authenticated
using (
 (record_type in ('standard','ot') and public.is_admin())
 or (record_type='actual' and public.can_access_line(line_name))
);

-- Promote the first administrator after creating their Auth user:
-- update public.profiles set role='admin', approved=true where email='admin@company.com';
-- Assign line(s) to a user:
-- insert into public.user_line_access(user_id,line_name)
-- select id,'LINE 01' from public.profiles where email='leader@company.com';


-- OT workflow update: Admin publishes OT standards; assigned Users enter actual OT counts.
alter table public.app_records
  drop constraint if exists app_records_record_type_check;
alter table public.app_records
  add constraint app_records_record_type_check
  check (record_type in ('standard','actual','ot','ot_standard','ot_actual'));

drop policy if exists "approved read OT standards and actuals" on public.app_records;
create policy "approved read OT standards and actuals"
on public.app_records for select to authenticated
using (
  exists(select 1 from public.profiles p where p.id=auth.uid() and p.approved=true)
  and (
    (record_type='ot_standard' and public.can_access_line(line_name))
    or (record_type='ot_actual' and public.can_access_line(line_name))
  )
);

drop policy if exists "admin manage OT standards" on public.app_records;
create policy "admin manage OT standards"
on public.app_records for all to authenticated
using (record_type='ot_standard' and public.is_admin())
with check (record_type='ot_standard' and public.is_admin());

drop policy if exists "assigned users manage OT actuals" on public.app_records;
create policy "assigned users manage OT actuals"
on public.app_records for all to authenticated
using (
  record_type='ot_actual'
  and public.can_access_line(line_name)
  and exists(select 1 from public.profiles p where p.id=auth.uid() and p.approved=true)
)
with check (
  record_type='ot_actual'
  and public.can_access_line(line_name)
  and exists(select 1 from public.profiles p where p.id=auth.uid() and p.approved=true)
);
