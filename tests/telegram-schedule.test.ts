import assert from "node:assert/strict";
import test from "node:test";
import { parseIndonesianSchedule } from "../supabase/functions/_shared/schedule-parser.ts";

const now = new Date("2026-10-01T10:03:00.000Z");

test("parses tomorrow morning in the user's timezone", () => {
  const result = parseIndonesianSchedule(
    "besok jam 8 pagi",
    "Asia/Jakarta",
    now,
  );
  assert.equal(result?.toISOString(), "2026-10-02T01:00:00.000Z");
});

test("parses a relative minute duration", () => {
  const result = parseIndonesianSchedule("30 menit lagi", "Asia/Jakarta", now);
  assert.equal(result?.toISOString(), "2026-10-01T10:33:00.000Z");
});

test("does not silently move a past time to tomorrow", () => {
  const result = parseIndonesianSchedule("jam 16:00", "Asia/Jakarta", now);
  assert.equal(result, null);
});

test("parses the next named weekday in the user's timezone", () => {
  const result = parseIndonesianSchedule(
    "jumat jam 19:00",
    "Asia/Jakarta",
    now,
  );
  assert.equal(result?.toISOString(), "2026-10-02T12:00:00.000Z");
});

test("parses an explicit ISO local date", () => {
  const result = parseIndonesianSchedule(
    "2026-10-02 jam 16:00",
    "Asia/Jakarta",
    now,
  );
  assert.equal(result?.toISOString(), "2026-10-02T09:00:00.000Z");
});

test("rejects ambiguous text rather than guessing", () => {
  assert.equal(
    parseIndonesianSchedule("nanti sore", "Asia/Jakarta", now),
    null,
  );
});

test("parses an Indonesian month date to the nearest future year", () => {
  const result = parseIndonesianSchedule(
    "17 Juni jam 08:00 ulang tahun ibu",
    "Asia/Jakarta",
    new Date("2026-10-01T10:03:00.000Z"),
  );
  assert.equal(result?.toISOString(), "2027-06-17T01:00:00.000Z");
});

test("parses a far future calendar date with a title after the time", () => {
  const result = parseIndonesianSchedule(
    "7 Desember jam 9 pagi ada rapat",
    "Asia/Jakarta",
    new Date("2026-10-30T10:03:00.000Z"),
  );
  assert.equal(result?.toISOString(), "2026-12-07T02:00:00.000Z");
});

test("parses a monthly calendar date phrase", () => {
  const result = parseIndonesianSchedule(
    "setiap tanggal 10 jam 08:00 bayar listrik",
    "Asia/Jakarta",
    new Date("2026-10-30T10:03:00.000Z"),
  );
  assert.equal(result?.toISOString(), "2026-11-10T01:00:00.000Z");
});
