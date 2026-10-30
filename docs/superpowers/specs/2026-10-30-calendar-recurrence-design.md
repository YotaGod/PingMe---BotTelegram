# Calendar Recurrence Design

## Intent

Allow Telegram users to create reminders tied to calendar dates and times, with optional weekly, monthly, or yearly repetition. The feature targets infrequent but important reminders such as waste collection, oil changes, meetings, and birthdays.

## Goals

- Parse Indonesian natural-language dates and explicit times, including dates far in the future.
- Choose the nearest future date when the user omits a year.
- Offer recurrence choices after the schedule is parsed.
- Default to one-time reminders when no recurrence is selected.
- Always show a final summary with `Simpan` and `Batal`.
- Preserve calendar meaning for monthly and yearly reminders.

## Non-goals

- Inferring recurrence silently from the wording of the reminder.
- Treating a month as a fixed 30-day interval or a year as 365 days.
- Adding arbitrary recurrence expressions beyond weekly, monthly, and yearly.

## User flow

The bot asks: `Kapan reminder ini harus dikirim?` and shows examples:

- `7 Desember jam 9 pagi ada rapat`
- `17 Juni pukul 08:00 ulang tahun ibu`
- `setiap Senin jam 7 pagi buang sampah`
- `setiap tanggal 10 jam 08:00 bayar listrik`

After parsing a date and time, the bot presents recurrence buttons: once, weekly, monthly, yearly, and cancel. The bot then displays a summary and asks for `Simpan` or `Batal`.

## Date rules

- A month/day without a year resolves to the nearest future occurrence in the user's timezone.
- An explicit year is respected.
- Explicit time is required for new reminders; the parser does not invent a time.
- Monthly recurrence stores the calendar day and time.
- Yearly recurrence stores the calendar month, day, and time.

## Data rules

- Extend `schedule_type` with `yearly`.
- Use `recurrence_rule.frequency` values `weekly`, `monthly`, or `yearly`.
- Keep `scheduled_at` as the original occurrence date for recurrence calculations.
- Use `snoozed_until` only as a temporary delivery deadline.

## Confirmation copy

The final summary must include title, date, time, and recurrence label, followed by `✅ Simpan` and `✖ Batal`.

