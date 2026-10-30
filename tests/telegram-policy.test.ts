import assert from "node:assert/strict";
import test from "node:test";
import {
  isAllowedTelegramUser,
  SNOOZE_OPTIONS,
} from "../supabase/functions/_shared/telegram-policy.ts";
import { formatRecurrenceLabel } from "../supabase/functions/_shared/reminder-format.ts";

test("missing allowlist rejects users in private mode", () => {
  assert.equal(isAllowedTelegramUser("123", undefined, true), false);
});

test("configured allowlist accepts only exact user IDs", () => {
  assert.equal(isAllowedTelegramUser("123", "123, 456", true), true);
  assert.equal(isAllowedTelegramUser("789", "123, 456", true), false);
});

test("snooze options expose the supported durations", () => {
  assert.deepEqual(SNOOZE_OPTIONS, [5, 10, 30, 60, 1440]);
});

test("recurrence labels explain calendar schedules", () => {
  assert.equal(
    formatRecurrenceLabel({ schedule_type: "daily", recurrence_rule: { frequency: "daily" } }),
    "🔁 Setiap hari",
  );
  assert.equal(
    formatRecurrenceLabel({ schedule_type: "weekly", recurrence_rule: { frequency: "weekly", days: ["monday", "friday"] } }),
    "🔁 Setiap minggu · Senin, Jumat",
  );
  assert.equal(
    formatRecurrenceLabel({ schedule_type: "monthly", recurrence_rule: { frequency: "monthly", day: 10 } }),
    "🔁 Setiap bulan · tanggal 10",
  );
  assert.equal(
    formatRecurrenceLabel({ schedule_type: "yearly", recurrence_rule: { frequency: "yearly", month: 6, day: 17 } }),
    "🔁 Setiap tahun · 17 Juni",
  );
});
