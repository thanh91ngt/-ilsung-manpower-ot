-- V2.1: Normalize LINE numbers for access checks (LINE 03 = LINE 3).
create or replace function public.can_access_line(p_line text)
returns boolean
language sql stable security definer set search_path=public
as $$
 select public.is_admin()
 or exists(
   select 1
   from public.user_line_access a
   where a.user_id=auth.uid()
     and regexp_replace(upper(trim(a.line_name)), '^LINE[[:space:]]*0*([0-9]+)(.*)$', 'LINE \1\2')
       = regexp_replace(upper(trim(coalesce(p_line,''))), '^LINE[[:space:]]*0*([0-9]+)(.*)$', 'LINE \1\2')
 )
$$;
