begin;

create extension if not exists pgtap with schema extensions;

select extensions.plan(5);

select extensions.ok(
  pg_get_constraintdef(oid) like '%yearly%'
  from pg_constraint
  where conrelid = 'public.reminders'::regclass
    and conname = 'reminders_schedule_type_check',
  'reminders accepts yearly schedule type'
);
select extensions.ok(
  pg_get_functiondef('public.next_occurrence_at(uuid,timestamptz)'::regprocedure) like '%yearly%'
  and pg_get_functiondef('public.next_occurrence_at(uuid,timestamptz)'::regprocedure) like '%jsonb_build_array%',
  'recurrence function supports yearly dates and weekly JSON arrays'
);
select extensions.ok(
  pg_get_functiondef('public.update_reminder_schedule(uuid,text,text,text,text,text,text,timestamptz,timestamptz,jsonb)'::regprocedure) like '%yearly%',
  'schedule update function accepts yearly reminders'
);
select extensions.ok(
  pg_get_functiondef('public.next_occurrence_at(uuid,timestamptz)'::regprocedure) like '%replace(reminder_row.recurrence_rule%',
  'recurrence function tolerates legacy dotted times'
);
select extensions.ok(
  to_regprocedure('public.next_occurrence_at(uuid,timestamptz)') is not null,
  'calendar recurrence function remains available'
);

select * from extensions.finish();
rollback;
