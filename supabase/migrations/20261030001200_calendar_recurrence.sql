-- Add calendar-based yearly recurrence and keep legacy dotted times readable.
do $$
declare
  constraint_row record;
begin
  for constraint_row in
    select conname
    from pg_constraint
    where conrelid = 'public.reminders'::regclass
      and contype = 'c'
      and pg_get_constraintdef(oid) like '%schedule_type%'
  loop
    execute format('alter table public.reminders drop constraint %I', constraint_row.conname);
  end loop;
end;
$$;

alter table public.reminders
  add constraint reminders_schedule_type_check
  check (schedule_type in ('one_time', 'daily', 'weekly', 'monthly', 'yearly')),
  add constraint reminders_recurrence_rule_check
  check ((schedule_type = 'one_time' and recurrence_rule is null)
    or (schedule_type <> 'one_time' and jsonb_typeof(recurrence_rule) = 'object'));

update public.reminders
set recurrence_rule = jsonb_set(
  recurrence_rule,
  '{time}',
  to_jsonb(replace(recurrence_rule ->> 'time', '.', ':'))
)
where recurrence_rule ? 'time'
  and recurrence_rule ->> 'time' ~ '^\d{1,2}\.\d{2}$';

create or replace function public.next_occurrence_at(p_reminder_id uuid, p_after timestamptz)
returns timestamptz
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  reminder_row public.reminders%rowtype;
  local_date date;
  candidate_date date;
  candidate_at timestamptz;
  candidate_time time;
  frequency text;
  repeat_days jsonb;
  month_day integer;
  year_month integer;
  year_day integer;
  offset_days integer;
  weekday_name text;
begin
  select * into reminder_row from public.reminders where id = p_reminder_id;
  if not found or reminder_row.schedule_type = 'one_time' or reminder_row.status <> 'active' then
    return null;
  end if;

  frequency := reminder_row.recurrence_rule ->> 'frequency';
  candidate_time := replace(reminder_row.recurrence_rule ->> 'time', '.', ':')::time;
  repeat_days := coalesce(reminder_row.recurrence_rule -> 'days', '[]'::jsonb);
  month_day := nullif(reminder_row.recurrence_rule ->> 'day', '')::integer;
  year_month := nullif(reminder_row.recurrence_rule ->> 'month', '')::integer;
  year_day := nullif(reminder_row.recurrence_rule ->> 'day', '')::integer;
  local_date := (p_after at time zone reminder_row.timezone)::date;

  if frequency = 'yearly' then
    for offset_days in 0..1461 loop
      candidate_date := local_date + offset_days;
      if year_month is null or year_day is null
        or extract(month from candidate_date)::integer <> year_month
        or extract(day from candidate_date)::integer <> year_day then
        continue;
      end if;
      candidate_at := (candidate_date + candidate_time) at time zone reminder_row.timezone;
      if candidate_at > p_after and (reminder_row.end_at is null or candidate_at <= reminder_row.end_at) then
        return candidate_at;
      end if;
    end loop;
    return null;
  end if;

  for offset_days in 0..370 loop
    candidate_date := local_date + offset_days;
    if frequency = 'daily' then
      null;
    elsif frequency = 'weekly' then
      weekday_name := case extract(isodow from candidate_date)::integer
        when 1 then 'monday'
        when 2 then 'tuesday'
        when 3 then 'wednesday'
        when 4 then 'thursday'
        when 5 then 'friday'
        when 6 then 'saturday'
        else 'sunday'
      end;
      if not (repeat_days @> jsonb_build_array(weekday_name)) then continue; end if;
    elsif frequency = 'monthly' then
      if month_day is null
        or month_day < 1
        or month_day > extract(day from (date_trunc('month', candidate_date) + interval '1 month - 1 day'))::integer
        or extract(day from candidate_date)::integer <> month_day then
        continue;
      end if;
    else
      return null;
    end if;

    candidate_at := (candidate_date + candidate_time) at time zone reminder_row.timezone;
    if candidate_at > p_after and (reminder_row.end_at is null or candidate_at <= reminder_row.end_at) then
      return candidate_at;
    end if;
  end loop;
  return null;
end;
$$;

create or replace function public.update_reminder_schedule(
  p_reminder_id uuid,
  p_title text,
  p_message text,
  p_category text,
  p_priority text,
  p_schedule_type text,
  p_timezone text,
  p_start_at timestamptz,
  p_end_at timestamptz,
  p_recurrence_rule jsonb
)
returns public.reminders
language plpgsql
security definer
set search_path = ''
as $$
declare
  reminder_row public.reminders%rowtype;
  next_at timestamptz;
begin
  if auth.uid() is null then raise exception 'Authentication required'; end if;
  if p_title is null or char_length(trim(p_title)) not between 1 and 120 then raise exception 'Title must contain 1 to 120 characters'; end if;
  if p_category is null or char_length(trim(p_category)) not between 1 and 40 then raise exception 'Category must contain 1 to 40 characters'; end if;
  if p_priority not in ('low', 'medium', 'high') then raise exception 'Invalid priority'; end if;
  if p_schedule_type not in ('one_time', 'daily', 'weekly', 'monthly', 'yearly') then raise exception 'Invalid schedule type'; end if;
  if p_start_at is null or p_start_at <= now() then raise exception 'Reminder must be scheduled in the future'; end if;
  if p_end_at is not null and p_end_at < p_start_at then raise exception 'End date must be after the start date'; end if;
  if (p_schedule_type = 'one_time' and p_recurrence_rule is not null)
    or (p_schedule_type <> 'one_time' and (p_recurrence_rule is null or jsonb_typeof(p_recurrence_rule) <> 'object')) then
    raise exception 'Recurrence rule does not match schedule type';
  end if;

  select * into reminder_row from public.reminders where id = p_reminder_id and user_id = auth.uid() for update;
  if not found then raise exception 'Reminder not found'; end if;

  update public.reminder_occurrences
  set status = 'cancelled', claimed_at = null, snoozed_until = null
  where reminder_id = p_reminder_id and status in ('pending', 'processing', 'snoozed', 'failed');

  update public.reminders
  set title = trim(p_title), message = nullif(trim(coalesce(p_message, '')), ''), category = trim(p_category),
      priority = p_priority, schedule_type = p_schedule_type, timezone = p_timezone,
      start_at = p_start_at, end_at = p_end_at, recurrence_rule = p_recurrence_rule, status = 'active'
  where id = p_reminder_id;

  if p_schedule_type = 'one_time' then
    insert into public.reminder_occurrences(reminder_id, scheduled_at) values (p_reminder_id, p_start_at)
    on conflict (reminder_id, scheduled_at) do update set status = 'pending', claimed_at = null, snoozed_until = null, completed_at = null, sent_at = null, last_error = null;
  else
    next_at := public.next_occurrence_at(p_reminder_id, greatest(now(), p_start_at - interval '1 second'));
    if next_at is null then
      update public.reminders set status = 'completed' where id = p_reminder_id;
    else
      insert into public.reminder_occurrences(reminder_id, scheduled_at) values (p_reminder_id, next_at)
      on conflict (reminder_id, scheduled_at) do update set status = 'pending', claimed_at = null, snoozed_until = null, completed_at = null, sent_at = null, last_error = null;
    end if;
  end if;

  select * into reminder_row from public.reminders where id = p_reminder_id;
  return reminder_row;
end;
$$;

revoke all on function public.update_reminder_schedule(uuid, text, text, text, text, text, text, timestamptz, timestamptz, jsonb) from public, anon;
grant execute on function public.update_reminder_schedule(uuid, text, text, text, text, text, text, timestamptz, timestamptz, jsonb) to authenticated;
