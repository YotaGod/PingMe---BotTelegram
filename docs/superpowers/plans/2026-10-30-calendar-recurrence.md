# Calendar Recurrence Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Add reliable weekly, monthly, and yearly calendar recurrence to the Telegram reminder wizard.

**Architecture:** Extend the shared schedule parser for Indonesian month/date phrases, extend the Telegram wizard's recurrence choices, and update the database recurrence function plus constraints through a new migration. Existing snooze and occurrence behavior remains unchanged.

**Tech Stack:** Next.js/TypeScript, Supabase PostgreSQL migrations, Supabase Edge Functions, Node test runner.

**Spec:** `docs/superpowers/specs/2026-10-30-calendar-recurrence-design.md`

## Global Constraints

- Use the nearest future calendar date when a year is omitted.
- Require an explicit time for new reminders.
- Always confirm with `Simpan` and `Batal` before saving.
- Do not model monthly or yearly recurrence as fixed durations.
- Preserve `scheduled_at` as the original calendar occurrence and `snoozed_until` as a delivery-only override.

## Review Focus

- `17 Juni` on dates before and after June must resolve to the correct nearest year; test in the parser task.
- `7 Desember jam 9 pagi ada rapat` must retain the title text while extracting date/time; test in the parser task.
- Monthly recurrence on day 31 must skip months without day 31; test in the database recurrence task.
- Yearly recurrence on February 29 must move to the next valid yearly date according to the database rule; test in the database recurrence task.
- Reopening the wizard must not leave a previous recurrence selection in the draft; test in the Telegram wizard task.

### Task 1: Calendar-aware schedule parsing

**Files:**
- Modify: `supabase/functions/_shared/schedule-parser.ts`
- Test: `tests/telegram-schedule.test.ts`

- [ ] Write failing tests for Indonesian month names, nearest future year, explicit clock time, and recurring phrases.
- [ ] Run `npm run test:unit` and verify the new tests fail for the missing parser behavior.
- [ ] Implement month/date parsing without changing existing relative and weekday behavior.
- [ ] Run the focused parser tests and then the full unit suite.

### Task 2: Telegram recurrence choices and confirmation

**Files:**
- Modify: `supabase/functions/telegram-webhook/commands.ts`
- Test: `tests/telegram-schedule.test.ts` or a new focused wizard test if the current command module can be tested without network calls.

- [ ] Add failing assertions for the recurrence labels and recurrence payloads: once, weekly, monthly, yearly.
- [ ] Implement the four-button recurrence menu and final summary with `✅ Simpan` and `✖ Batal`.
- [ ] Ensure a fresh wizard starts without stale recurrence state.
- [ ] Run unit tests and typecheck.

### Task 3: Database recurrence support

**Files:**
- Create: `supabase/migrations/20261030001200_calendar_recurrence.sql`
- Test: `supabase/tests/002_calendar_recurrence.test.sql`

- [ ] Write failing database tests for the new schedule type, monthly next occurrence, yearly next occurrence, and invalid recurrence values.
- [ ] Run the database test and verify it fails before the migration.
- [ ] Add `yearly` to the schedule constraint and update `next_occurrence_at()` for monthly/yearly calendar rules.
- [ ] Keep legacy dotted times tolerant and preserve ownership/action behavior.
- [ ] Run the database test again and verify it passes.

### Task 4: End-to-end verification

**Files:**
- Modify: `tests/MANUAL_TEST_SCENARIOS.md`

- [ ] Add manual scenarios for future one-time date, weekly, monthly, yearly, cancel, and save confirmation.
- [ ] Run `npm run test:unit`, `npm run typecheck`, `npm run lint`, and `npm run build`.
- [ ] Review the migration and function deployment requirements before delivery.
