begin;

create extension if not exists pgtap with schema extensions;

select extensions.plan(2);

select extensions.ok(
  to_regprocedure('public.complete_occurrence_delivery(uuid)') is not null,
  'complete_occurrence_delivery function exists'
);

select extensions.ok(
  pg_get_functiondef('public.complete_occurrence_delivery(uuid)'::regprocedure) like '%next_occurrence_at%',
  'complete_occurrence_delivery schedules the next recurring occurrence'
);

select * from extensions.finish();
rollback;
