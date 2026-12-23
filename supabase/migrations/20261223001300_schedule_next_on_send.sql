-- Automatically schedule the next occurrence when a recurring reminder is sent,
-- so forgetting to act on yesterday's notification never blocks today's delivery.
create or replace function public.complete_occurrence_delivery(
  p_occurrence_id uuid
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  occurrence_row public.reminder_occurrences%rowtype;
  reminder_row public.reminders%rowtype;
  next_at timestamptz;
begin
  select * into occurrence_row
  from public.reminder_occurrences
  where id = p_occurrence_id
  for update;

  if not found then
    return;
  end if;

  update public.reminder_occurrences
  set status = 'sent',
      sent_at = now(),
      claimed_at = null,
      snoozed_until = null,
      last_error = null
  where id = occurrence_row.id
    and status = 'processing';

  if not found then
    return;
  end if;

  select * into reminder_row
  from public.reminders
  where id = occurrence_row.reminder_id;

  if not found
    or reminder_row.status <> 'active'
    or reminder_row.schedule_type = 'one_time' then
    return;
  end if;

  next_at := public.next_occurrence_at(
    reminder_row.id,
    greatest(occurrence_row.scheduled_at, now() - interval '1 minute')
  );

  if next_at is not null then
    insert into public.reminder_occurrences(reminder_id, scheduled_at)
    values (reminder_row.id, next_at)
    on conflict (reminder_id, scheduled_at) do nothing;
  end if;
end;
$$;

revoke all on function public.complete_occurrence_delivery(uuid)
  from public, anon, authenticated;
grant execute on function public.complete_occurrence_delivery(uuid)
  to service_role;

-- Backfill active recurring reminders whose previous occurrence remained in 'sent'
-- without any open follow-up occurrence.
do $$
declare
  r record;
  next_at timestamptz;
begin
  for r in
    select rem.id,
           max(occ.scheduled_at) as last_scheduled_at
    from public.reminders rem
    join public.reminder_occurrences occ on occ.reminder_id = rem.id
    where rem.status = 'active'
      and rem.schedule_type <> 'one_time'
      and occ.status = 'sent'
      and not exists (
        select 1
        from public.reminder_occurrences open_occ
        where open_occ.reminder_id = rem.id
          and open_occ.status in ('pending', 'processing', 'snoozed', 'failed')
      )
    group by rem.id
  loop
    next_at := public.next_occurrence_at(
      r.id,
      greatest(r.last_scheduled_at, now() - interval '1 minute')
    );
    if next_at is not null then
      insert into public.reminder_occurrences(reminder_id, scheduled_at)
      values (r.id, next_at)
      on conflict (reminder_id, scheduled_at) do nothing;
    end if;
  end loop;
end;
$$;
