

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
